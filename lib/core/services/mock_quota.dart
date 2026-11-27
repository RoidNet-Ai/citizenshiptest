import 'package:shared_preferences/shared_preferences.dart';

/// Free tier includes ONE full mock exam start per day; Pro is unlimited.
/// The counter is a local SharedPreferences record keyed by calendar day.
/// (Exam history records only finished exams, so starts are tracked here.)
class MockQuota {
  MockQuota._();

  static const _kDayKey = 'mockQuotaDay';
  static const _kCountKey = 'mockQuotaCount';

  /// Free starts allowed per calendar day.
  static const int freeDailyStarts = 1;

  static Future<int> _startsToday(SharedPreferences prefs) async {
    final today = _dayKey(DateTime.now());
    if (prefs.getString(_kDayKey) != today) return 0;
    return prefs.getInt(_kCountKey) ?? 0;
  }

  /// True when another free mock start is available today.
  static Future<bool> canStartFree() async {
    final prefs = await SharedPreferences.getInstance();
    return await _startsToday(prefs) < freeDailyStarts;
  }

  /// Records a mock exam start (call only when the exam actually starts).
  static Future<void> recordStart() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dayKey(DateTime.now());
    final count = await _startsToday(prefs);
    await prefs.setString(_kDayKey, today);
    await prefs.setInt(_kCountKey, count + 1);
  }

  static String _dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
