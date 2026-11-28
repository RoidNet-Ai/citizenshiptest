import 'package:citizenship_test/app.dart';
import 'package:citizenship_test/core/store/app_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

Future<void> bootWithPrefs(
  WidgetTester tester,
  Map<String, Object> seed, {
  bool home = false,
}) async {
  // Drop cached asset futures from earlier tests in this file: a bank load
  // cached during a torn-down test would never complete in this test's zone.
  rootBundle.clear();
  SharedPreferences.setMockInitialValues(seed);
  final prefs = await SharedPreferences.getInstance();
  await tester.runAsync(() async {
    await tester.pumpWidget(
      ProviderScope(
        // Fresh container per boot: re-pumping the same widget type keeps
        // the old ProviderScope (and its provider state) alive otherwise.
        key: ValueKey(seed),
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const CitizenshipApp(),
      ),
    );
    await tester.pump();
    // Splash shows branding, then routes after its delay; real async time so
    // the bundled bank load (real file I/O) completes.
    await Future.delayed(const Duration(milliseconds: 2300));
    await tester.pump();
  });
  await tester.pumpAndSettle();
  if (home) {
    // The app's GoRouter is a top-level singleton shared across tests in
    // this file; it keeps its last location, so navigate explicitly.
    final ctx = tester.element(find.byType(RepaintBoundary).first);
    GoRouter.of(ctx).go('/home');
    // Bounded pumps: home keeps a repeating animation, so pumpAndSettle
    // would time out. Wait for the bank load (real file I/O) to finish.
    for (var i = 0; i < 40 && find.byType(ListView).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pump(const Duration(milliseconds: 120));
    }
  }
}

Map<String, Object> onboardedSeed({String interviewDate = ''}) => {
  'onboarded': true,
  'testVersion': '2025',
  'mode6520': false,
  'stateCode': 'CA',
  'themeCode': 'light',
  'interviewDate': interviewDate,
};

void main() {
  testWidgets('app boots through splash to onboarding on first run', (
    tester,
  ) async {
    await bootWithPrefs(tester, const {});
    expect(find.text('Pass your U.S. citizenship test'), findsOneWidget);
  });

  testWidgets('home shows countdown card for a future interview date', (
    tester,
  ) async {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    await bootWithPrefs(
      tester,
      onboardedSeed(interviewDate: isoDate(tomorrow)),
      home: true,
    );
    expect(find.text('Interview countdown'), findsOneWidget);
    expect(find.text('Your interview is tomorrow!'), findsOneWidget);
  });

  testWidgets('countdown card says today on the interview day', (
    tester,
  ) async {
    await bootWithPrefs(
      tester,
      onboardedSeed(interviewDate: isoDate(DateTime.now())),
      home: true,
    );
    expect(find.text('Your interview is today!'), findsOneWidget);
  });

  testWidgets('countdown card shows days remaining', (tester) async {
    final later = DateTime.now().add(const Duration(days: 5));
    await bootWithPrefs(
      tester,
      onboardedSeed(interviewDate: isoDate(later)),
      home: true,
    );
    expect(find.text('5 days until your interview'), findsOneWidget);
  });

  testWidgets('no countdown card when unset or in the past', (tester) async {
    await bootWithPrefs(tester, onboardedSeed(), home: true);
    expect(find.text('Interview countdown'), findsNothing);

    final past = DateTime.now().subtract(const Duration(days: 2));
    await bootWithPrefs(
      tester,
      onboardedSeed(interviewDate: isoDate(past)),
      home: true,
    );
    expect(find.text('Interview countdown'), findsNothing);
  });
}
