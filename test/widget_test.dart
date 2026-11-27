import 'package:citizenship_test/app.dart';
import 'package:citizenship_test/core/store/app_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app boots through splash to onboarding on first run', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    // Splash loads the bundled question banks with real file I/O and waits
    // on real timers; fake test time can starve the asset read once the
    // asset grows large. Boot the whole splash in real async time.
    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [prefsProvider.overrideWithValue(prefs)],
          child: const CitizenshipApp(),
        ),
      );
      await tester.pump();
      // Splash shows branding, then routes to onboarding after its delay.
      expect(find.text('Citizenship Test'), findsOneWidget);
      await Future.delayed(const Duration(milliseconds: 2300));
      await tester.pump();
    });
    await tester.pumpAndSettle();
    expect(find.text('Pass your U.S. citizenship test'), findsOneWidget);
  });
}
