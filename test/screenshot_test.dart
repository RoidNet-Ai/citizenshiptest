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
import 'package:citizenship_test/core/l10n/strings.dart';
import 'package:citizenship_test/core/config/random_factory.dart';
import 'package:citizenship_test/core/services/pro_service.dart';
import 'package:citizenship_test/core/store/app_store.dart';

Future<void> _loadFonts() async {
  final data = await File('test/fonts/InterVariable.ttf').readAsBytes();
  final loader = FontLoader('Roboto')
    ..addFont(Future.value(ByteData.sublistView(data)));
  await loader.load();
  // Script fallbacks matching ThemeData.fontFamilyFallback: without these,
  // Arabic / Devanagari / CJK strings render as boxes in headless captures.
  for (final entry in const {
    'NotoSansArabic': ['NotoSansArabic-Regular.ttf', 'NotoSansArabic-Bold.ttf'],
    'NotoSansDevanagari': [
      'NotoSansDevanagari-Regular.ttf',
      'NotoSansDevanagari-Bold.ttf',
    ],
    'NotoSansSC': ['NotoSansSC-Regular.ttf', 'NotoSansSC-Bold.ttf'],
    'NotoSansKR': ['NotoSansKR.ttf'],
  }.entries) {
    final scriptLoader = FontLoader(entry.key);
    for (final file in entry.value) {
      final bytes = await File('test/fonts/$file').readAsBytes();
      scriptLoader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await scriptLoader.load();
  }
  // The app theme's family is Almarai (bundled asset); registering only
  // 'Roboto' left Latin text as Ahem boxes in headless captures.
  for (final spec in {
    'SourceSerif4': ['source_serif', ['SemiBold', 'Bold']],
    'SourceSans3': ['source_sans', ['Regular', 'Medium', 'SemiBold', 'Bold']],
  }.entries) {
    final l = FontLoader(spec.key);
    final dir = spec.value[0] as String;
    for (final w in spec.value[1] as List<String>) {
      l.addFont(
        File('assets/fonts/$dir/${spec.key}-$w.ttf')
            .readAsBytes()
            .then(ByteData.sublistView),
      );
    }
    await l.load();
  }
  final almarai = FontLoader('Almarai');
  for (final w in ['Light', 'Regular', 'Bold', 'ExtraBold']) {
    almarai.addFont(File('assets/fonts/almarai/Almarai-$w.ttf')
        .readAsBytes()
        .then(ByteData.sublistView));
  }
  await almarai.load();
  // Vietnamese diacritics are missing from Almarai; theme falls back here.
  final noto = FontLoader('NotoSans');
  for (final w in ['Regular', 'Bold']) {
    noto.addFont(File('assets/fonts/noto/NotoSans-$w.ttf')
        .readAsBytes()
        .then(ByteData.sublistView));
  }
  await noto.load();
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
  Key? scopeKey,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  // Drop cached asset futures from earlier tests in this file: a bank load
  // left pending at a previous test's teardown would otherwise be served
  // from the cache and never complete in this test's async zone.
  rootBundle.clear();
  SharedPreferences.setMockInitialValues(
    _seed(onboarded: onboarded)..addAll(extra),
  );
  final prefs = await SharedPreferences.getInstance();
  // Store captures show the full app: Pro unlocked (listen, drills, ...).
  ProService.proNotifier.value = true;
  addTearDown(() => ProService.proNotifier.value = false);
  // Key the scope: re-pumping the same widget type keeps the old container
  // (and its provider state) alive, so localized runs need a fresh one.
  await tester.pumpWidget(
    ProviderScope(
      key: scopeKey,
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
  // Give the REAL event loop a turn: provider asset I/O (the question
  // banks) cannot complete under fake test time, and without golden-file
  // comparisons (which runAsync internally) localized captures would stay
  // on the loading spinner forever.
  await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 250)));
  await tester.pump();
}

/// Capture the first RepaintBoundary at 3x and write it to test/captures for
/// the marketing-frame pipeline (goldens stay at logical size for regression).
/// It used to write to /tmp/storeshots, which meant the pipeline could only be
/// run on the machine that had just produced them.
Future<void> _saveShot(WidgetTester tester, String name) async {
  final dir = Directory('test/captures')..createSync(recursive: true);
  if (name.contains('/')) {
    Directory('${dir.path}/${name.substring(0, name.lastIndexOf('/'))}')
        .createSync(recursive: true);
  }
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

Future<void> _captureAll(
  WidgetTester tester, {
  required bool goldens,
  String prefix = '',
}) async {

    // Home
    _go(tester, '/home');
    await _settle(tester);
    if (!goldens) {
      // Localized runs have no golden comparisons (whose internal runAsync
      // turns flush asset I/O): poll the provider with real-time turns so
      // the captures never land on the loading spinner. NOTE: run each
      // localized capture test in its OWN flutter test invocation - after
      // the golden suite has run, rootBundle responses stop reaching later
      // tests in the same process and the provider never resolves.
      final el = tester.element(find.byType(RepaintBoundary).first);
      final container = ProviderScope.containerOf(el);
      for (var i = 0; i < 24; i++) {
        final st = container.read(banksProvider);
        if (st is AsyncData) break;
        debugPrint('waiting for banks ($prefix): $st');
        await tester.runAsync(
            () => Future.delayed(const Duration(milliseconds: 250)));
        await tester.pump();
      }
      debugPrint('banks final ($prefix): ${container.read(banksProvider)}');
    }
    if (goldens) {
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_home.png'),
      );
    }
    await _saveShot(tester, '${prefix}home');

    // Study card revealed
    _go(tester, '/study');
    await _settle(tester);
    final reveal = find.text(S.tapToReveal);
    if (reveal.evaluate().isNotEmpty) {
      await tester.tap(reveal.first);
      await _settle(tester);
    }
    if (goldens) {
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_study.png'),
      );
    }
    await _saveShot(tester, '${prefix}study');

    // Practice: start a session and answer one question for a graded state
    _go(tester, '/practice');
    await _settle(tester);
    final getStarted = find.text(S.getStarted);
    if (getStarted.evaluate().isNotEmpty) {
      await tester.tap(getStarted.first);
      await _settle(tester);
    }
    final optionA = find.text('A');
    if (optionA.evaluate().isNotEmpty) {
      await tester.tap(optionA.first);
      await _settle(tester);
    }
    if (goldens) {
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_practice.png'),
      );
    }
    await _saveShot(tester, '${prefix}practice');

    // Exam mid-run: start, reveal, mark one correct
    _go(tester, '/exam');
    await _settle(tester);
    final start = find.text(S.startExam);
    if (start.evaluate().isNotEmpty) {
      await tester.tap(start.first);
      await _settle(tester);
    }
    final show = find.text(S.showAnswers);
    if (show.evaluate().isNotEmpty) {
      await tester.tap(show.first);
      await _settle(tester);
    }
    final right = find.text(S.iAnsweredCorrectly);
    if (right.evaluate().isNotEmpty) {
      await tester.tap(right.first);
      await _settle(tester);
    }
    final show2 = find.text(S.showAnswers);
    if (show2.evaluate().isNotEmpty) {
      await tester.tap(show2.first);
      await _settle(tester);
    }
    if (goldens) {
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_exam.png'),
      );
    }
    await _saveShot(tester, '${prefix}exam');

    // Stats
    _go(tester, '/stats');
    await _settle(tester);
    if (goldens) {
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_stats.png'),
      );
    }
    await _saveShot(tester, '${prefix}stats');

    // Officials
    _go(tester, '/officials');
    await _settle(tester);
    if (goldens) {
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_officials.png'),
      );
    }
    await _saveShot(tester, '${prefix}officials');

    // Reading test: start a session for the sentence card
    _go(tester, '/reading');
    await _settle(tester);
    final startReading = find.text(S.getStarted);
    if (startReading.evaluate().isNotEmpty) {
      await tester.tap(startReading.first);
      await _settle(tester);
    }
    if (goldens) {
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_reading.png'),
      );
    }
    await _saveShot(tester, '${prefix}reading');

    // Writing test: start a session for the dictation card
    _go(tester, '/writing');
    await _settle(tester);
    final startWriting = find.text(S.getStarted);
    if (startWriting.evaluate().isNotEmpty) {
      await tester.tap(startWriting.first);
      await _settle(tester);
    }
    if (goldens) {
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_writing.png'),
      );
    }
    await _saveShot(tester, '${prefix}writing');

    // N-400 interview practice with the officer-intent note revealed
    _go(tester, '/n400');
    await _settle(tester);
    final why = find.text(S.whyOfficerAsks);
    if (why.evaluate().isNotEmpty) {
      await tester.tap(why.first);
      await _settle(tester);
    }
    if (goldens) {
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_n400.png'),
      );
    }
    await _saveShot(tester, '${prefix}n400');

    // Listen mode: start playback for the question card with controls
    _go(tester, '/listen');
    await _settle(tester);
    final playAll = find.text(S.playAll);
    if (playAll.evaluate().isNotEmpty) {
      await tester.tap(playAll.first);
      await _settle(tester);
    }
    if (goldens) {
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_listen.png'),
      );
    }
    await _saveShot(tester, '${prefix}listen');

    // Spoken interview: start and land on the voice-grading mic state -
    // the flagship Pro feature. State/election questions can't be voice-
    // graded (no mic button), so advance until a gradable question shows.
    _go(tester, '/interview');
    await _settle(tester);
    final startInterview = find.text(S.startExam);
    if (startInterview.evaluate().isNotEmpty) {
      await tester.tap(startInterview.first);
      await _settle(tester);
    }
    for (var tries = 0; tries < 3; tries++) {
      if (find.text(S.tapToSpeak).evaluate().isNotEmpty) break;
      final hear = find.text(S.hearOfficialAnswers);
      if (hear.evaluate().isEmpty) break;
      await tester.tap(hear.first);
      await _settle(tester);
      final right = find.text(S.iAnsweredCorrectly);
      if (right.evaluate().isEmpty) break;
      await tester.tap(right.first);
      await _settle(tester);
    }
    if (goldens) {
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_interview.png'),
      );
    }
    await _saveShot(tester, '${prefix}interview');

    // Study plan with the reminder enabled
    _go(tester, '/plan');
    await _settle(tester);
    if (goldens) {
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_plan.png'),
      );
    }
    await _saveShot(tester, '${prefix}plan');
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
    await _captureAll(tester, goldens: true);
  });

  for (final code in const ['ar', 'es', 'zh', 'zh-Hant', 'vi', 'tl', 'hi', 'ko']) {
    testWidgets('store screenshots - localized $code', tags: ['screenshots'], (
      tester,
    ) async {
      await _pumpApp(
        tester,
        onboarded: true,
        extra: {'languageCode': code},
        scopeKey: ValueKey('loc-$code'),
      );
      await _captureAll(tester, goldens: false, prefix: '$code/');
    });
  }

  // The official USCIS translations exist only for the 2008 bank, so the
  // localized passes above (2025) never show OfficialTranslationBlock. This
  // capture pumps ko + the 2008 bank and verifies the Korean block renders.
  testWidgets('translation block - ko on 2008 bank', tags: ['screenshots'], (
    tester,
  ) async {
    await _pumpApp(
      tester,
      onboarded: true,
      extra: {'languageCode': 'ko', 'testVersion': '2008'},
      scopeKey: const ValueKey('loc-ko-2008'),
    );
    _go(tester, '/study');
    await _settle(tester);
    final el = tester.element(find.byType(RepaintBoundary).first);
    final container = ProviderScope.containerOf(el);
    for (var i = 0; i < 24; i++) {
      final st = container.read(banksProvider);
      if (st is AsyncData) break;
      await tester.runAsync(
          () => Future.delayed(const Duration(milliseconds: 250)));
      await tester.pump();
    }
    final reveal = find.text(S.tapToReveal);
    if (reveal.evaluate().isNotEmpty) {
      await tester.tap(reveal.first);
      await _settle(tester);
    }
    // The block must be on screen, not just in the asset.
    expect(find.text(S.officialTranslation), findsWidgets);
    await _saveShot(tester, 'ko2008/study');
  });

  for (final code in ['en', 'ar', 'es', 'zh', 'zh-Hant', 'vi', 'tl', 'hi']) {
    testWidgets('process guide - $code', tags: ['screenshots'], (tester) async {
      await _pumpApp(
        tester,
        onboarded: true,
        extra: {'languageCode': code},
        scopeKey: ValueKey('guide-$code'),
      );
      _go(tester, '/guide');
      await _settle(tester);
      // Lazy FutureProvider: give the asset load real turns to land.
      for (var i = 0; i < 12; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
        await tester.pump();
        if (find.text('10').evaluate().isNotEmpty) break;
      }
      await _saveShot(tester, 'guide-$code/guide');
      await tester.pump(const Duration(seconds: 3)); // splash min-display timer
    });
  }

  testWidgets('settings voice toggle - en', tags: ['screenshots'], (tester) async {
    await _pumpApp(
      tester,
      onboarded: true,
      extra: const {},
      scopeKey: const ValueKey('settings-voice'),
    );
    _go(tester, '/settings');
    await _settle(tester);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await _settle(tester);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await _settle(tester);
    await _saveShot(tester, 'settings-voice/settings');
    await tester.pump(const Duration(seconds: 3)); // splash min-display timer
  });

  testWidgets('stats hardest questions - en', tags: ['screenshots'], (tester) async {
    await _pumpApp(
      tester,
      onboarded: true,
      extra: const {},
      scopeKey: const ValueKey('stats-hardest'),
    );
    _go(tester, '/stats');
    await _settle(tester);
    // In full-file runs the previous test's provider churn can leave the
    // stats list one event-loop turn behind; wait for it before dragging.
    for (var i = 0; i < 20 && find.byType(ListView).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await _settle(tester);
    await _saveShot(tester, 'stats-hardest/stats');
    await tester.pump(const Duration(seconds: 3)); // splash min-display timer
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
    // The splash keeps a min-display Future.delayed (1.8s + 0.25s) on the
    // successful bank-load path. Long captures flush it naturally; this
    // short one must flush it explicitly or the test ends with the timer
    // still pending.
    await tester.pump(const Duration(seconds: 3));
  });
}
