import 'package:flutter/foundation.dart';

/// AdMob configuration.
///
/// Release builds use the real ad unit IDs from the AdMob console (his
/// account, publisher ca-app-pub-1953373847953177). Debug and profile builds
/// serve nothing: no real impression is generated during development, and no
/// Google test unit is used as a fallback in any build path.
///
/// Five formats are wired: banner, native (own MediaView factory),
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

  /// A unit id is served only by a release build. Every other build gets an
  /// empty id, which switches the format off: a real unit id is never used in
  /// development and no Google test unit stands in for a missing one.
  static String _releaseUnit(String ios, String android) => !kReleaseMode
      ? ''
      : (defaultTargetPlatform == TargetPlatform.iOS ? ios : android);

  static String get bannerAdUnitId =>
      _releaseUnit(_bannerIosRelease, _bannerAndroidRelease);

  static String get interstitialAdUnitId =>
      _releaseUnit(_interstitialIosRelease, _interstitialAndroidRelease);

  static String get rewardedAdUnitId =>
      _releaseUnit(_rewardedIosRelease, _rewardedAndroidRelease);

  static String get appOpenAdUnitId =>
      _releaseUnit(_appOpenIosRelease, _appOpenAndroidRelease);

  static String get nativeAdUnitId =>
      _releaseUnit(_nativeIosRelease, _nativeAndroidRelease);

  // ── Age targeting / content rating ──
  static const bool tagForChildDirectedTreatment = false;
  static const String maxAdContentRating = 'G';

  /// True only when this build has a real banner unit id to serve with.
  /// No test id is ever used as a fallback: a build without a real unit id
  /// runs with advertising switched off.
  static bool get isConfigured => bannerAdUnitId.isNotEmpty;
}

