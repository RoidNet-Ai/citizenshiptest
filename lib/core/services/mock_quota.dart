import 'package:shared_preferences/shared_preferences.dart';

/// Free tier includes ONE full mock exam in total; Pro is unlimited.
/// Local SharedPreferences counter of mock starts.
class MockQuota {
  MockQuota._();

  static const _kTotalKey = 'mockQuotaTotal';
  static const _kBonusKey = 'mockQuotaBonus';

  /// Free mock starts allowed in total.
  static const int freeStarts = 1;

  /// True when the free mock has not been used yet.
  static Future<bool> canStartFree() async {
    final prefs = await SharedPreferences.getInstance();
    final bonus = prefs.getInt(_kBonusKey) ?? 0;
    return (prefs.getInt(_kTotalKey) ?? 0) < freeStarts + bonus;
  }

  /// Records a mock exam start (call only when the exam actually starts).
  static Future<void> recordStart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTotalKey, (prefs.getInt(_kTotalKey) ?? 0) + 1);
  }
}

class MockQuotaReward {
  /// One extra mock start, earned by watching a rewarded ad.
  static Future<void> grantBonus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      MockQuota._kBonusKey,
      (prefs.getInt(MockQuota._kBonusKey) ?? 0) + 1,
    );
  }
}
