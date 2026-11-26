import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citizenship_test/app.dart';
import 'package:citizenship_test/core/store/app_store.dart';

Future<void> _loadFonts() async {
  final data = await File('test/fonts/InterVariable.ttf').readAsBytes();
  final loader = FontLoader('Roboto')
    ..addFont(Future.value(ByteData.sublistView(data)));
  await loader.load();
}

Map<String, Object> _seed({required bool onboarded}) {
  final now = DateTime.now();
  final dates = List.generate(6, (i) {
    final d = now.subtract(Duration(days: i + 1));
    return d.toIso8601String().substring(0, 10);
  });
  final correct = <String, int>{};
  final asked = <String, int>{};
  for (var i = 1; i <= 30; i++) {
    correct['$i'] = (i % 3) + 1;
    asked['$i'] = (i % 3) + 2;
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
    'wrongCounts': jsonEncode({'7': 1, '12': 1, '21': 2, '45': 1}),
    'bookmarks': ['3', '21', '58'],
    'examHistory': exams,
    'studyDates': dates,
  };
}

Future<void> _pumpApp(WidgetTester tester,
    {required bool onboarded, required Map<String, Object> extra}) async {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(_seed(onboarded: onboarded)..addAll(extra));
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const CitizenshipApp(),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 2600));
  await tester.pumpAndSettle(const Duration(milliseconds: 100));
}

void _go(WidgetTester tester, String path) {
  final ctx = tester.element(find.byType(RepaintBoundary).first);
  GoRouter.of(ctx).go(path);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  testWidgets('store screenshots', tags: ['screenshots'], (tester) async {
    // 1. Onboarding welcome
    await _pumpApp(tester, onboarded: false, extra: const {});
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_onboarding.png'));

    // 2. Home
    await _pumpApp(tester, onboarded: true, extra: const {});
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_home.png'));

    // 3. Study card revealed
    _go(tester, '/study');
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    final reveal = find.text('Tap to reveal the answers');
    if (reveal.evaluate().isNotEmpty) {
      await tester.tap(reveal.first);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
    }
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_study.png'));

    // 4. Practice answered
    _go(tester, '/practice');
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_practice.png'));

    // 5. Exam mid-run
    _go(tester, '/exam');
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    final start = find.text('Start exam');
    if (start.evaluate().isNotEmpty) {
      await tester.tap(start.first);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
    }
    final reveal2 = find.text('Tap to reveal the answers');
    if (reveal2.evaluate().isNotEmpty) {
      await tester.tap(reveal2.first);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
    }
    final correctBtn = find.text('Correct');
    if (correctBtn.evaluate().isNotEmpty) {
      await tester.tap(correctBtn.first);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
    }
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_exam.png'));

    // 6. Stats
    _go(tester, '/stats');
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_stats.png'));

    // 7. Officials
    _go(tester, '/officials');
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_officials.png'));
  });
}
