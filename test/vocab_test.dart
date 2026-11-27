import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:citizenship_test/core/models/models.dart';

/// Vocabulary integrity: the reading/writing word lists mirror the official
/// USCIS lists (M-1122 rev. 07/2024) and every practice sentence is built
/// only from words and forms on its own list. Slash entries (state/states,
/// is/are/was/be) enumerate the allowed forms; multi-word entries
/// (White House, United States) match as phrases.
void main() {
  Map<String, dynamic> load(String name) =>
      jsonDecode(File('assets/data/$name.json').readAsStringSync())
          as Map<String, dynamic>;

  ({List<String> phrases, Set<String> words}) vocab(Map<String, dynamic> d) {
    final phrases = <String>[];
    final words = <String>{};
    for (final entries in (d['categories'] as Map<String, dynamic>).values) {
      for (final w in (entries as List).cast<String>()) {
        final norm = w.toLowerCase().replaceAll('d.c.', 'dc').replaceAll(',', '');
        for (final part in norm.split('/')) {
          final p = part.trim();
          if (p.endsWith('.')) p.substring(0, p.length - 1);
          final clean = p.endsWith('.') ? p.substring(0, p.length - 1) : p;
          if (clean.contains(' ')) {
            phrases.add(clean);
          } else {
            words.add(clean);
          }
        }
      }
    }
    return (phrases: phrases, words: words);
  }

  List<String> violations(Map<String, dynamic> d) {
    final v = vocab(d);
    final bad = <String>[];
    for (final s in (d['sentences'] as List).cast<String>()) {
      var t = s.toLowerCase().replaceAll('d.c.', 'dc');
      t = t.replaceAll(RegExp(r'[.,?!]'), ' ');
      t = ' ${t.replaceAll(RegExp(r'\s+'), ' ').trim()} ';
      for (final p in v.phrases) {
        t = t.replaceAll(' $p ', ' ');
      }
      final out = t
          .split(' ')
          .where((x) => x.isNotEmpty && !v.words.contains(x))
          .toList();
      if (out.isNotEmpty) bad.add('$s -> $out');
    }
    return bad;
  }

  for (final file in ['reading_vocab', 'writing_vocab']) {
    test('$file: every sentence uses only official vocabulary', () {
      expect(violations(load(file)), isEmpty);
    });

    test('$file: sentences are unique and non-trivial', () {
      final d = load(file);
      final sentences = (d['sentences'] as List).cast<String>();
      expect(sentences.length, greaterThanOrEqualTo(30));
      expect(sentences.toSet().length, sentences.length,
          reason: 'duplicate sentence');
      for (final s in sentences) {
        expect(s.split(' ').length, greaterThan(2), reason: s);
        expect(s.endsWith('.') || s.endsWith('?'), isTrue, reason: s);
      }
    });
  }

  test('writing: official digit alternates accepted (fifty/50)', () {
    final d = load('writing_vocab');
    final cats = (d['categories'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, (v as List).map((e) => e as String).toList()),
    );
    final data = VocabData(sentences: const [], categories: cats);
    final alt = data.digitAlternates();
    expect(alt['fifty'], '50');
    expect(alt['one hundred'], '100');
    final target = VocabData.normalizeWriting(
      'The United States has fifty states.',
      alt,
    );
    expect(
      VocabData.normalizeWriting('the united states has 50 states', alt),
      target,
    );
    expect(VocabData.normalizeWriting('Washington, D.C.', alt), 'washington dc');
  });

  test('2008 translations: answer counts match the English bank', () {
    final bank = load('civics_2008');
    final english = {
      for (final q in (bank['questions'] as List).cast<Map<String, dynamic>>())
        q['n'] as int: (q['answers'] as List).length,
    };
    final i18n = load('civics_2008_i18n');
    final langs = i18n['languages'] as Map<String, dynamic>;
    for (final lang in langs.keys) {
      final qs = langs[lang] as Map<String, dynamic>;
      for (var n = 1; n <= 100; n++) {
        // The official Spanish translation is rev. 01/19 (the newest USCIS
        // publishes) and predates the Juneteenth addition to answer 100;
        // the 08/21 translations (tl/vi/zh/ar) include it.
        if (lang == 'es' && n == 100) continue;
        final e = qs['$n'] as Map<String, dynamic>;
        expect(
          (e['a'] as List).length,
          english[n],
          reason: '$lang #$n answer count differs from English',
        );
      }
    }
  });
}
