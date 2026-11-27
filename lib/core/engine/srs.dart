import 'dart:math';

import '../models/models.dart';

/// Per-question study stats used for spaced-repetition ordering.
class SrsStats {
  const SrsStats({this.correct = 0, this.wrong = 0, this.lastSeenMs = 0});

  final int correct;
  final int wrong;

  /// Epoch milliseconds of the last answer, 0 = never seen.
  final int lastSeenMs;

  bool get unseen => correct == 0 && wrong == 0;
}

/// Review interval in days for a question answered mostly correctly.
/// Level = correct - wrong, clamped to 1..6 (SM-2-flavored, lite).
const srsIntervalDays = [1, 2, 4, 7, 15, 30];

/// Spaced-repetition ordering for a practice session (SRS-lite).
///
/// Order (lowest rank first, shuffled inside a rank):
///   0. mistakes (wrong answers outnumber correct), most recently missed
///      first - missed questions come back soonest;
///   1. unseen questions;
///   2. due reviews: correct-dominant questions whose interval elapsed,
///      most overdue first;
///   3. not yet due, soonest due first (only reached for big pools).
List<Question> orderForPractice(
  List<Question> pool, {
  required SrsStats Function(Question q) statsOf,
  required DateTime now,
  Random? random,
}) {
  final rnd = random ?? Random();
  final nowMs = now.millisecondsSinceEpoch;

  ({int rank, double tie}) score(Question q) {
    final s = statsOf(q);
    final jitter = rnd.nextDouble();
    if (!s.unseen && s.wrong > s.correct) {
      // Newest mistake first: larger lastSeenMs sorts earlier.
      return (rank: 0, tie: -s.lastSeenMs + jitter);
    }
    if (s.unseen) return (rank: 1, tie: jitter);
    final level = (s.correct - s.wrong).clamp(1, srsIntervalDays.length);
    final intervalMs = srsIntervalDays[level - 1] * 24 * 3600 * 1000;
    final dueAt = s.lastSeenMs + intervalMs;
    if (dueAt <= nowMs) {
      // Most overdue first: smaller dueAt sorts earlier.
      return (rank: 2, tie: dueAt.toDouble() + jitter);
    }
    return (rank: 3, tie: dueAt.toDouble() + jitter);
  }

  final scored = pool.map((q) => (q, score(q))).toList()
    ..sort((a, b) {
      if (a.$2.rank != b.$2.rank) return a.$2.rank.compareTo(b.$2.rank);
      return a.$2.tie.compareTo(b.$2.tie);
    });
  return scored.map((e) => e.$1).toList();
}
