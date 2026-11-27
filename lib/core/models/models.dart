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
  });

  final int n;
  final String text;
  final List<String> answers;
  final bool star; // part of the 65/20 special bank
  final String section;
  final String subsection;
  final bool variable; // answers change with elections/appointments/state
  final String explanation; // why this is the answer, in plain English

  factory Question.fromJson(Map<String, dynamic> j) => Question(
    n: j['n'] as int,
    text: j['q'] as String,
    answers: (j['answers'] as List).cast<String>(),
    star: j['star'] as bool,
    section: j['section'] as String,
    subsection: j['subsection'] as String,
    variable: j['variable'] as bool,
    explanation: (j['explanation'] as String?) ?? '',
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
  });

  final String version; // '2025' or '2008'
  final String label;
  final String source;
  final String sourceUrl;
  final String updatesUrl;
  final List<Question> questions;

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
    return QuestionBank(
      version: j['version'] as String,
      label: j['label'] as String,
      source: j['source'] as String,
      sourceUrl: j['sourceUrl'] as String,
      updatesUrl: j['updatesUrl'] as String,
      questions: (j['questions'] as List)
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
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
