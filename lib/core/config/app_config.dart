/// Unified app configuration. All app-specific metadata and external links
/// live here; nothing is hardcoded elsewhere (RoidNet standards).
class AppConfig {
  static const String appNameEn = 'Citizenship Test Prep 2027';
  static const String appNameAr = 'اختبار الجنسية الأمريكية 2027';
  static const String packageName = 'com.roidnet.citizenshiptest';

  static String get packageSuffix =>
      packageName.replaceFirst('com.roidnet.', '');

  // Feature flags (hooks ready; no live third-party keys in this build).
  static const bool supportsHuawei = false;
  static const bool isReligiousApp = false;
  // google-services.json / GoogleService-Info.plist are registered via the
  // firebase_register workflow and committed; init is guarded either way.
  static const bool firebaseEnabled = true;
  // Ads: AdMob IDs wired (AdConfig). Real IDs in release, Google test IDs
  // in debug/profile. Placements: app open on start/resume; interstitial and
  // rewarded are loaded but need placement decisions before going live.
  static const bool adsEnabled = true;
  static const bool iapEnabled = true;

  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';

  // Branding & contacts
  static String get roidnetUrl =>
      'https://roidnet.com/?utm_source=$packageSuffix';
  static const String supportEmail = 'info@roidnet.com';
  static const String developerName = 'RoidNet';

  static const String appStoreId = '6839986972';
  static String get appStoreUrl => appStoreId.isEmpty
      ? playStoreUrl
      : 'https://apps.apple.com/app/id$appStoreId?utm_source=$packageSuffix';
  static String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName&utm_source=$packageSuffix';

  // Official sources surfaced inside the app.
  static const String uscisTestUpdatesUrl =
      'https://www.uscis.gov/citizenship/testupdates';
  static const String uscis2025PageUrl =
      'https://www.uscis.gov/citizenship-resource-center/naturalization-test-and-study-resources/2025-civics-test';
  static const String senateUrl =
      'https://www.senate.gov/senators/senators-contact.htm';
  static const String houseUrl =
      'https://www.house.gov/representatives/find-your-representative';
  static const String governorsUrl = 'https://www.usa.gov/state-governor';
}
