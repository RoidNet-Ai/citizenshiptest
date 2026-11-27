import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Content integrity tests: the bundled USCIS banks must stay complete and
/// exactly numbered. These run against the JSON assets directly, so they
/// catch any accidental edit of the official material.
void main() {
  Map<String, dynamic> load(String version) =>
      jsonDecode(File('assets/data/civics_$version.json').readAsStringSync())
          as Map<String, dynamic>;

  test('2025 bank: 128 sequential questions, 20 starred (65/20)', () {
    final bank = load('2025');
    final qs = bank['questions'] as List;
    expect(qs.length, 128);
    for (var i = 0; i < qs.length; i++) {
      final q = qs[i] as Map<String, dynamic>;
      expect(q['n'], i + 1, reason: 'question ${i + 1} out of sequence');
      expect((q['q'] as String).length, greaterThan(10));
      expect(
        (q['answers'] as List),
        isNotEmpty,
        reason: 'question ${q['n']} has no answers',
      );
    }
    expect(
      qs.where((q) => (q as Map)['star'] == true).length,
      20,
      reason: '65/20 special bank must have exactly 20 starred questions',
    );
  });

  test('2008 bank: 100 sequential questions, 20 starred (65/20)', () {
    final bank = load('2008');
    final qs = bank['questions'] as List;
    expect(qs.length, 100);
    for (var i = 0; i < qs.length; i++) {
      final q = qs[i] as Map<String, dynamic>;
      expect(q['n'], i + 1);
      expect((q['answers'] as List), isNotEmpty);
    }
    expect(qs.where((q) => (q as Map)['star'] == true).length, 20);
  });

  test('2008 official translations: 6 languages, all 100 questions', () {
    final j = jsonDecode(
      File('assets/data/civics_2008_i18n.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final langs = j['languages'] as Map<String, dynamic>;
    expect(langs.keys, containsAll(['es', 'tl', 'vi', 'zh', 'ar', 'ko']));
    for (final lang in langs.keys) {
      final qs = langs[lang] as Map<String, dynamic>;
      expect(qs.length, 100, reason: '$lang incomplete');
      for (var n = 1; n <= 100; n++) {
        final e = qs['$n'] as Map<String, dynamic>?;
        expect(e, isNotNull, reason: '$lang #$n missing');
        expect((e!['q'] as String).length, greaterThan(3));
        expect((e['a'] as List), isNotEmpty, reason: '$lang #$n no answers');
      }
    }
  });

  test('states: 50 states + DC + territories with capitals', () {
    final j = jsonDecode(
      File('assets/data/states.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final states = j['states'] as List;
    expect(states.length, 56);
    for (final s in states) {
      expect((s as Map)['capital'], isNotEmpty);
    }
  });

  test('variable-answer questions are flagged', () {
    final b2025 = load('2025')['questions'] as List;
    final b2008 = load('2008')['questions'] as List;
    expect(b2025.where((q) => (q as Map)['variable'] == true), isNotEmpty);
    expect(b2008.where((q) => (q as Map)['variable'] == true), isNotEmpty);
  });
}
