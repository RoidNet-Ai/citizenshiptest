// Owner-rules guard test (Muhammad, 2026-12-15) — copy to
// test/owner_rules_guard_test.dart in every RoidNet app and keep green
// in CI. Do not weaken it to pass; fix the app instead.
// Fails on: Arabic-Indic digits in lib/ (incl. ARB), a Turkish (+90)
// number in lib/, a phone number rendered as text, an Arabic-locale
// NumberFormat (digit conversion), a WhatsApp prefilled message
// that is not the approved app-development text, a fat bottom bar
// (height literal >= 80 in a file with a bottom navigation bar),
// icon-only delete/edit with no text label in the same file, a
// reserved banner placeholder height, or (when ARB files exist)
// no first-entry explanation strings. Store-image freshness after
// a redesign cannot be unit-tested; it is a flutter-review visual
// checklist item — never fake a test for it.
import 'dart:io';

import 'package:citizenship_test/core/config/app_config.dart';
import 'package:citizenship_test/core/widgets/roidnet_settings_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final libDir = Directory('lib');
  final files = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) =>
          f.path.endsWith('.dart') ||
          f.path.endsWith('.arb') ||
          f.path.endsWith('.json'))
      .toList();
  String read(File f) => f.readAsStringSync();
  bool isConfig(File f) => f.path.endsWith('app_config.dart');

  test('no Arabic-Indic digits in lib (Latin 0-9 only)', () {
    for (final f in files) {
      for (final rune in read(f).runes) {
        final eastern = (rune >= 0x0660 && rune <= 0x0669) ||
            (rune >= 0x06F0 && rune <= 0x06F9);
        expect(eastern, isFalse,
            reason: '${f.path} contains Arabic-Indic digits; use 0-9');
      }
    }
  });

  test('no Turkish number and no number rendered as text', () {
    final turkish = RegExp(r'\+90[\s\-]?5|9055\d|0090');
    final rendered = RegExp(r'Text\([^)]*(whatsappNumber|contactPhone)');
    for (final f in files) {
      final src = read(f);
      expect(turkish.hasMatch(src), isFalse,
          reason: '${f.path} contains a Turkish (+90) number');
      expect(rendered.hasMatch(src), isFalse,
          reason: '${f.path} renders a phone number as text');
      if (!isConfig(f)) {
        expect(src.contains('+963') || src.contains('963933'), isFalse,
            reason:
                '${f.path} hardcodes the WhatsApp number outside AppConfig');
      }
    }
  });

  test('no Arabic-locale NumberFormat (digit conversion)', () {
    final arabicFormat = RegExp(r"NumberFormat[^;]*'ar");
    for (final f in files.where((f) => f.path.endsWith('.dart'))) {
      expect(arabicFormat.hasMatch(read(f)), isFalse,
          reason:
              "${f.path} formats numbers with an Arabic locale; use 'en'");
    }
  });

  test('WhatsApp message follows contact-by-market rule', () {
    final all = files.map(read).join('\n');
    // Arabic UI: development-services message. English/US UI: app support
    // only, never selling development services (Muhammad, 2026-12-18).
    expect(all.contains('أرغب في الاستفسار عن خدمات تطوير التطبيقات'),
        isTrue,
        reason: 'approved Arabic WhatsApp message missing');
    expect(all.contains('I need help with the'), isTrue,
        reason: 'English WhatsApp message must be app support');
    expect(all.contains('inquire about custom app development'), isFalse,
        reason: 'English UI must not sell development services');
    expect(all.contains('ملاحظات تطبيق'), isFalse,
        reason: 'app-notes WhatsApp message is forbidden');
  });

  test('slim bottom bar (no fat height literal)', () {
    final fat = RegExp(r'height:\s*(8\d|9\d|1\d\d)(\.0)?\b');
    for (final f in files.where((f) => f.path.endsWith('.dart'))) {
      final src = read(f);
      final hasBar = src.contains('NavigationBar') ||
          src.contains('BottomNavigationBar') ||
          src.contains('bottomNavigationBar');
      if (hasBar) {
        expect(fat.hasMatch(src), isFalse,
            reason:
                '${f.path} sets a fat bottom-bar height; keep it slim '
                '(~56-64dp incl. safe area)');
      }
    }
  });

  test('edit/delete are clear text actions, not icon-only', () {
    // A per-file regex cannot see the widget tree. It catches an obvious
    // icon-only action, and it cannot prove that a file which passes has a label
    // on the widget that matters: it reads green on the strength of any 'delete'
    // or 'edit' anywhere in the file, including the icon's own name, which is why
    // settings_page.dart passes on Icons.delete_forever alone. Treat a pass as
    // "nothing obvious", never as proof.
    //
    // Exact identifiers, not substrings: 'Icons.edit' matched Icons.edit_note (a
    // category glyph) and 'Icons.remove_circle' matched a stepper's minus, so two
    // apps failed on pictures rather than on actions.
    final actionIcon = RegExp(
        r'Icons\.(edit|edit_outlined|delete|delete_outline|delete_forever|'
        r'remove_circle|remove_circle_outline)\b');
    for (final f in files.where((f) => f.path.endsWith('.dart'))) {
      final src = read(f);
      final hasIcon = actionIcon.hasMatch(src);
      if (hasIcon) {
        final hasText = src.contains('Text(') &&
            (src.contains('delete') ||
                src.contains('edit') ||
                src.contains('حذف') ||
                src.contains('تعديل'));
        expect(hasText, isTrue,
            reason:
                '${f.path} has icon-only edit/delete; add clear text '
                'buttons (Edit/Delete, تعديل/حذف)');
      }
    }
  });

  test('no reserved banner placeholder height', () {
    final reserved = RegExp(
        r'(banner|BannerAd|adWidget)[^;]{0,200}SizedBox\(\s*height:\s*[4-9]\d',
        dotAll: true);
    for (final f in files.where((f) => f.path.endsWith('.dart'))) {
      expect(reserved.hasMatch(read(f)), isFalse,
          reason:
              '${f.path} reserves empty banner space; collapse to '
              'SizedBox.shrink() while loading/no-fill/Pro');
    }
  });

  test('first-entry explanation strings exist (when ARB present)', () {
    final arb = files.where((f) => f.path.endsWith('.arb')).toList();
    if (arb.isEmpty) return;
    final all = arb.map(read).join('\n').toLowerCase();
    final explained = all.contains('howitworks') ||
        all.contains('how_it_works') ||
        all.contains('explain') ||
        all.contains('firsttime') ||
        all.contains('first_time') ||
        all.contains('onboarding');
    expect(explained, isTrue,
        reason:
            'no first-entry explanation/onboarding strings in ARB; '
            'non-obvious features must explain themselves on first '
            'entry with a simple example');
  });
  test('double-press back to exit stays wired at the shell', () {
    final app = File('lib/app.dart').readAsStringSync();
    expect(app.contains('PopScope'), isTrue);
    expect(app.contains('Press back again to exit'), isTrue);
    expect(app.contains('اضغط مرة ثانية للخروج'), isTrue);
    expect(app.contains('Duration(seconds: 2)'), isTrue);
    expect(app.contains('goBranch(0)'), isTrue);
  });

  test('Apple privacy: no tracking string, 9 types, empty domains', () {
    final ios = Directory('ios');
    for (final f in ios.listSync(recursive: true).whereType<File>()) {
      if (f.path.endsWith('.strings') || f.path.endsWith('.plist')) {
        expect(
          f.readAsStringSync().contains('NSUserTrackingUsageDescription'),
          isFalse,
          reason: '${f.path} must not declare tracking',
        );
      }
    }
    final manifest =
        File('ios/Runner/PrivacyInfo.xcprivacy').readAsStringSync();
    expect(manifest.contains('<key>NSPrivacyTracking</key>'), isTrue);
    final types =
        '<key>NSPrivacyCollectedDataType</key>'.allMatches(manifest).length;
    expect(types, 9, reason: 'exactly 9 collected types');
    expect(manifest.contains('doubleclick'), isFalse);
    expect(
      manifest.contains(
        '<key>NSPrivacyTrackingDomains</key>\n\t<array/>',
      ),
      isTrue,
      reason: 'tracking domains must be an empty array',
    );
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('app_tracking_transparency'), isFalse);
  });

  test('contact URLs follow the market rule exactly', () {
    // English/US: app support only, never development sales.
    final en = Uri.parse(AppConfig.getWhatsappUrl('en'));
    expect(en.host, 'wa.me');
    expect(en.queryParameters['text'],
        'Hello, I need help with the (${AppConfig.appNameEn}) app.');
    expect(AppConfig.whatsappMessage('en').toLowerCase(),
        isNot(contains('development')));
    // Arabic: development-services message, Arabic only.
    expect(AppConfig.whatsappMessage('ar'),
        contains('أرغب في الاستفسار عن خدمات تطوير التطبيقات المخصصة'));
    // Support email is info@roidnet.com.
    expect(AppConfig.supportEmail, 'info@roidnet.com');
    expect(AppConfig.getSupportEmailUrl(),
        startsWith('mailto:info@roidnet.com?subject='));
  });

  testWidgets('English settings: email first, WhatsApp secondary',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      supportedLocales: [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(body: SingleChildScrollView(child: RoidnetSettingsSection())),
    ));
    await tester.pump();
    expect(find.text('Email support'), findsOneWidget);
    expect(find.text('WhatsApp support'), findsOneWidget);
    final emailY = tester.getTopLeft(find.byKey(const Key('contact-email'))).dy;
    final waY =
        tester.getTopLeft(find.byKey(const Key('contact-whatsapp'))).dy;
    expect(emailY, lessThan(waY),
        reason: 'English UI must lead with support email');
    // Number never rendered as text.
    expect(find.textContaining('+963'), findsNothing);
    expect(find.textContaining('963933'), findsNothing);
  });

  testWidgets('Arabic settings: WhatsApp first', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('ar'),
      supportedLocales: [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(body: SingleChildScrollView(child: RoidnetSettingsSection())),
    ));
    await tester.pump();
    expect(find.text('تواصل معنا عبر واتساب'), findsOneWidget);
    final emailY = tester.getTopLeft(find.byKey(const Key('contact-email'))).dy;
    final waY =
        tester.getTopLeft(find.byKey(const Key('contact-whatsapp'))).dy;
    expect(waY, lessThan(emailY),
        reason: 'Arabic UI must lead with WhatsApp');
    expect(find.textContaining('+963'), findsNothing);
  });
}
