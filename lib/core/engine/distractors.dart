import 'dart:math';

import '../config/random_factory.dart';
import '../models/models.dart';

/// Builds multiple-choice options for a question: the first official answer
/// plus plausible distractors of the SAME TYPE as the correct answer.
/// Numeric answers get numbers ("One hundred (100)" -> "Fifty (50)"),
/// dates get dates, and text answers come from other questions in the same
/// section, falling back to the whole bank. Deduplicated and filtered so
/// options never overlap the official answer.
List<String> buildOptions(
  Question q,
  QuestionBank bank, {
  int count = 4,
  Random? random,
}) {
  final rnd = random ?? randomFactory();
  final correct = q.answers.first;
  // A distractor must never be an accepted answer for THIS question, not
  // just the first one: shared answers exist ("One of the writers of the
  // Federalist Papers" is accepted for both Madison and Hamilton), and
  // marking a USCIS-correct tap wrong fails the correctness bar.
  final acceptedNorms = q.answers.map(_norm).toSet();
  final type = _typeOf(correct);

  bool clashes(String a) {
    final na = _norm(a);
    if (acceptedNorms.contains(na)) return true;
    for (final acc in acceptedNorms) {
      if (na.length > 3 && acc.contains(na)) return true;
      if (acc.length > 3 && na.contains(acc)) return true;
    }
    return false;
  }

  // 1. Same-type answers from the same section.
  final pool = <String>[];
  void collect(Iterable<Question> source, {required bool sameTypeOnly}) {
    for (final other in source) {
      if (other.n == q.n || other.variable) continue;
      for (final a in other.answers) {
        if (a.length > 60 || clashes(a) || pool.contains(a)) continue;
        if (sameTypeOnly && _typeOf(a) != type) continue;
        pool.add(a);
      }
    }
  }

  collect(bank.bySection(q.section), sameTypeOnly: true);
  // 2. Same-type answers bank-wide.
  if (pool.length < count - 1) {
    collect(bank.questions, sameTypeOnly: true);
  }
  // 3. Synthesized near-misses for numbers and dates.
  if (pool.length < count - 1) {
    for (final s in _synthesize(correct, rnd)) {
      if (pool.length >= 8) break;
      if (!clashes(s) && !pool.contains(s)) pool.add(s);
    }
  }
  // 4. Last resort: any same-section answer (old behavior).
  if (pool.length < count - 1) {
    collect(bank.bySection(q.section), sameTypeOnly: false);
  }
  // Length balance: a correct answer that towers over its distractors is a
  // tell ("pick the longest option"), so draw from pool entries whose length
  // is comparable to the official answer's first, filling from the closest
  // lengths only when that band runs short.
  final len = correct.length;
  final inBand = pool
      .where((a) => a.length >= len * 0.5 && a.length <= len * 2.5)
      .toList()
    ..shuffle(rnd);
  final outBand = pool
      .where((a) => a.length < len * 0.5 || a.length > len * 2.5)
      .toList()
    ..sort((a, b) => (a.length - len).abs().compareTo((b.length - len).abs()));
  final draw = <String>[...inBand, ...outBand];
  final options = <String>[correct, ...draw.take(count - 1)]..shuffle(rnd);
  return options;
}

enum _AnswerType { date, number, text }

const _months = [
  'january',
  'february',
  'march',
  'april',
  'may',
  'june',
  'july',
  'august',
  'september',
  'october',
  'november',
  'december',
];

const _numberWords = {
  'zero': 0,
  'one': 1,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
  'seven': 7,
  'eight': 8,
  'nine': 9,
  'ten': 10,
  'eleven': 11,
  'twelve': 12,
  'thirteen': 13,
  'fourteen': 14,
  'fifteen': 15,
  'sixteen': 16,
  'seventeen': 17,
  'eighteen': 18,
  'nineteen': 19,
  'twenty': 20,
  'thirty': 30,
  'forty': 40,
  'fifty': 50,
  'sixty': 60,
  'seventy': 70,
  'eighty': 80,
  'ninety': 90,
};

String _norm(String a) =>
    a.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), '').trim();

_AnswerType _typeOf(String a) {
  final l = a.toLowerCase();
  if (_months.any(l.contains) && RegExp(r'\d').hasMatch(a)) {
    return _AnswerType.date;
  }
  if (RegExp(r'\d').hasMatch(a)) return _AnswerType.number;
  // Pure word-number answers ("One hundred", "Twenty-seven") are numeric;
  // phrases that merely contain a number word ("one part") are not.
  final words = l
      .replaceAll('-', ' ')
      .replaceAll(RegExp(r'[^a-z ]'), '')
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  final rest = words
      .where(
        (w) =>
            !_numberWords.containsKey(w) &&
            w != 'hundred' &&
            w != 'thousand' &&
            w != 'and',
      )
      .toList();
  if (rest.isEmpty && words.isNotEmpty) return _AnswerType.number;
  return _AnswerType.text;
}

/// Extracts the first integer expressed in the answer, as digits or words.
int? _extractNumber(String a) {
  final digit = RegExp(r'\d[\d,]*').firstMatch(a);
  if (digit != null) {
    return int.tryParse(digit.group(0)!.replaceAll(',', ''));
  }
  final tokens = a
      .toLowerCase()
      .replaceAll('-', ' ')
      .replaceAll(RegExp(r'[^a-z ]'), '')
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();
  var total = 0;
  var current = 0;
  var found = false;
  for (final t in tokens) {
    if (_numberWords.containsKey(t)) {
      current += _numberWords[t]!;
      found = true;
    } else if (t == 'hundred') {
      current = (current == 0 ? 1 : current) * 100;
      found = true;
    } else if (t == 'thousand') {
      current = (current == 0 ? 1 : current) * 1000;
      total += current;
      current = 0;
      found = true;
    } else if (found) {
      break;
    }
  }
  if (!found) return null;
  return total + current;
}

String _intToWords(int n) {
  String below100(int v) {
    if (v < 20) {
      return _numberWords.keys.firstWhere((k) => _numberWords[k] == v);
    }
    final t = _numberWords.keys.firstWhere(
      (k) => _numberWords[k] == (v ~/ 10) * 10,
    );
    final o = v % 10;
    return o == 0 ? t : '$t-${below100(o)}';
  }

  if (n < 100) return below100(n);
  if (n < 1000) {
    final h = '${below100(n ~/ 100)} hundred';
    final r = n % 100;
    return r == 0 ? h : '$h ${below100(r)}';
  }
  if (n < 10000) {
    final th = '${below100(n ~/ 1000)} thousand';
    final r = n % 1000;
    return r == 0 ? th : '$th ${_intToWords(r)}';
  }
  return n.toString();
}

String _capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Generates plausible near-misses that mirror the correct answer's format:
/// "One hundred (100)" -> "Fifty (50)"; "July 4, 1776" -> "July 4, 1787";
/// "27" -> "26".
List<String> _synthesize(String correct, Random rnd) {
  final out = <String>[];
  final n = _extractNumber(correct);
  if (n == null) return out;

  final candidates = <int>{
    n + 1,
    n - 1,
    n + 10,
    n - 10,
    n + 25,
    n - 25,
    n + 2,
    n - 2,
    n * 2,
    (n / 2).round(),
    n + 100,
    n - 100,
    13,
    27,
    50,
    100,
    200,
    435,
  }..removeWhere((c) => c <= 0 || c == n);
  final list = candidates.toList()..shuffle(rnd);

  final isDate = _typeOf(correct) == _AnswerType.date;
  final paren = RegExp(r'^(.*?)\s*\(\s*\d[\d,]*\s*\)\s*$').firstMatch(correct);

  for (final c in list) {
    if (isDate) {
      // Same month/day, different year (the last number in the string).
      final matches = RegExp(r'\d[\d,]*').allMatches(correct).toList();
      if (matches.isNotEmpty) {
        final m = matches.last;
        out.add(correct.replaceRange(m.start, m.end, '$c'));
      }
    } else if (paren != null) {
      // "One hundred (100)" style: word plus parenthesized digits.
      out.add('${_capitalize(_intToWords(c))} ($c)');
    } else if (RegExp(r'^\d[\d,]*$').hasMatch(correct.trim())) {
      out.add('$c');
    } else {
      out.add(correct.replaceFirst(RegExp(r'\d[\d,]*'), '$c'));
    }
    if (out.length >= 6) break;
  }
  return out;
}
