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
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const CitizenshipApp(),
      ),
    );
    await tester.pump();
    // Splash shows branding, then routes to onboarding after the min delay.
    expect(find.text('Citizenship Test'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Pass your U.S. citizenship test'), findsOneWidget);
  });
}
