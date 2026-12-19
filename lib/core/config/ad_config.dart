import 'package:flutter/foundation.dart';

/// AdMob configuration.
///
/// Release builds use the real ad unit IDs from the AdMob console.
/// Debug/profile builds always use Google's official test IDs so no real
/// impressions are ever generated during development.
///
/// All five formats are wired: banner, native (own MediaView factory),
/// interstitial, rewarded and app open.
class AdConfig {
  // ── Real AdMob app IDs (release only) ──
  static const String _admobAppIdAndroidRelease =
      'ca-app-pub-1953373847953177~3671316849';
  static const String _admobAppIdIosRelease =
      'ca-app-pub-1953373847953177~8213197081';

  // ── Google official test app IDs (debug/profile) ──
  static const String _admobAppIdAndroidDebug =
      'ca-app-pub-3940256099942544~3347511713';
  static const String _admobAppIdIosDebug =
      'ca-app-pub-3940256099942544~1458002511';

  static String get admobAppIdAndroid =>
      kReleaseMode ? _admobAppIdAndroidRelease : _admobAppIdAndroidDebug;
  static String get admobAppIdIos =>
      kReleaseMode ? _admobAppIdIosRelease : _admobAppIdIosDebug;

  // ── Real unit IDs (release) ──
  static const String _bannerAndroidRelease =
      'ca-app-pub-1953373847953177/1396507297';
  static const String _interstitialAndroidRelease =
      'ca-app-pub-1953373847953177/2120055315';
  static const String _rewardedAndroidRelease =
      'ca-app-pub-1953373847953177/3886939262';
  static const String _appOpenAndroidRelease =
      'ca-app-pub-1953373847953177/7666402171';

  static const String _bannerIosRelease =
      'ca-app-pub-1953373847953177/1103708303';
  static const String _interstitialIosRelease =
      'ca-app-pub-1953373847953177/1601180569';
  static const String _rewardedIosRelease =
      'ca-app-pub-1953373847953177/8700282249';
  static const String _appOpenIosRelease =
      'ca-app-pub-1953373847953177/8069726854';
  static const String _nativeAndroidRelease =
      'ca-app-pub-1953373847953177/2605647185';
  static const String _nativeIosRelease =
      'ca-app-pub-1953373847953177/7387200573';

  static String get bannerAdUnitId => kReleaseMode
      ? (defaultTargetPlatform == TargetPlatform.iOS
          ? _bannerIosRelease
          : _bannerAndroidRelease)
      : (defaultTargetPlatform == _bannerIosDebug);

  static String get interstitialAdUnitId => kReleaseMode
      ? (defaultTargetPlatform == TargetPlatform.iOS
          ? _interstitialIosRelease
          : _interstitialAndroidRelease)
      : (defaultTargetPlatform == _interstitialIosDebug);

  static String get rewardedAdUnitId => kReleaseMode
      ? (defaultTargetPlatform == TargetPlatform.iOS
          ? _rewardedIosRelease
          : _rewardedAndroidRelease)
      : (defaultTargetPlatform == _rewardedIosDebug);

  static String get appOpenAdUnitId => kReleaseMode
      ? (defaultTargetPlatform == TargetPlatform.iOS
          ? _appOpenIosRelease
          : _appOpenAndroidRelease)
      : (defaultTargetPlatform == _appOpenIosDebug);

  static String get nativeAdUnitId => kReleaseMode
      ? (defaultTargetPlatform == TargetPlatform.iOS
          ? _nativeIosRelease
          : _nativeAndroidRelease)
      : (defaultTargetPlatform == _nativeIosDebug);

  // ── Age targeting / content rating ──
  static const bool tagForChildDirectedTreatment = false;
  static const String maxAdContentRating = 'G';

  /// True only when a real unit id is configured for this build.
  /// No test id is ever used as a fallback: without a real unit the app
  /// shows no ads at all.
  static bool get isConfigured => _bannerAndroidRelease.isNotEmpty || _bannerIosRelease.isNotEmpty;
}

