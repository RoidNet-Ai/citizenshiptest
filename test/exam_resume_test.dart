// Resumable mock exam: a saved in-progress session offers a resume entry on
// the exam intro and on the home screen, and restores position and grading.
import 'dart:convert';

import 'package:citizenship_test/app.dart';
import 'package:citizenship_test/core/store/app_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, Object> _seed() => {
      'onboarded': true,
      'testVersion': '2025',
      'stateCode': 'CA',
      'languageCode': 'en',
      'exam_session_v1': jsonEncode({
        'version': '2025',
        'mode6520': false,
        'ns': [for (var n = 1; n <= 20; n++) n],
        'index': 3,
        'correct': 2,
        'wrong': 1,
      }),
    };

Future<void> _boot(WidgetTester tester, Map<String, Object> seed) async {
  rootBundle.clear();
  SharedPreferences.setMockInitialValues(seed);
  final prefs = await SharedPreferences.getInstance();
  await tester.runAsync(() async {
    await tester.pumpWidget(
      ProviderScope(
        key: ValueKey(seed),
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const CitizenshipApp(),
      ),
    );
    await tester.pump();
    await Future.delayed(const Duration(milliseconds: 2300));
    await tester.pump();
  });
  await tester.pumpAndSettle();
}

void _go(WidgetTester tester, String path) {
  final ctx = tester.element(find.byType(RepaintBoundary).first);
  GoRouter.of(ctx).go(path);
}

void main() {
  testWidgets('saved session offers resume on home and exam intro',
      (tester) async {
    await _boot(tester, _seed());

    // Home shows the resume card.
    _go(tester, '/home');
    await tester.pumpAndSettle();
    expect(find.text('Resume mock exam'), findsOneWidget);
    expect(find.text('3 of 20 answered'), findsOneWidget);

    // Exam intro shows the resume button and restores position + grading.
    _go(tester, '/exam');
    await tester.pumpAndSettle();
    expect(find.textContaining('Resume mock exam'), findsWidgets);
    await tester.tap(find.textContaining('Resume mock exam').last);
    await tester.pumpAndSettle();
    expect(find.text('4/20'), findsOneWidget);
    expect(find.text('2 right'), findsOneWidget);
    expect(find.text('1 wrong'), findsOneWidget);
  });

  testWidgets('no saved session: plain start, no resume entries',
      (tester) async {
    final seed = _seed()..remove('exam_session_v1');
    await _boot(tester, seed);
    _go(tester, '/exam');
    await tester.pumpAndSettle();
    expect(find.textContaining('Resume mock exam'), findsNothing);
    expect(find.text('Start exam'), findsOneWidget);
  });
}
