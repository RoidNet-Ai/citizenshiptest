import 'dart:math';

import 'package:citizenship_test/core/engine/srs.dart';
import 'package:citizenship_test/core/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

Question _q(int n) => Question(
      n: n,
      text: 'Q$n',
      answers: ['a$n'],
      explanation: 'e',
      section: 's',
      subsection: 'sub',
      star: false,
      variable: false,
    );

void main() {
  final now = DateTime(2026, 11, 28, 12);
  const dayMs = 24 * 3600 * 1000;
  final nowMs = now.millisecondsSinceEpoch;

  test('missed questions come first, newest mistake earliest', () {
    final pool = [_q(1), _q(2), _q(3)];
    final ordered = orderForPractice(
      pool,
      statsOf: (q) => switch (q.n) {
        1 => SrsStats(correct: 5, wrong: 0, lastSeenMs: nowMs - 40 * dayMs),
        2 => SrsStats(correct: 0, wrong: 2, lastSeenMs: nowMs - dayMs),
        3 => SrsStats(correct: 1, wrong: 3, lastSeenMs: nowMs - 2 * dayMs),
        _ => const SrsStats(),
      },
      now: now,
      random: Random(1),
    );
    expect(ordered.first.n, 2); // newest mistake
    expect(ordered[1].n, 3); // older mistake
    expect(ordered.last.n, 1); // not-due review last
  });

  test('unseen ranks after mistakes but before reviews', () {
    final pool = [_q(1), _q(2), _q(3)];
    final ordered = orderForPractice(
      pool,
      statsOf: (q) => switch (q.n) {
        1 => SrsStats(correct: 3, lastSeenMs: nowMs - 10 * dayMs), // due (level 3, 4d)
        2 => const SrsStats(), // unseen
        3 => SrsStats(wrong: 1, lastSeenMs: nowMs - dayMs), // mistake
        _ => const SrsStats(),
      },
      now: now,
      random: Random(2),
    );
    expect(ordered.first.n, 3);
    expect(ordered[1].n, 2);
    expect(ordered.last.n, 1);
  });

  test('review becomes due exactly at its interval; most overdue first', () {
    // level 1 -> 1 day; level 2 -> 2 days; level 6 -> 30 days.
    final pool = [_q(1), _q(2), _q(3)];
    final ordered = orderForPractice(
      pool,
      statsOf: (q) => switch (q.n) {
        1 => SrsStats(correct: 1, lastSeenMs: nowMs - dayMs), // due now (1d)
        2 => SrsStats(correct: 2, lastSeenMs: nowMs - 3 * dayMs), // due, more overdue
        3 => SrsStats(correct: 6, lastSeenMs: nowMs - 20 * dayMs), // not due (30d)
        _ => const SrsStats(),
      },
      now: now,
      random: Random(3),
    );
    expect(ordered[0].n, 2);
    expect(ordered[1].n, 1);
    expect(ordered[2].n, 3);
  });

  test('not-yet-due review waits: yesterday-correct does not lead', () {
    final pool = List.generate(6, _q);
    final ordered = orderForPractice(
      pool,
      statsOf: (q) => q.n == 1
          ? SrsStats(correct: 4, lastSeenMs: nowMs - 3600 * 1000) // 1h ago, level 4, 7d
          : const SrsStats(),
      now: now,
      random: Random(4),
    );
    expect(ordered.first.n, isNot(1));
    expect(ordered.last.n, 1);
  });
}
