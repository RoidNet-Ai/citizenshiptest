import 'dart:math';

/// Injectable Random factory. Tests override this with a seeded factory so
/// question order is deterministic (store screenshot goldens).
Random Function() randomFactory = Random.new;

/// Injectable clock. Tests override this so date-dependent UI (streaks,
/// 7-day charts) is deterministic for store screenshot goldens.
DateTime Function() nowFactory = DateTime.now;
