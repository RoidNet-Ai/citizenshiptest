/// Subscription hook points. IAP is disabled in this build
/// (AppConfig.iapEnabled = false); wire RevenueCat / billing product IDs here.
class IAPConfig {
  static const String monthlyId = 'citizenshiptest.monthly';
  static const String yearlyId = 'citizenshiptest.yearly';

  static const Set<String> allProductIds = {monthlyId, yearlyId};

  static const String premiumStatusKey = 'is_premium';
}
