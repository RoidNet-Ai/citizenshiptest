/// RevenueCat configuration.
///
/// The public SDK keys are injected at build time:
///   flutter build appbundle --release \
///     --dart-define=RC_ANDROID_KEY=KEY --dart-define=RC_IOS_KEY=KEY
/// CI passes them from repo secrets (RC_ANDROID_KEY / RC_IOS_KEY). They are
/// RevenueCat's PUBLIC SDK keys (designed to ship in client binaries), but
/// they are never committed to the repo. Empty means: purchases disabled.
class IAPConfig {
  IAPConfig._();

  static const String rcAndroidKey =
      String.fromEnvironment('RC_ANDROID_KEY', defaultValue: '');
  static const String rcIosKey =
      String.fromEnvironment('RC_IOS_KEY', defaultValue: '');

  /// Entitlement that unlocks Pro across all products.
  static const String entitlement = 'pro';

  /// Offerings (RevenueCat dashboard owns contents and order).
  static const String offeringDefault = 'default';
  static const String offeringWelcome = 'welcome';

  /// Product ids (catalog-aligned; prefix is the applicationId).
  static const String productPrefix = 'com.roidnet.citizenshiptest';
  static const String pass1Week = '$productPrefix.pass_1week'; // 7 days
  static const String pass1Month = '$productPrefix.pass_1month'; // 30 days
  static const String proLifetime = '$productPrefix.pro_lifetime';
  static const String proYearly = '$productPrefix.pro_yearly';
  /// Legacy single-product id, not in the RevenueCat catalog. Kept for
  /// reference only; the paywall sells the products above.
  static const String unlockId = '$productPrefix.premium_onetime';
  /// Legacy package key of the retired single-product paywall.
  static const String unlockPackageKey = 'premium_onetime';

  static const String proLifetimeWelcome =
      '$productPrefix.pro_lifetime_welcome';

  /// Non-renewing passes get no expiry from RevenueCat on iOS: the app must
  /// grant Pro until purchaseDate + duration. Keep durations here.
  static const Map<String, int> passDurationDays = {
    pass1Week: 7,
    pass1Month: 30,
  };

  static bool get isConfigured =>
      rcAndroidKey.isNotEmpty || rcIosKey.isNotEmpty;

  /// SharedPreferences flag for the premium state; ad_service reads it to
  /// suppress ads for Pro users. Written by the IAP layer once it ships.
  static const String premiumStatusKey = 'is_premium';
}
