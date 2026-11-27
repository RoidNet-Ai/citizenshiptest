import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citizenship_test/app.dart';
import 'package:citizenship_test/core/services/pro_service.dart';
import 'package:citizenship_test/core/store/app_store.dart';

/// Larger-type audit: every primary screen must render without overflow at
/// the app's maximum text scale (1.3). RenderFlex overflows throw in debug
/// builds, so a clean pump at max scale is the check. Contrast ratios are
/// covered by contrast_audit_test.dart.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Real glyphs, real metrics: without registered fonts the headless
    // renderer measures fallback boxes, which are wider than any real
    // glyph and produce overflow failures no device ever sees.
    final data = await File('test/fonts/InterVariable.ttf').readAsBytes();
    final loader = FontLoader('Roboto')
      ..addFont(Future.value(ByteData.sublistView(data)));
    await loader.load();
    for (final entry in const {
      'NotoSansArabic': [
        'NotoSansArabic-Regular.ttf',
        'NotoSansArabic-Bold.ttf',
      ],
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
    final icons =
        await File('test/fonts/MaterialIcons-Regular.otf').readAsBytes();
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons)));
    await iconLoader.load();
  });

  Future<void> pumpAtMaxScale(WidgetTester tester, String route) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'onboarded': true,
      'testVersion': '2025',
      'stateCode': 'CA',
      'textScale': 1.3,
      'languageCode': 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    // Pro unlocked so gated screens render their real content.
    ProService.proNotifier.value = true;
    addTearDown(() => ProService.proNotifier.value = false);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const CitizenshipApp(),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(milliseconds: 2600));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    final ctx = tester.element(find.byType(RepaintBoundary).first);
    GoRouter.of(ctx).go(route);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  const routes = [
    '/home',
    '/study',
    '/exam',
    '/stats',
    '/settings',
    '/practice',
    '/flashcards',
    '/mistakes',
    '/listen',
    '/reading',
    '/writing',
    '/n400',
    '/officials',
    '/plan',
    '/challenge',
  ];

  for (final route in routes) {
    testWidgets('no overflow at 1.3x text scale: $route', (tester) async {
      await pumpAtMaxScale(tester, route);
      expect(tester.takeException(), isNull);
    });
  }
}
