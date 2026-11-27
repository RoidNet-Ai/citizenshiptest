import 'dart:io' show Platform;

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

/// Firebase bootstrap (analytics + crashlytics). Fully optional: without
/// google-services.json / GoogleService-Info.plist in the build (local dev,
/// widget tests) the app runs exactly the same, just without reporting.
/// Init failures are swallowed so a missing or stale config never breaks
/// the app.
class FirebaseService {
  FirebaseService._();

  static bool _ready = false;

  /// True when Firebase initialized successfully this run.
  static bool get isReady => _ready;

  static bool get _isTest =>
      kIsWeb || Platform.environment.containsKey('FLUTTER_TEST');

  /// Initializes Firebase. Call once in main() before anything else that
  /// might report (RoidNet boot order: Firebase -> ATT -> ads).
  static Future<void> init() async {
    if (!AppConfig.firebaseEnabled || _isTest) return;
    try {
      await Firebase.initializeApp();
      FlutterError.onError =
          FirebaseCrashlytics.instance.recordFlutterError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
      await FirebaseAnalytics.instance.logAppOpen();
      _ready = true;
    } catch (e) {
      // Missing platform config (unregistered app, dev build) or no
      // network: the app works without Firebase.
      debugPrint('Firebase init skipped: $e');
    }
  }

  /// Logs a custom analytics event. No-op unless Firebase is live.
  static Future<void> logEvent(String name,
      [Map<String, Object>? params]) async {
    if (!_ready) return;
    try {
      await FirebaseAnalytics.instance.logEvent(name: name, parameters: params);
    } catch (_) {}
  }
}
