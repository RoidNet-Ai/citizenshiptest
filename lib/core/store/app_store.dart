import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../config/random_factory.dart';

final prefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('override in main');
});

final banksProvider = FutureProvider<Map<String, QuestionBank>>((ref) async {
  final b2025 = await QuestionBank.load('2025');
  final b2008 = await QuestionBank.load('2008');
  final supplemental = await QuestionBank.loadSupplemental();
  final merged2025 = QuestionBank(
    version: b2025.version,
    label: b2025.label,
    source: b2025.source,
    sourceUrl: b2025.sourceUrl,
    updatesUrl: b2025.updatesUrl,
    questions: [...b2025.questions, ...supplemental],
    i18n: b2025.i18n,
  );
  return {'2025': merged2025, '2008': b2008};
});

final statesProvider = FutureProvider<List<UsState>>((ref) => UsState.load());

class ExamResult {
  const ExamResult({
    required this.date,
    required this.version,
    required this.asked,
    required this.correct,
    required this.passed,
    required this.mode6520,
  });

  final DateTime date;
  final String version;
  final int asked;
  final int correct;
  final bool passed;
  final bool mode6520;

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'version': version,
    'asked': asked,
    'correct': correct,
    'passed': passed,
    'mode6520': mode6520,
  };

  factory ExamResult.fromJson(Map<String, dynamic> j) => ExamResult(
    date: DateTime.parse(j['date'] as String),
    version: j['version'] as String,
    asked: j['asked'] as int,
    correct: j['correct'] as int,
    passed: j['passed'] as bool,
    mode6520: j['mode6520'] as bool? ?? false,
  );
}

class AppState {
  const AppState({
    required this.onboarded,
    required this.testVersion,
    required this.mode6520,
    required this.stateCode,
    required this.themeCode,
    required this.languageCode,
    required this.textScale,
    required this.ttsRate,
    required this.voiceGender,
    required this.correctCounts,
    required this.lastSeenAt,
    required this.wrongCounts,
    required this.bookmarks,
    required this.examHistory,
    required this.studyDates,
    required this.dailyGoal,
    required this.reminderEnabled,
    required this.reminderMinutes,
    required this.interviewDate,
    required this.preferredAnswers,
  });

  final bool onboarded;
  final String testVersion; // '2025' | '2008'
  final bool mode6520;
  final String stateCode; // '' = not chosen
  final String themeCode; // 'system' | 'light' | 'dark'
  final String languageCode; // 'en' | 'ar' | 'es' | 'zh' | 'zh-Hant' | 'vi' | 'tl' | 'hi' | 'ko'
  final double textScale; // 0.9 / 1.0 / 1.15 / 1.3
  final double ttsRate; // speech rate 0.3 - 0.7
  final String voiceGender; // 'female' | 'male' - read-aloud voice preference
  final Map<String, int> correctCounts; // 'version:n' -> times correct
  final Map<String, int> wrongCounts; // 'version:n' -> times wrong
  final Map<String, int> lastSeenAt; // 'version:n' -> epoch ms of last answer
  final Set<int> bookmarks; // question numbers of the ACTIVE version
  final List<ExamResult> examHistory;
  final Set<String> studyDates; // yyyy-mm-dd days with any study activity
  final int dailyGoal; // questions per day: 10, 20 or 30
  final bool reminderEnabled; // local-only daily reminder
  final int reminderMinutes; // reminder time, minutes since midnight
  final String interviewDate; // yyyy-mm-dd, '' = not set
  final Map<String, String> preferredAnswers; // 'version:n' -> the answer the user chose to memorize

  static const initial = AppState(
    onboarded: false,
    testVersion: '2025',
    mode6520: false,
    stateCode: '',
    themeCode: 'system',
    languageCode: 'en',
    textScale: 1.0,
    ttsRate: 0.45,
    voiceGender: 'female',
    correctCounts: {},
    wrongCounts: {},
    lastSeenAt: {},
    bookmarks: {},
    examHistory: [],
    studyDates: {},
    dailyGoal: 20,
    reminderEnabled: false,
    reminderMinutes: 19 * 60,
    interviewDate: '',
    preferredAnswers: {},
  );

  AppState copyWith({
    bool? onboarded,
    String? testVersion,
    bool? mode6520,
    String? stateCode,
    String? themeCode,
    String? languageCode,
    double? textScale,
    double? ttsRate,
    String? voiceGender,
    Map<String, int>? correctCounts,
    Map<String, int>? lastSeenAt,
    Map<String, int>? wrongCounts,
    Set<int>? bookmarks,
    List<ExamResult>? examHistory,
    Set<String>? studyDates,
    int? dailyGoal,
    bool? reminderEnabled,
    int? reminderMinutes,
    String? interviewDate,
    Map<String, String>? preferredAnswers,
  }) => AppState(
    onboarded: onboarded ?? this.onboarded,
    testVersion: testVersion ?? this.testVersion,
    mode6520: mode6520 ?? this.mode6520,
    stateCode: stateCode ?? this.stateCode,
    themeCode: themeCode ?? this.themeCode,
    languageCode: languageCode ?? this.languageCode,
    textScale: textScale ?? this.textScale,
    ttsRate: ttsRate ?? this.ttsRate,
    voiceGender: voiceGender ?? this.voiceGender,
    correctCounts: correctCounts ?? this.correctCounts,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    wrongCounts: wrongCounts ?? this.wrongCounts,
    bookmarks: bookmarks ?? this.bookmarks,
    examHistory: examHistory ?? this.examHistory,
    studyDates: studyDates ?? this.studyDates,
    dailyGoal: dailyGoal ?? this.dailyGoal,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    interviewDate: interviewDate ?? this.interviewDate,
    preferredAnswers: preferredAnswers ?? this.preferredAnswers,
  );

  String key(String version, int n) => '$version:$n';

  int get totalCorrect => correctCounts.values.fold(0, (a, b) => a + b);
  int get totalWrong => wrongCounts.values.fold(0, (a, b) => a + b);

  /// Questions answered correctly at least twice and never wrong since: "mastered".
  int masteredCount(String version, Iterable<Question> bank) {
    var count = 0;
    for (final q in bank) {
      final k = key(version, q.n);
      if ((correctCounts[k] ?? 0) >= 2 && (wrongCounts[k] ?? 0) == 0) count++;
    }
    return count;
  }

  int streakDays() {
    if (studyDates.isEmpty) return 0;
    var streak = 0;
    var day = nowFactory();
    final fmt = _dayKey(day);
    // Allow today not yet studied: start counting from yesterday.
    if (!studyDates.contains(fmt)) {
      day = day.subtract(const Duration(days: 1));
    }
    while (studyDates.contains(_dayKey(day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static String _dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

class AppStore extends Notifier<AppState> {
  late SharedPreferences _prefs;

  @override
  AppState build() {
    _prefs = ref.read(prefsProvider);
    return _load();
  }

  AppState _load() {
    Map<String, int> counts(String k) {
      final raw = _prefs.getString(k);
      if (raw == null) return {};
      return (jsonDecode(raw) as Map<String, dynamic>).map(
        (key, v) => MapEntry(key, (v as num).toInt()),
      );
    }

    return AppState.initial.copyWith(
      onboarded: _prefs.getBool('onboarded') ?? false,
      testVersion: _prefs.getString('testVersion') ?? '2025',
      mode6520: _prefs.getBool('mode6520') ?? false,
      stateCode: _prefs.getString('stateCode') ?? '',
      themeCode: _prefs.getString('themeCode') ?? 'system',
      languageCode: _prefs.getString('languageCode') ?? 'en',
      textScale: _prefs.getDouble('textScale') ?? 1.0,
      ttsRate: _prefs.getDouble('ttsRate') ?? 0.45,
      voiceGender: _prefs.getString('voiceGender') ?? 'female',
      correctCounts: counts('correctCounts'),
      wrongCounts: counts('wrongCounts'),
      lastSeenAt: counts('lastSeenAt'),
      bookmarks: (_prefs.getStringList('bookmarks') ?? [])
          .map(int.parse)
          .toSet(),
      examHistory: (_prefs.getStringList('examHistory') ?? [])
          .map(
            (e) => ExamResult.fromJson(jsonDecode(e) as Map<String, dynamic>),
          )
          .toList(),
      studyDates: (_prefs.getStringList('studyDates') ?? []).toSet(),
      dailyGoal: _prefs.getInt('dailyGoal') ?? 20,
      reminderEnabled: _prefs.getBool('reminderEnabled') ?? false,
      reminderMinutes: _prefs.getInt('reminderMinutes') ?? 19 * 60,
      interviewDate: _prefs.getString('interviewDate') ?? '',
      preferredAnswers: (_prefs.getString('preferredAnswers') == null)
          ? {}
          : (jsonDecode(_prefs.getString('preferredAnswers')!)
                    as Map<String, dynamic>)
                .map((k, v) => MapEntry(k, v as String)),
    );
  }

  Future<void> _save() async {
    await _prefs.setBool('onboarded', state.onboarded);
    await _prefs.setString('testVersion', state.testVersion);
    await _prefs.setBool('mode6520', state.mode6520);
    await _prefs.setString('stateCode', state.stateCode);
    await _prefs.setString('themeCode', state.themeCode);
    await _prefs.setString('languageCode', state.languageCode);
    await _prefs.setDouble('textScale', state.textScale);
    await _prefs.setDouble('ttsRate', state.ttsRate);
    await _prefs.setString('voiceGender', state.voiceGender);
    await _prefs.setString('correctCounts', jsonEncode(state.correctCounts));
    await _prefs.setString('wrongCounts', jsonEncode(state.wrongCounts));
    await _prefs.setString('lastSeenAt', jsonEncode(state.lastSeenAt));
    await _prefs.setStringList(
      'bookmarks',
      state.bookmarks.map((e) => e.toString()).toList(),
    );
    await _prefs.setStringList(
      'examHistory',
      state.examHistory.map((e) => jsonEncode(e.toJson())).toList(),
    );
    await _prefs.setStringList('studyDates', state.studyDates.toList());
    await _prefs.setInt('dailyGoal', state.dailyGoal);
    await _prefs.setBool('reminderEnabled', state.reminderEnabled);
    await _prefs.setInt('reminderMinutes', state.reminderMinutes);
    await _prefs.setString('interviewDate', state.interviewDate);
    await _prefs.setString(
      'preferredAnswers',
      jsonEncode(state.preferredAnswers),
    );
  }

  void _touchStudyDay() {
    final now = nowFactory();
    final key = AppState._dayKey(now);
    if (!state.studyDates.contains(key)) {
      state = state.copyWith(studyDates: {...state.studyDates, key});
    }
  }

  Future<void> completeOnboarding({
    required String testVersion,
    required bool mode6520,
    required String stateCode,
  }) async {
    state = state.copyWith(
      onboarded: true,
      testVersion: testVersion,
      mode6520: mode6520,
      stateCode: stateCode,
    );
    await _save();
  }

  Future<void> setTestVersion(String version) async {
    state = state.copyWith(testVersion: version);
    await _save();
  }

  Future<void> setMode6520(bool value) async {
    state = state.copyWith(mode6520: value);
    await _save();
  }

  Future<void> setStateCode(String code) async {
    state = state.copyWith(stateCode: code);
    await _save();
  }

  Future<void> setThemeCode(String code) async {
    state = state.copyWith(themeCode: code);
    await _save();
  }

  Future<void> setLanguageCode(String code) async {
    state = state.copyWith(languageCode: code);
    await _save();
  }

  Future<void> setTextScale(double scale) async {
    state = state.copyWith(textScale: scale);
    await _save();
  }

  Future<void> setTtsRate(double rate) async {
    state = state.copyWith(ttsRate: rate);
    await _save();
  }

  Future<void> setVoiceGender(String gender) async {
    state = state.copyWith(voiceGender: gender);
    await _save();
  }

  Future<void> setDailyGoal(int goal) async {
    state = state.copyWith(dailyGoal: goal);
    await _save();
  }

  Future<void> setInterviewDate(String isoDate) async {
    state = state.copyWith(interviewDate: isoDate);
    await _save();
  }

  Future<void> setReminder(bool enabled, int minutes) async {
    state = state.copyWith(
      reminderEnabled: enabled,
      reminderMinutes: minutes,
    );
    await _save();
  }

  Future<void> recordAnswer(String version, int n, bool correct) async {
    _touchStudyDay();
    final k = state.key(version, n);
    final seen = {...state.lastSeenAt, k: DateTime.now().millisecondsSinceEpoch};
    if (correct) {
      state = state.copyWith(
        correctCounts: {
          ...state.correctCounts,
          k: (state.correctCounts[k] ?? 0) + 1,
        },
        lastSeenAt: seen,
      );
    } else {
      state = state.copyWith(
        wrongCounts: {...state.wrongCounts, k: (state.wrongCounts[k] ?? 0) + 1},
        lastSeenAt: seen,
      );
    }
    await _save();
  }

  /// Pins [answer] as the one the user will say for question [n]; passing
  /// null (or re-pinning the same answer) clears the pin.
  Future<void> setPreferredAnswer(
    String version,
    int n,
    String? answer,
  ) async {
    final k = state.key(version, n);
    final next = {...state.preferredAnswers};
    if (answer == null || next[k] == answer) {
      next.remove(k);
    } else {
      next[k] = answer;
    }
    state = state.copyWith(preferredAnswers: next);
    await _save();
  }

  Future<void> toggleBookmark(int n) async {
    final next = {...state.bookmarks};
    if (!next.remove(n)) next.add(n);
    state = state.copyWith(bookmarks: next);
    await _save();
  }

  Future<void> addExamResult(ExamResult result) async {
    _touchStudyDay();
    state = state.copyWith(examHistory: [result, ...state.examHistory]);
    await _save();
  }

  Future<void> resetProgress() async {
    state = state.copyWith(
      correctCounts: {},
      wrongCounts: {},
      bookmarks: {},
      examHistory: [],
      studyDates: {},
    );
    await _save();
  }
}

final appProvider = NotifierProvider<AppStore, AppState>(AppStore.new);
