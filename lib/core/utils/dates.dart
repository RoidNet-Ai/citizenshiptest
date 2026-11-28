/// Days from [now]'s calendar date to an ISO `yyyy-mm-dd` date string.
/// Negative when the date is in the past; null when [iso] is unset/invalid.
int? daysUntil(String iso, DateTime now) {
  if (iso.isEmpty) return null;
  final d = DateTime.tryParse(iso);
  if (d == null) return null;
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(d.year, d.month, d.day);
  return target.difference(today).inDays;
}
