import 'package:flutter_test/flutter_test.dart';
import 'package:citizenship_test/core/utils/dates.dart';

void main() {
  final now = DateTime(2026, 11, 28, 15, 30);
  test('daysUntil counts calendar days', () {
    expect(daysUntil('2026-11-28', now), 0);
    expect(daysUntil('2026-11-29', now), 1);
    expect(daysUntil('2026-12-25', now), 27);
    expect(daysUntil('2026-11-01', now), -27);
  });
  test('daysUntil ignores time of day', () {
    expect(daysUntil('2026-11-29', DateTime(2026, 11, 28, 23, 59)), 1);
  });
  test('daysUntil returns null for unset or invalid', () {
    expect(daysUntil('', now), isNull);
    expect(daysUntil('not-a-date', now), isNull);
  });
}
