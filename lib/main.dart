import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:in_app_review/in_app_review.dart';

import 'app.dart';
import 'core/l10n/strings.dart';
import 'core/services/firebase_service.dart';
import 'core/services/pro_service.dart';
import 'core/store/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // RoidNet boot order: Firebase first (analytics + crashlytics), then
  // ATT and ads run on the splash screen. No-op without platform config.
  await FirebaseService.init();
  final prefs = await SharedPreferences.getInstance();
  // Strings follow the stored language; first run uses the device language.
  final storedLang = prefs.getString('languageCode');
  if (storedLang == null) {
    final device = WidgetsBinding.instance.platformDispatcher.locale
        .languageCode;
    S.setLocale(S.supportedCodes.contains(device) ? device : 'en');
    await prefs.setString('languageCode', S.locale);
  } else {
    S.setLocale(storedLang);
  }
  // RevenueCat / Pro state (no-op without dart-define keys, e.g. tests).
  unawaited(ProService.init());
  // Ads init moved to the splash screen: on iOS the ATT prompt must be
  // answered before the ads SDK is touched. UMP consent runs inside
  // AdService.init; the cold-start app open ad shows once consent and the
  // first load complete. No-op in widget tests.
  final opens = (prefs.getInt('open_count') ?? 0) + 1;
  await prefs.setInt('open_count', opens);
  if (opens == 3) {
    // Smart review prompt: 3rd open, a few seconds after launch.
    Future.delayed(const Duration(seconds: 3), () async {
      final r = InAppReview.instance;
      if (await r.isAvailable()) await r.requestReview();
    });
  }
  runApp(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const CitizenshipApp(),
    ),
  );
}
