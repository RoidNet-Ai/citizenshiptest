import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

class Question {
  const Question({
    required this.n,
    required this.text,
    required this.answers,
    required this.star,
    required this.section,
    required this.subsection,
    required this.variable,
    this.explanation = '',
    this.explanationAr = '',
  });

  final int n;
  final String text;
  final List<String> answers;
  final bool star; // part of the 65/20 special bank
  final String section;
  final String subsection;
  final bool variable; // answers change with elections/appointments/state
  final String explanation; // why this is the answer, in plain English
  final String explanationAr; // original simple Arabic explanation, every question

  /// Original practice questions bundled in assets/data/supplemental.json
  /// carry n >= 1000 so they never collide with official USCIS numbering.
  /// They join practice, study, and flashcards but never the official-format
  /// mock exam, which stays faithful to the real 128-question bank.
  bool get isSupplemental => n >= 1000;

  factory Question.fromJson(Map<String, dynamic> j) => Question(
    n: j['n'] as int,
    text: j['q'] as String,
    answers: (j['answers'] as List).cast<String>(),
    star: j['star'] as bool,
    section: j['section'] as String,
    subsection: j['subsection'] as String,
    variable: j['variable'] as bool,
    explanation: (j['explanation'] as String?) ?? '',
    explanationAr: (j['explanationAr'] as String?) ?? '',
  );
}

class QuestionBank {
  const QuestionBank({
    required this.version,
    required this.label,
    required this.source,
    required this.sourceUrl,
    required this.updatesUrl,
    required this.questions,
    this.i18n = const {},
  });

  final String version; // '2025' or '2008'
  final String label;
  final String source;
  final String sourceUrl;
  final String updatesUrl;
  final List<Question> questions;

  /// Official USCIS translations keyed by language code, then question number.
  /// Study aid only: the test itself is in English. 2008 bank only.
  final Map<String, Map<int, TranslatedQA>> i18n;

  List<Question> get starred => questions.where((q) => q.star).toList();

  List<String> get sections {
    final seen = <String>{};
    final out = <String>[];
    for (final q in questions) {
      if (seen.add(q.section)) out.add(q.section);
    }
    return out;
  }

  List<Question> bySection(String section) =>
      questions.where((q) => q.section == section).toList();

  static Future<QuestionBank> load(String version) async {
    final raw = await rootBundle.loadString('assets/data/civics_$version.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    var i18n = const <String, Map<int, TranslatedQA>>{};
    if (version == '2008') {
      final tRaw =
          await rootBundle.loadString('assets/data/civics_2008_i18n.json');
      final tj = jsonDecode(tRaw) as Map<String, dynamic>;
      i18n = {
        for (final lang
            in (tj['languages'] as Map<String, dynamic>).keys)
          lang: {
            for (final e
                in ((tj['languages'] as Map<String, dynamic>)[lang]
                        as Map<String, dynamic>)
                    .entries)
              int.parse(e.key): TranslatedQA.fromJson(
                  e.value as Map<String, dynamic>),
          },
      };
    }
    return QuestionBank(
      version: j['version'] as String,
      label: j['label'] as String,
      source: j['source'] as String,
      sourceUrl: j['sourceUrl'] as String,
      updatesUrl: j['updatesUrl'] as String,
      questions: (j['questions'] as List)
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList(),
      i18n: i18n,
    );
  }

  /// Loads the app's own supplemental practice questions (clearly marked as
  /// original, non-official content). Returns an empty list if the asset is
  /// absent, so older builds keep working.
  static Future<List<Question>> loadSupplemental() async {
    try {
      final raw =
          await rootBundle.loadString('assets/data/supplemental.json');
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return (j['questions'] as List)
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const <Question>[];
    }
  }
}

/// One question's official USCIS translation (question text + answers).
class TranslatedQA {
  const TranslatedQA({required this.q, required this.answers});

  final String q;
  final List<String> answers;

  factory TranslatedQA.fromJson(Map<String, dynamic> j) => TranslatedQA(
        q: j['q'] as String,
        answers:
            (j['a'] as List).map((e) => e as String).toList(),
      );
}

class UsState {
  const UsState({
    required this.code,
    required this.name,
    required this.capital,
    required this.territory,
  });

  final String code;
  final String name;
  final String capital;
  final bool territory;

  factory UsState.fromJson(Map<String, dynamic> j) => UsState(
    code: j['code'] as String,
    name: j['name'] as String,
    capital: j['capital'] as String,
    territory: j['territory'] as bool,
  );

  static Future<List<UsState>> load() async {
    final raw = await rootBundle.loadString('assets/data/states.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return (j['states'] as List)
        .map((e) => UsState.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

class VocabData {
  const VocabData({required this.sentences, required this.categories});

  final List<String> sentences;
  final Map<String, List<String>> categories;

  static Future<VocabData> load(String kind) async {
    final raw = await rootBundle.loadString('assets/data/${kind}_vocab.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final cats = (j['categories'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, (v as List).map((e) => e as String).toList()),
    );
    return VocabData(
      sentences: (j['sentences'] as List).map((e) => e as String).toList(),
      categories: cats,
    );
  }

  /// Officially interchangeable forms: the USCIS lists pair number words
  /// with digits ('fifty/50', 'one hundred/100'), so the writing test must
  /// accept either. Returns word form (lowercase) -> digit form.
  Map<String, String> digitAlternates() {
    final alt = <String, String>{};
    for (final entries in categories.values) {
      for (final w in entries) {
        final parts = w.split('/');
        if (parts.length == 2 && RegExp(r'^\d+$').hasMatch(parts[1].trim())) {
          alt[parts[0].trim().toLowerCase()] = parts[1].trim();
        }
      }
    }
    return alt;
  }

  /// Normalize writing-test input: case/punctuation-insensitive, and the
  /// official digit alternates are unified so '50' and 'fifty' compare equal.
  static String normalizeWriting(String s, Map<String, String> alternates) {
    var t = s
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    t = ' $t ';
    // Longest first so 'one hundred' wins over any single-word overlap.
    final keys = alternates.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final word in keys) {
      t = t.replaceAll(' $word ', ' ${alternates[word]} ');
    }
    return t.trim();
  }
}

class N400Question {
  const N400Question({
    required this.n,
    required this.part,
    required this.q,
    required this.note,
  });

  final int n;
  final String part;
  final String q;
  final String note;
}

class N400Data {
  const N400Data({
    required this.parts,
    required this.questions,
    required this.note,
    required this.source,
  });

  final List<String> parts;
  final List<N400Question> questions;
  final String note;
  final String source;

  static Future<N400Data> load() async {
    final raw = await rootBundle.loadString('assets/data/n400.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return N400Data(
      parts: (j['parts'] as List).map((e) => e as String).toList(),
      questions: [
        for (final e in j['questions'] as List)
          N400Question(
            n: e['n'] as int,
            part: e['part'] as String,
            q: e['q'] as String,
            note: e['note'] as String,
          ),
      ],
      note: j['note'] as String,
      source: j['source'] as String,
    );
  }
}
