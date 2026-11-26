import 'dart:math';

import '../models/models.dart';

/// Builds multiple-choice options for a question: the first official answer
/// plus distractors sampled from other questions' answers in the same
/// section, falling back to the whole bank. Deduplicated and length-filtered
/// so options stay plausible.
List<String> buildOptions(Question q, QuestionBank bank, {int count = 4, Random? random}) {
  final rnd = random ?? Random();
  final correct = q.answers.first;
  final norm = correct.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), '').trim();

  bool clashes(String a) {
    final na = a.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), '').trim();
    if (na == norm) return true;
    if (na.length > 3 && norm.contains(na)) return true;
    if (norm.length > 3 && na.contains(norm)) return true;
    return false;
  }

  final pool = <String>[];
  for (final other in bank.bySection(q.section)) {
    if (other.n == q.n || other.variable) continue;
    for (final a in other.answers) {
      if (a.length <= 60 && !clashes(a) && !pool.contains(a)) pool.add(a);
    }
  }
  if (pool.length < count - 1) {
    for (final other in bank.questions) {
      if (other.n == q.n || other.variable) continue;
      for (final a in other.answers) {
        if (a.length <= 60 && !clashes(a) && !pool.contains(a)) pool.add(a);
      }
    }
  }
  pool.shuffle(rnd);
  final options = <String>[correct, ...pool.take(count - 1)]..shuffle(rnd);
  return options;
}
