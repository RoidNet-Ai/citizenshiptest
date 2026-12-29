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

  test('supplemental bank: 32 original questions, marked, no official collision', () {
    final doc = jsonDecode(File('assets/data/supplemental.json').readAsStringSync())
        as Map<String, dynamic>;
    final qs = doc['questions'] as List;
    expect(qs.length, 32);
    final officialNs =
        (load('2025')['questions'] as List).map((q) => (q as Map)['n']).toSet();
    for (final raw in qs) {
      final q = raw as Map<String, dynamic>;
      final n = q['n'] as int;
      expect(n, greaterThanOrEqualTo(1000), reason: 'supplemental n=$n must not collide with official numbering');
      expect(officialNs.contains(n), isFalse);
      expect(q['section'] as String, contains('Supplemental'));
      expect(q['star'], isFalse, reason: 'supplemental must stay out of the 65/20 bank');
      expect(q['variable'], isFalse);
      expect((q['answers'] as List), isNotEmpty, reason: 'question $n has no answers');
      expect((q['explanation'] as String).length, greaterThan(20), reason: 'question $n needs a real explanation');
    }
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
  test('every question has original English and Arabic explanations', () {
    final banks = <String, List<dynamic>>{
      '2025': load('2025')['questions'] as List,
      '2008': load('2008')['questions'] as List,
      'supplemental': (jsonDecode(
        File('assets/data/supplemental.json').readAsStringSync(),
      ) as Map<String, dynamic>)['questions'] as List,
    };
    var total = 0;
    for (final entry in banks.entries) {
      for (final raw in entry.value) {
        final q = raw as Map<String, dynamic>;
        total++;
        expect(
          (q['explanation'] as String).length,
          greaterThan(20),
          reason: '${entry.key} #${q['n']} needs an English explanation',
        );
        final ar = q['explanationAr'] as String;
        expect(
          ar.length,
          greaterThan(20),
          reason: '${entry.key} #${q['n']} needs an Arabic explanation',
        );
        // Latin digits only, even inside Arabic text.
        for (final rune in ar.runes) {
          final eastern =
              (rune >= 0x0660 && rune <= 0x0669) ||
              (rune >= 0x06F0 && rune <= 0x06F9);
          expect(eastern, isFalse, reason: '${entry.key} #${q['n']} digits');
        }
      }
    }
    expect(total, 260);
  });
}
