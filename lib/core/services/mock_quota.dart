import 'package:shared_preferences/shared_preferences.dart';

/// Free tier includes ONE full mock exam in total; Pro is unlimited.
/// Local SharedPreferences counter of mock starts.
class MockQuota {
  MockQuota._();

  static const _kTotalKey = 'mockQuotaTotal';

  /// Free mock starts allowed in total.
  static const int freeStarts = 1;

  /// True when the free mock has not been used yet.
  static Future<bool> canStartFree() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getInt(_kTotalKey) ?? 0) < freeStarts;
  }

  /// Records a mock exam start (call only when the exam actually starts).
  static Future<void> recordStart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTotalKey, (prefs.getInt(_kTotalKey) ?? 0) + 1);
  }
}
