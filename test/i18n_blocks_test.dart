import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citizenship_test/app.dart';
import 'package:citizenship_test/core/l10n/strings.dart';
import 'package:citizenship_test/core/services/pro_service.dart';
import 'package:citizenship_test/core/store/app_store.dart';
import 'package:citizenship_test/core/widgets/official_translation_block.dart';
import 'package:citizenship_test/core/widgets/state_capital_chip.dart';

/// Localized UI coverage: the official USCIS translation block and the
/// state-capital chip must appear wherever answers are reviewed. These run
/// the full app in Arabic against the real bundled banks.
void main() {
  setUpAll(() async {
    final data = await File('test/fonts/InterVariable.ttf').readAsBytes();
    final loader = FontLoader('Roboto')
      ..addFont(Future.value(ByteData.sublistView(data)));
    await loader.load();
    final ar = FontLoader('NotoSansArabic');
    for (final f in [
      'NotoSansArabic-Regular.ttf',
      'NotoSansArabic-Bold.ttf',
    ]) {
      ar.addFont(Future.value(
          ByteData.sublistView(await File('test/fonts/$f').readAsBytes())));
    }
    await ar.load();
    final kr = FontLoader('NotoSansKR');
    kr.addFont(Future.value(ByteData.sublistView(
        await File('test/fonts/NotoSansKR.ttf').readAsBytes())));
    await kr.load();
    // Warm the asset cache in real time: rootBundle responses can stop
    // reaching later tests in the same process, and the bank providers
    // then never resolve. Cached assets resolve instantly in every test.
    for (final asset in [
      'assets/data/civics_2008.json',
      'assets/data/civics_2008_i18n.json',
      'assets/data/civics_2025.json',
      'assets/data/supplemental.json',
      'assets/data/states.json',
      'assets/data/reading_vocab.json',
      'assets/data/writing_vocab.json',
      'assets/data/n400.json',
    ]) {
      await rootBundle.loadString(asset);
    }
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(780, 1700);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'onboarded': true,
      'testVersion': '2008',
      'mode6520': false,
      'stateCode': 'CA',
      'themeCode': 'light',
      'languageCode': 'ar',
    });
    final prefs = await SharedPreferences.getInstance();
    ProService.proNotifier.value = true;
    addTearDown(() => ProService.proNotifier.value = false);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const CitizenshipApp(),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(milliseconds: 2600));
    // Real-time turns so the bundled banks finish loading.
    final el = tester.element(find.byType(RepaintBoundary).first);
    final container = ProviderScope.containerOf(el);
    for (var i = 0; i < 24; i++) {
      final st = container.read(banksProvider);
      if (st is AsyncData) break;
      await tester
          .runAsync(() => Future.delayed(const Duration(milliseconds: 250)));
      await tester.pump();
    }
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 250)));
    await tester.pump();
  }

  Future<void> settle(WidgetTester tester, [int n = 10]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 250)));
    await tester.pump();
  }

  void go(WidgetTester tester, String path) {
    GoRouter.of(tester.element(find.byType(RepaintBoundary).first)).go(path);
  }

  testWidgets('study card: translation block + capital chip', (tester) async {
    await pumpApp(tester);
    go(tester, '/study');
    await settle(tester);
    final reveal = find.text('اضغط لإظهار الأجوبة');
    if (reveal.evaluate().isNotEmpty) {
      await tester.tap(reveal.first);
      await settle(tester);
    }
    // The first card (#1) has an Arabic translation.
    expect(find.byType(OfficialTranslationBlock), findsOneWidget);
    expect(find.text(S.officialTranslation), findsWidgets);
    // Search the state-capital question (#44): the chip shows Sacramento.
    await tester.enterText(
        find.byType(TextField).first, 'capital of your state');
    await settle(tester);
    expect(find.byType(StateCapitalChip), findsOneWidget);
    expect(find.textContaining('Sacramento'), findsOneWidget);
  });

  testWidgets('practice feedback shows the translation block', (tester) async {
    await pumpApp(tester);
    go(tester, '/practice');
    await settle(tester);
    await tester.tap(find.byType(FilledButton).first);
    await settle(tester);
    final options = find.ancestor(
      of: find.byType(AnimatedContainer),
      matching: find.byType(InkWell),
    );
    expect(options, findsWidgets);
    await tester.tap(options.first);
    await settle(tester);
    // Feedback card is in a lazy list; scroll it into view first.
    await tester.scrollUntilVisible(
      find.byType(OfficialTranslationBlock),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    expect(find.byType(OfficialTranslationBlock), findsOneWidget);
  });

  testWidgets('exam reveal shows the translation block', (tester) async {
    await pumpApp(tester);
    go(tester, '/exam');
    await settle(tester);
    await tester.tap(find.byType(FilledButton).first);
    await settle(tester);
    await tester.tap(find.text(S.showAnswers));
    await settle(tester);
    expect(find.byType(OfficialTranslationBlock), findsOneWidget);
  });

  testWidgets('flashcard back shows the translation block', (tester) async {
    await pumpApp(tester);
    go(tester, '/flashcards');
    await settle(tester);
    await tester.tap(find.byType(FilledButton).first);
    await settle(tester);
    final card = find.ancestor(
      of: find.byType(AnimatedContainer),
      matching: find.byType(InkWell),
    );
    expect(card, findsWidgets);
    await tester.tap(card.first);
    await settle(tester);
    // The flashcard back is dark-styled with an inline block, not the
    // shared OfficialTranslationBlock widget: assert on its content.
    expect(find.text(S.officialTranslation), findsOneWidget);
  });

  testWidgets('listen mode shows the translation block', (tester) async {
    await pumpApp(tester);
    go(tester, '/listen');
    await settle(tester);
    final start = find.byType(FilledButton);
    expect(start, findsWidgets);
    await tester.tap(start.first);
    await settle(tester);
    expect(find.byType(OfficialTranslationBlock), findsOneWidget);
  });
}
