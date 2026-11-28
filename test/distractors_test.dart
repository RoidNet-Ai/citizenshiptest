import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:citizenship_test/core/engine/distractors.dart';
import 'package:citizenship_test/core/models/models.dart';

QuestionBank _load(String path) {
  final raw = jsonDecode(File(path).readAsStringSync());
  final qs = (raw['questions'] as List)
      .map((e) => Question.fromJson(e as Map<String, dynamic>))
      .toList();
  return QuestionBank(
    version: raw['version'] as String,
    label: raw['label'] as String,
    source: raw['source'] as String,
    sourceUrl: raw['sourceUrl'] as String,
    updatesUrl: raw['updatesUrl'] as String,
    questions: qs,
  );
}

void main() {
  lengthBalanceTests();
  final bank2025 = _load('assets/data/civics_2025.json');
  final rnd = Random(42);

  Question byText(String fragment) => bank2025.questions.firstWhere(
    (q) => q.text.toLowerCase().contains(fragment),
  );

  test('numeric questions get numeric distractors', () {
    final q = byText('how many u.s. senators');
    final options = buildOptions(q, bank2025, random: rnd);
    expect(options.length, 4);
    expect(options, contains('One hundred (100)'));
    final distractors = options.where((o) => o != 'One hundred (100)');
    for (final d in distractors) {
      expect(
        RegExp(r'\d').hasMatch(d),
        isTrue,
        reason: 'distractor "$d" should be numeric',
      );
      expect(d, isNot('One hundred (100)'));
    }
  });

  test('no distractor overlaps the official answer', () {
    for (final q in bank2025.questions.take(40)) {
      final options = buildOptions(q, bank2025, random: Random(q.n));
      expect(
        options.toSet().length,
        options.length,
        reason: 'duplicate options for ${q.n}',
      );
      expect(options, contains(q.answers.first));
    }
  });

  test('no distractor is another accepted answer of the same question', () {
    // Madison/Hamilton both accept "One of the writers of the Federalist
    // Papers"; a shared accepted answer must never appear as a distractor.
    String norm(String a) =>
        a.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), '').trim();
    for (final path in ['assets/data/civics_2008.json', 'assets/data/civics_2025.json']) {
      final bank = _load(path);
      for (final q in bank.questions) {
        if (q.variable) continue;
        final accepted = q.answers.map(norm).toSet();
        final firstNorm = norm(q.answers.first);
        for (var seed = 0; seed < 10; seed++) {
          final options = buildOptions(q, bank, random: Random(seed));
          // Options are shuffled, so exclude the correct answer by value.
          for (final o in options.where((o) => norm(o) != firstNorm)) {
            expect(accepted.contains(norm(o)), isFalse,
                reason: '${bank.version} #${q.n}: distractor "$o" is accepted');
          }
        }
      }
    }
  });

  test('every question still produces 4 options', () {
    for (final q in bank2025.questions) {
      final options = buildOptions(q, bank2025, random: Random(q.n * 7));
      expect(options.length, 4, reason: 'question ${q.n}: ${q.text}');
    }
  });

  test('date answers get date-shaped distractors', () {
    final q = byText('when was the declaration');
    final options = buildOptions(q, bank2025, random: rnd);
    final correct = q.answers.first;
    final distractors = options.where((o) => o != correct);
    for (final d in distractors) {
      expect(
        RegExp(r'\d').hasMatch(d),
        isTrue,
        reason: 'date distractor "$d" should contain a number',
      );
    }
  });
}

void lengthBalanceTests() {
  group('length balance', () {
    final bank = _load('assets/data/civics_2025.json');
    test('correct answer is not a conspicuous length outlier', () {
      for (final q in bank.questions) {
        if (q.variable) continue;
        final len = q.answers.first.length;
        if (len < 30) continue; // short answers can't tower over distractors
        for (var seed = 0; seed < 8; seed++) {
          final options = buildOptions(q, bank, random: Random(seed));
          final distractors =
              options.where((o) => o != q.answers.first).toList();
          final avg = distractors.fold<int>(0, (s, d) => s + d.length) /
              distractors.length;
          expect(avg, greaterThanOrEqualTo(len * 0.4),
              reason: '#${q.n} seed $seed: distractors avg \${avg.toStringAsFixed(0)} vs correct $len');
        }
      }
    });
  });
}
