import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/iap_config.dart';
import 'ad_service.dart';

/// Pro access (RevenueCat entitlement "pro") plus LOCAL expiry handling for
/// the non-renewing passes.
///
/// Why local expiry: on iOS the 1-week / 1-month passes are NON_RENEWING
/// App Store products. RevenueCat cannot know their duration, so the "pro"
/// entitlement never expires there. The app therefore records the purchase
/// date of each pass transaction and grants Pro until
/// purchaseDate + passDurationDays. On Android (Play one-time products)
/// RevenueCat has no auto-expiry either, so the same local rule applies.
/// Lifetime / yearly products rely on the entitlement alone.
class ProService {
  ProService._();

  static const String _kPassPurchasePrefix = 'passPurchaseMs:';
  static bool _initialized = false;

  static final ValueNotifier<bool> proNotifier = ValueNotifier(false);

  /// Questions a free user can practise and study.
  static const int freeQuestionLimit = 20;

  /// Free users see the first [freeQuestionLimit] questions of a list.
  static List<T> limitFree<T>(List<T> items) =>
      isPro || items.length <= freeQuestionLimit
      ? items
      : items.take(freeQuestionLimit).toList();

  /// Configure RevenueCat. Safe to call with empty keys (purchases
  /// disabled): everything just reports "not pro".
  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await _refreshLocalPassFlag();
    final key = defaultTargetPlatform == TargetPlatform.iOS
        ? IAPConfig.rcIosKey
        : IAPConfig.rcAndroidKey;
    if (key.isEmpty) return;
    try {
      await Purchases.configure(PurchasesConfiguration(key));
      Purchases.addCustomerInfoUpdateListener((info) {
        unawaited(_updatePro(info));
      });
      final info = await Purchases.getCustomerInfo();
      await _updatePro(info);
    } catch (_) {
      // Purchases are best-effort at boot; the paywall retries on open.
    }
  }

  /// Current Pro state: entitlement "pro" OR an unexpired local pass.
  static bool get isPro => proNotifier.value;

  static Future<void> _updatePro(CustomerInfo info) async {
    // Record any new pass purchases for local expiry.
    final prefs = await SharedPreferences.getInstance();
    for (final entry in IAPConfig.passDurationDays.entries) {
      final tx = info.nonSubscriptionTransactions
          .where((t) => t.productIdentifier == entry.key)
          .toList();
      if (tx.isEmpty) continue;
      final latest = tx
          .map((t) => DateTime.tryParse(t.purchaseDate)?.millisecondsSinceEpoch)
          .whereType<int>()
          .fold<int>(0, (a, b) => b > a ? b : a);
      if (latest > 0) {
        final stored = prefs.getInt('$_kPassPurchasePrefix${entry.key}') ?? 0;
        if (latest > stored) {
          await prefs.setInt('$_kPassPurchasePrefix${entry.key}', latest);
        }
      }
    }
    final entitled =
        info.entitlements.all[IAPConfig.entitlement]?.isActive ?? false;
    proNotifier.value = entitled || _localPassActive(prefs);
    await prefs.setBool(IAPConfig.premiumStatusKey, proNotifier.value);
    // Keep the ad cache in sync so a fresh purchase hides ads at once.
    AdService.setPremiumCached(proNotifier.value);
  }

  static bool _localPassActive(SharedPreferences prefs) {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    for (final entry in IAPConfig.passDurationDays.entries) {
      final startMs = prefs.getInt('$_kPassPurchasePrefix${entry.key}');
      if (startMs == null) continue;
      final endMs = startMs + Duration(days: entry.value).inMilliseconds;
      if (nowMs < endMs) return true;
    }
    return false;
  }

  static Future<void> _refreshLocalPassFlag() async {
    final prefs = await SharedPreferences.getInstance();
    proNotifier.value =
        _localPassActive(prefs) ||
        (prefs.getBool(IAPConfig.premiumStatusKey) ?? false);
    AdService.setPremiumCached(proNotifier.value);
  }

  /// Expiry instant of the currently active pass (for the 'Pro until DATE' line).
  static Future<DateTime?> activePassExpiry() async {
    final prefs = await SharedPreferences.getInstance();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    DateTime? best;
    for (final entry in IAPConfig.passDurationDays.entries) {
      final startMs = prefs.getInt('$_kPassPurchasePrefix${entry.key}');
      if (startMs == null) continue;
      final end = DateTime.fromMillisecondsSinceEpoch(startMs)
          .add(Duration(days: entry.value));
      if (end.millisecondsSinceEpoch > nowMs &&
          (best == null || end.isAfter(best))) {
        best = end;
      }
    }
    return best;
  }

  /// Fetch an offering by id; null when purchases are disabled or the
  /// store is unreachable.
  static Future<Offering?> offering(String id) async {
    if (!IAPConfig.isConfigured) return null;
    try {
      final offerings = await Purchases.getOfferings();
      if (id == IAPConfig.offeringDefault) return offerings.current;
      return offerings.all[id];
    } catch (_) {
      return null;
    }
  }

  /// Purchase a package. Returns true when Pro is active afterwards.
  static Future<bool> purchase(Package package) async {
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      await _updatePro(result.customerInfo);
      return proNotifier.value;
    } on PurchasesErrorCode {
      return proNotifier.value;
    } catch (_) {
      return proNotifier.value;
    }
  }

  /// Restore purchases (required on both stores). Returns Pro state.
  static Future<bool> restore() async {
    if (!IAPConfig.isConfigured) return proNotifier.value;
    try {
      final info = await Purchases.restorePurchases();
      await _updatePro(info);
    } catch (_) {
      // Keep current state on restore failure.
    }
    return proNotifier.value;
  }
}
