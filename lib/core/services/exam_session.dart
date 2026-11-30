import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Saved state of an in-progress mock exam so it survives app restarts.
/// The exam is untimed (oral-interview simulation), so only the question
/// list and grading position are kept.
class SavedExamSession {
  const SavedExamSession({
    required this.version,
    required this.mode6520,
    required this.ns,
    required this.index,
    required this.correct,
    required this.wrong,
  });

  final String version; // '2025' or '2008'
  final bool mode6520;
  final List<int> ns; // question numbers in exam order
  final int index; // offset of the next question to ask
  final int correct;
  final int wrong;

  Map<String, dynamic> toJson() => {
        'version': version,
        'mode6520': mode6520,
        'ns': ns,
        'index': index,
        'correct': correct,
        'wrong': wrong,
      };

  factory SavedExamSession.fromJson(Map<String, dynamic> j) =>
      SavedExamSession(
        version: j['version'] as String,
        mode6520: j['mode6520'] as bool,
        ns: [for (final n in j['ns'] as List) n as int],
        index: j['index'] as int,
        correct: j['correct'] as int,
        wrong: j['wrong'] as int,
      );
}

class ExamSessionStore {
  ExamSessionStore._();

  static const _kSession = 'exam_session_v1';

  static Future<void> save(SavedExamSession s) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kSession, jsonEncode(s.toJson()));
  }

  static Future<SavedExamSession?> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_kSession);
    if (raw == null || raw.isEmpty) return null;
    try {
      final s =
          SavedExamSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (s.ns.isEmpty || s.index >= s.ns.length) {
        await clear();
        return null;
      }
      return s;
    } on FormatException {
      await clear();
      return null;
    }
  }

  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kSession);
  }
}
