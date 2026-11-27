import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citizenship_test/app.dart';
import 'package:citizenship_test/core/config/random_factory.dart';
import 'package:citizenship_test/core/store/app_store.dart';

Future<void> _loadFonts() async {
  final data = await File('test/fonts/InterVariable.ttf').readAsBytes();
  final loader = FontLoader('Roboto')
    ..addFont(Future.value(ByteData.sublistView(data)));
  await loader.load();
  final icons = await File('test/fonts/MaterialIcons-Regular.otf')
      .readAsBytes();
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(icons)));
  await iconLoader.load();
}

/// Fixed clock so date-dependent UI is stable in goldens.
final DateTime _fixedNow = DateTime(2026, 11, 26, 9);

Map<String, Object> _seed({required bool onboarded}) {
  final now = _fixedNow;
  final dates = List.generate(6, (i) {
    final d = now.subtract(Duration(days: i + 1));
    return d.toIso8601String().substring(0, 10);
  });
  final correct = <String, int>{};
  final asked = <String, int>{};
  for (var i = 1; i <= 46; i++) {
    correct['2025:$i'] = (i % 3) + 1;
    asked['2025:$i'] = (i % 3) + 2;
  }
  final exams = [
    jsonEncode({
      'date': now.subtract(const Duration(days: 1, hours: 3)).toIso8601String(),
      'version': '2025',
      'asked': 13,
      'correct': 12,
      'passed': true,
      'mode6520': false,
    }),
    jsonEncode({
      'date': now.subtract(const Duration(days: 3)).toIso8601String(),
      'version': '2025',
      'asked': 16,
      'correct': 10,
      'passed': false,
      'mode6520': false,
    }),
  ];
  return {
    'onboarded': onboarded,
    'testVersion': '2025',
    'mode6520': false,
    'stateCode': 'CA',
    'themeCode': 'light',
    'correctCounts': jsonEncode(correct),
    'askedCounts': jsonEncode(asked),
    'wrongCounts': jsonEncode({
      '2025:7': 1,
      '2025:12': 1,
      '2025:21': 2,
      '2025:45': 1,
    }),
    'bookmarks': ['3', '21', '58'],
    'examHistory': exams,
    'studyDates': dates,
  };
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required bool onboarded,
  required Map<String, Object> extra,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(
    _seed(onboarded: onboarded)..addAll(extra),
  );
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const CitizenshipApp(),
    ),
  );
  await tester.pump();
  // The bundled banks load with real file I/O, which fake test time can
  // starve once an asset grows large. Give the real event loop a turn so
  // the providers complete before the first capture.
  await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
  await tester.pump(const Duration(milliseconds: 2600));
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  // Onboarding loops an animation; bounded pumps instead of pumpAndSettle.
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

/// Capture the first RepaintBoundary at 3x and write it to /tmp/storeshots
/// for the marketing-frame pipeline (goldens stay at logical size for
/// regression).
Future<void> _saveShot(WidgetTester tester, String name) async {
  final dir = Directory('/tmp/storeshots')..createSync(recursive: true);
  // Mirror flutter_test's captureImage, but at 3x for store use.
  final element = tester.element(find.byType(RepaintBoundary).first);
  RenderObject renderObject = element.renderObject!;
  while (!renderObject.isRepaintBoundary) {
    renderObject = renderObject.parent!;
  }
  final OffsetLayer layer = renderObject.debugLayer! as OffsetLayer;
  final imageFuture = layer.toImage(renderObject.paintBounds, pixelRatio: 3.0);
  await tester.runAsync(() async {
    final image = await imageFuture;
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('${dir.path}/$name.png')
        .writeAsBytes(byteData!.buffer.asUint8List());
    image.dispose();
  });
}

void _go(WidgetTester tester, String path) {
  final ctx = tester.element(find.byType(RepaintBoundary).first);
  GoRouter.of(ctx).go(path);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFonts();
    randomFactory = () => Random(42);
    nowFactory = () => _fixedNow;
  });

  testWidgets('store screenshots - app screens', tags: ['screenshots'], (
    tester,
  ) async {
    await _pumpApp(tester, onboarded: true, extra: const {});

    // Home
    _go(tester, '/home');
    await _settle(tester);
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/shot_home.png'),
    );
    await _saveShot(tester, 'home');

    // Study card revealed
    _go(tester, '/study');
    await _settle(tester);
    final reveal = find.text('Tap to reveal the answers');
    if (reveal.evaluate().isNotEmpty) {
      await tester.tap(reveal.first);
      await _settle(tester);
    }
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/shot_study.png'),
    );
    await _saveShot(tester, 'study');

    // Practice: start a session and answer one question for a graded state
    _go(tester, '/practice');
    await _settle(tester);
    final getStarted = find.text('Get started');
    if (getStarted.evaluate().isNotEmpty) {
      await tester.tap(getStarted.first);
      await _settle(tester);
    }
    final optionA = find.text('A');
    if (optionA.evaluate().isNotEmpty) {
      await tester.tap(optionA.first);
      await _settle(tester);
    }
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/shot_practice.png'),
    );
    await _saveShot(tester, 'practice');

    // Exam mid-run: start, reveal, mark one correct
    _go(tester, '/exam');
    await _settle(tester);
    final start = find.text('Start exam');
    if (start.evaluate().isNotEmpty) {
      await tester.tap(start.first);
      await _settle(tester);
    }
    final show = find.text('Show official answers');
    if (show.evaluate().isNotEmpty) {
      await tester.tap(show.first);
      await _settle(tester);
    }
    final right = find.text('I answered correctly');
    if (right.evaluate().isNotEmpty) {
      await tester.tap(right.first);
      await _settle(tester);
    }
    final show2 = find.text('Show official answers');
    if (show2.evaluate().isNotEmpty) {
      await tester.tap(show2.first);
      await _settle(tester);
    }
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/shot_exam.png'),
    );
    await _saveShot(tester, 'exam');

    // Stats
    _go(tester, '/stats');
    await _settle(tester);
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/shot_stats.png'),
    );
    await _saveShot(tester, 'stats');

    // Officials
    _go(tester, '/officials');
    await _settle(tester);
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/shot_officials.png'),
    );
    await _saveShot(tester, 'officials');

    // Reading test: start a session for the sentence card
    _go(tester, '/reading');
    await _settle(tester);
    final startReading = find.text('Get started');
    if (startReading.evaluate().isNotEmpty) {
      await tester.tap(startReading.first);
      await _settle(tester);
    }
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/shot_reading.png'),
    );
    await _saveShot(tester, 'reading');

    // Writing test: start a session for the dictation card
    _go(tester, '/writing');
    await _settle(tester);
    final startWriting = find.text('Get started');
    if (startWriting.evaluate().isNotEmpty) {
      await tester.tap(startWriting.first);
      await _settle(tester);
    }
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/shot_writing.png'),
    );
    await _saveShot(tester, 'writing');

    // N-400 interview practice with the officer-intent note revealed
    _go(tester, '/n400');
    await _settle(tester);
    final why = find.text('Why the officer asks this');
    if (why.evaluate().isNotEmpty) {
      await tester.tap(why.first);
      await _settle(tester);
    }
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/shot_n400.png'),
    );
    await _saveShot(tester, 'n400');

    // Listen mode: start playback for the question card with controls
    _go(tester, '/listen');
    await _settle(tester);
    final playAll = find.text('Play all questions');
    if (playAll.evaluate().isNotEmpty) {
      await tester.tap(playAll.first);
      await _settle(tester);
    }
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/shot_listen.png'),
    );
    await _saveShot(tester, 'listen');

    // Spoken interview: start, reveal official answers for the grading state
    _go(tester, '/interview');
    await _settle(tester);
    final startInterview = find.text('Start exam');
    if (startInterview.evaluate().isNotEmpty) {
      await tester.tap(startInterview.first);
      await _settle(tester);
    }
    final hear = find.text('Hear the official answers');
    if (hear.evaluate().isNotEmpty) {
      await tester.tap(hear.first);
      await _settle(tester);
    }
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/shot_interview.png'),
    );
    await _saveShot(tester, 'interview');

    // Study plan with the reminder enabled
    _go(tester, '/plan');
    await _settle(tester);
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/shot_plan.png'),
    );
    await _saveShot(tester, 'plan');
  });

  testWidgets('store screenshots - onboarding', tags: ['screenshots'], (
    tester,
  ) async {
    await _pumpApp(tester, onboarded: false, extra: const {});
    _go(tester, '/onboarding');
    await _settle(tester);
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/shot_onboarding.png'),
    );
    await _saveShot(tester, 'onboarding');
  });
}
