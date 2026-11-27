import 'package:citizenship_test/core/store/app_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> makeContainer(Map<String, Object> initial) async {
    SharedPreferences.setMockInitialValues(initial);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    // Force the notifier to build.
    container.read(appProvider);
    return container;
  }

  test('pinning a preferred answer persists and round-trips', () async {
    final c = await makeContainer({});
    final store = c.read(appProvider.notifier);

    await store.setPreferredAnswer('2025', 87, 'Cherokee');
    expect(c.read(appProvider).preferredAnswers['2025:87'], 'Cherokee');

    // The pin is written through to prefs.
    final raw = (await SharedPreferences.getInstance()).getString(
      'preferredAnswers',
    );
    expect(raw, isNotNull);
    expect(raw, contains('Cherokee'));
  });

  test('re-pinning the same answer clears it; a different one replaces', () async {
    final c = await makeContainer({});
    final store = c.read(appProvider.notifier);

    await store.setPreferredAnswer('2025', 87, 'Cherokee');
    await store.setPreferredAnswer('2025', 87, 'Navajo');
    expect(c.read(appProvider).preferredAnswers['2025:87'], 'Navajo');

    await store.setPreferredAnswer('2025', 87, 'Navajo');
    expect(c.read(appProvider).preferredAnswers.containsKey('2025:87'), false);
  });

  test('null clears the pin', () async {
    final c = await makeContainer({});
    final store = c.read(appProvider.notifier);

    await store.setPreferredAnswer('2025', 1, 'Supreme law of the land');
    await store.setPreferredAnswer('2025', 1, null);
    expect(c.read(appProvider).preferredAnswers.isEmpty, true);
  });

  test('saved pins load from prefs on build', () async {
    final c = await makeContainer({
      'preferredAnswers': '{"2025:87":"Cherokee","2008:12":"the President"}',
    });
    final state = c.read(appProvider);
    expect(state.preferredAnswers['2025:87'], 'Cherokee');
    expect(state.preferredAnswers['2008:12'], 'the President');
  });
}
