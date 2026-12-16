import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/iap_config.dart';
import '../models/models.dart';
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

  /// Owner monetization rule: free tier is 35% of the questions in EACH
  /// section, capped at 100 open questions per section. A rewarded ad
  /// unlocks 10 more questions (persisted in [bonusUnlocked]).
  static const double freeFraction = 0.35;
  static const int freeCapPerSection = 100;
  static const int rewardedUnlockCount = 10;
  static const String _kBonusKey = 'rewardedBonusQuestions';

  /// Extra questions opened by rewarded ads (loaded in [init]).
  static final ValueNotifier<int> bonusNotifier = ValueNotifier(0);
  static int get bonusUnlocked => bonusNotifier.value;

  /// Free count for one section of [total] questions.
  static int freeCountFor(int total) {
    if (total <= 0) return 0;
    final byFraction = (total * freeFraction).floor();
    final capped =
        byFraction > freeCapPerSection ? freeCapPerSection : byFraction;
    // A tiny section still opens at least 1 question.
    return capped < 1 ? 1 : capped;
  }

  /// Free questions from [items]: first 35% (cap 100) of every section,
  /// plus the next [bonusUnlocked] locked questions in list order.
  /// Pro sees everything. Fail-closed: no entitlement, no extra access.
  static List<Question> limitFree(List<Question> items) {
    if (isPro) return items;
    final totals = <String, int>{};
    for (final q in items) {
      totals[q.section] = (totals[q.section] ?? 0) + 1;
    }
    final seen = <String, int>{};
    final open = <Question>[];
    final locked = <Question>[];
    for (final q in items) {
      final index = seen[q.section] ?? 0;
      seen[q.section] = index + 1;
      if (index < freeCountFor(totals[q.section]!)) {
        open.add(q);
      } else {
        locked.add(q);
      }
    }
    if (bonusUnlocked > 0 && locked.isNotEmpty) {
      open.addAll(locked.take(bonusUnlocked));
    }
    return open;
  }

  /// How many questions stay locked for a free user in [items].
  static int lockedCount(List<Question> items) =>
      isPro ? 0 : items.length - limitFree(items).length;

  /// Grant the rewarded-ad unlock: +10 questions, persisted.
  static Future<void> grantRewardedUnlock() async {
    bonusNotifier.value += rewardedUnlockCount;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kBonusKey, bonusNotifier.value);
  }

  /// Configure RevenueCat. Safe to call with empty keys (purchases
  /// disabled): everything just reports "not pro".
  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await _refreshLocalPassFlag();
    final prefs = await SharedPreferences.getInstance();
    bonusNotifier.value = prefs.getInt(_kBonusKey) ?? 0;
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
