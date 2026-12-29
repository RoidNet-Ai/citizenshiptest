/// Locale-aware strings. One class so every user-facing string is easy to
/// find and audit; call sites stay `S.xxx`. The active locale map is chosen
/// with [S.setLocale]; missing keys fall back to English.
library;

import 'dart:ui' show TextDirection;

import 'strings_en.dart';
import 'strings_ar.dart';
import 'strings_es.dart';
import 'strings_zh.dart';
import 'strings_zh_hant.dart';
import 'strings_vi.dart';
import 'strings_tl.dart';
import 'strings_hi.dart';
import 'strings_ko.dart';

class S {
  S._();

  /// Supported UI languages (store listings match these).
  static const supportedCodes = ['en', 'ar', 'es', 'zh', 'zh-Hant', 'vi', 'tl', 'hi', 'ko'];

  /// Native names for the settings language picker, keyed by code.
  static const languageNames = {
    'en': 'English',
    'ar': 'العربية',
    'es': 'Español',
    'zh': '中文（简体）',
    'zh-Hant': '中文（繁體）',
    'vi': 'Tiếng Việt',
    'tl': 'Filipino',
    'hi': 'हिन्दी',
    'ko': '한국어',
  };

  static const _maps = <String, Map<String, String>>{
    'en': stringsEn,
    'ar': stringsAr,
    'es': stringsEs,
    'zh': stringsZh,
    'zh-Hant': stringsZhHant,
    'vi': stringsVi,
    'tl': stringsTl,
    'hi': stringsHi,
    'ko': stringsKo,
  };

  static String _locale = 'en';
  static Map<String, String> _t = stringsEn;

  static String get locale => _locale;
  static bool get isRtl => _locale == 'ar';

  static void setLocale(String code) {
    _locale = _maps.containsKey(code) ? code : 'en';
    _t = _maps[_locale]!;
  }

  static String _v(String key) => _t[key] ?? stringsEn[key] ?? key;

  static String _f(String key, List<Object> args) {
    var s = _v(key);
    for (var i = 0; i < args.length; i++) {
      s = s.replaceAll('{$i}', '${args[i]}');
    }
    return s;
  }

  static String get appName => _v('appName');
  static String get welcomeTitle => _v('welcomeTitle');
  static String get welcomeBody => _v('welcomeBody');
  static String get filingDateTitle => _v('filingDateTitle');
  static String get filedBefore => _v('filedBefore');
  static String get filedOnAfter => _v('filedOnAfter');
  static String get whichTest2025 => _v('whichTest2025');
  static String get whichTest2008 => _v('whichTest2008');
  static String get notSureYet => _v('notSureYet');
  static String get notSureNote => _v('notSureNote');
  static String get seniorTitle => _v('seniorTitle');
  static String get seniorNote => _v('seniorNote');
  static String get stateTitle => _v('stateTitle');
  static String get stateNote => _v('stateNote');
  static String get disclaimerTitle => _v('disclaimerTitle');
  static String get disclaimerBody => _v('disclaimerBody');
  static String get agreeContinue => _v('agreeContinue');
  static String get getStarted => _v('getStarted');
  static String get next => _v('next');
  static String get back => _v('back');
  static String get skip => _v('skip');
  static String get navHome => _v('navHome');
  static String get navStudy => _v('navStudy');
  static String get navExam => _v('navExam');
  static String get navStats => _v('navStats');
  static String get navSettings => _v('navSettings');
  static String get readiness => _v('readiness');
  static String get masteredOf => _v('masteredOf');
  static String get continueStudying => _v('continueStudying');
  static String get practice => _v('practice');
  static String get flashcards => _v('flashcards');
  static String get mockExam => _v('mockExam');
  static String get mistakes => _v('mistakes');
  static String get bookmarks => _v('bookmarks');
  static String get listenMode => _v('listenMode');
  static String get categories => _v('categories');
  static String get dayStreak => _v('dayStreak');
  static String get examsTaken => _v('examsTaken');
  static String get passRate => _v('passRate');
  static String rulesShort(String version, String correct, String total) =>
      _f('rulesShort', [version, correct, total]);
  static String get quickActions => _v('quickActions');
  static String get answersThatChange => _v('answersThatChange');
  static String get answersThatChangeSub => _v('answersThatChangeSub');
  static String get studyAll => _v('studyAll');
  static String get searchQuestions => _v('searchQuestions');
  static String get officialAnswers => _v('officialAnswers');
  static String get officialTranslation => _v('officialTranslation');
  static String get myAnswer => _v('myAnswer');
  static String get chooseYourAnswer => _v('chooseYourAnswer');
  static String get tapToReveal => _v('tapToReveal');
  static String get starredOnly => _v('starredOnly');
  static String get variableAnswer => _v('variableAnswer');
  static String get practiceTitle => _v('practiceTitle');
  static String get correct => _v('correct');
  static String get rightLabel => _v('rightLabel');
  static String get wrongLabel => _v('wrongLabel');
  static String get notQuite => _v('notQuite');
  static String get acceptableAnswers => _v('acceptableAnswers');
  static String get nextQuestion => _v('nextQuestion');
  static String get finish => _v('finish');
  static String get sessionComplete => _v('sessionComplete');
  static String get youAnswered => _v('youAnswered');
  static String get knewIt => _v('knewIt');
  static String get didntKnow => _v('didntKnow');
  static String get tapToFlip => _v('tapToFlip');
  static String get deckFinished => _v('deckFinished');
  static String get restartDeck => _v('restartDeck');
  static String get examTitle => _v('examTitle');
  static String get examHowItWorks => _v('examHowItWorks');
  static String get examRules2008 => _v('examRules2008');
  static String get examRules6520 => _v('examRules6520');
  static String get startExam => _v('startExam');
  static String get resumeExam => _v('resumeExam');
  static String resumeExamSub(Object done, Object total) =>
      _f('resumeExamSub', [done, total]);
  static String bankShareLine(Object count, Object pct) =>
      _f('bankShareLine', [count, pct]);
  static String get readAloud => _v('readAloud');
  static String get saveQuestion => _v('saveQuestion');
  static String get showAnswers => _v('showAnswers');
  static String get iAnsweredCorrectly => _v('iAnsweredCorrectly');
  static String get iWasWrong => _v('iWasWrong');
  static String get youPassed => _v('youPassed');
  static String get youFailed => _v('youFailed');
  static String get passMessage => _v('passMessage');
  static String get failMessage => _v('failMessage');
  static String get examStoppedEarly => _v('examStoppedEarly');
  static String get tryAgain => _v('tryAgain');
  static String get reviewMistakes => _v('reviewMistakes');
  static String get mistakesTitle => _v('mistakesTitle');
  static String get noMistakes => _v('noMistakes');
  static String get clearWhenMastered => _v('clearWhenMastered');
  static String get statsTitle => _v('statsTitle');
  static String get byCategory => _v('byCategory');
  static String get examHistory => _v('examHistory');
  static String get noExamsYet => _v('noExamsYet');
  static String get accuracy => _v('accuracy');
  static String get questionsSeen => _v('questionsSeen');
  static String get passed => _v('passed');
  static String get failed => _v('failed');
  static String get officialsTitle => _v('officialsTitle');
  static String get officialsIntro => _v('officialsIntro');
  static String get federalNow => _v('federalNow');
  static String get president => _v('president');
  static String get vicePresident => _v('vicePresident');
  static String get speaker => _v('speaker');
  static String get chiefJustice => _v('chiefJustice');
  static String get inYourState => _v('inYourState');
  static String get stateCapital => _v('stateCapital');
  static String get yourSenators => _v('yourSenators');
  static String get yourRepresentative => _v('yourRepresentative');
  static String get yourGovernor => _v('yourGovernor');
  static String get checkAt => _v('checkAt');
  static String get chooseStateFirst => _v('chooseStateFirst');
  static String get dcNote => _v('dcNote');
  static String get territoryNote => _v('territoryNote');
  static String get officialUpdates => _v('officialUpdates');
  static String get appLanguage => _v('appLanguage');
  static String get settingsTitle => _v('settingsTitle');
  static String get testSection => _v('testSection');
  static String get testVersion => _v('testVersion');
  static String get test2025 => _v('test2025');
  static String get test2008 => _v('test2008');
  static String get mode6520label => _v('mode6520label');
  static String get mode6520sub => _v('mode6520sub');
  static String get stateOfResidence => _v('stateOfResidence');
  static String get displaySection => _v('displaySection');
  static String get themeLabel => _v('themeLabel');
  static String get themeSystem => _v('themeSystem');
  static String get themeLight => _v('themeLight');
  static String get themeDark => _v('themeDark');
  static String get textSize => _v('textSize');
  static String get speechRate => _v('speechRate');
  static String get voice => _v('voice');
  static String get hardestQuestions => _v('hardestQuestions');
  static String missedTimes(int n) => _f('missedTimes', [n]);
  static String get voiceFemale => _v('voiceFemale');
  static String get voiceMale => _v('voiceMale');
  static String get dataSection => _v('dataSection');
  static String get resetProgress => _v('resetProgress');
  static String get resetConfirm => _v('resetConfirm');
  static String get cancel => _v('cancel');
  static String get reset => _v('reset');
  static String get aboutSection => _v('aboutSection');
  static String get shareApp => _v('shareApp');
  static String get rateApp => _v('rateApp');
  static String get feedback => _v('feedback');
  static String get privacyPolicy => _v('privacyPolicy');
  static String get adsPrivacyOptions => _v('adsPrivacyOptions');
  static String get termsOfUse => _v('termsOfUse');
  static String get disclaimerEntry => _v('disclaimerEntry');
  static String get version => _v('version');
  static String get shareText => _v('shareText');
  static String get feedbackSubject => _v('feedbackSubject');
  static String get sourcesBody => _v('sourcesBody');
  static String get loading => _v('loading');
  static String get ready => _v('ready');
  static String get readingTest => _v('readingTest');
  static String get readingIntro => _v('readingIntro');
  static String get readThisSentence => _v('readThisSentence');
  static String get iReadIt => _v('iReadIt');
  static String get needsPractice => _v('needsPractice');
  static String get writingTest => _v('writingTest');
  static String get writingIntro => _v('writingIntro');
  static String get listenAndWrite => _v('listenAndWrite');
  static String get playSentence => _v('playSentence');
  static String get typeWhatYouHear => _v('typeWhatYouHear');
  static String get checkAnswer => _v('checkAnswer');
  static String get n400Title => _v('n400Title');
  static String get n400Short => _v('n400Short');
  static String get whyOfficerAsks => _v('whyOfficerAsks');
  static String get hearQuestion => _v('hearQuestion');
  static String get allParts => _v('allParts');
  static String get practiceAnswering => _v('practiceAnswering');
  static String get previousQuestion => _v('previousQuestion');
  static String get whyThisAnswer => _v('whyThisAnswer');
  static String get listenTitle => _v('listenTitle');
  static String get studyPlan => _v('studyPlan');
  static String get processGuide => _v('processGuide');
  static String get dailyGoalLabel => _v('dailyGoalLabel');
  static String get dailyReminder => _v('dailyReminder');
  static String get reminderSubtitle => _v('reminderSubtitle');
  static String get reminderOff => _v('reminderOff');
  static String get reminderDenied => _v('reminderDenied');
  static String get reminderTitle => _v('reminderTitle');
  static String get spokenInterview => _v('spokenInterview');
  static String get spokenIntro => _v('spokenIntro');
  static String get yourTurn => _v('yourTurn');
  static String get hearOfficialAnswers => _v('hearOfficialAnswers');
  static String get question => _v('question');
  static String get listenIntro => _v('listenIntro');
  static String get playAll => _v('playAll');
  static String get speechSpeed => _v('speechSpeed');
  static String get listenFinished => _v('listenFinished');
  static String get pressBackAgainToExit => _v('pressBackAgainToExit');
  static String examRules2025(int asked, int pass, int fail) => _f('examRules2025', [asked, pass, fail]);
  static String questionsPerDay(int n) => _f('questionsPerDay', [n]);
  static String reminderBody(int goal) => _f('reminderBody', [goal]);
  static String get notNow => _v('notNow');
  static String get storeUnavailable => _v('storeUnavailable');
  static String get purchaseNotCompleted => _v('purchaseNotCompleted');
  static String get proActive => _v('proActive');
  static String get restoreNoneFound => _v('restoreNoneFound');
  static String get proWelcomeTitle => _v('proWelcomeTitle');
  static String get proHeadline => _v('proHeadline');
  static String get proWelcomeBody => _v('proWelcomeBody');
  static String get proFeatureMocks => _v('proFeatureMocks');
  static String get proFeatureDrills => _v('proFeatureDrills');
  static String get proFeatureReadAloud => _v('proFeatureReadAloud');
  static String get proFeatureChallenge => _v('proFeatureChallenge');
  static String get proFeatureOffline => _v('proFeatureOffline');
  static String get proFeatureRemoveAds => _v('proFeatureRemoveAds');
  static String get rewardedMockTitle => _v('rewardedMockTitle');
  static String get rewardedMockBody => _v('rewardedMockBody');
  static String get rewardedWatch => _v('rewardedWatch');
  static String get rewardedGoPro => _v('rewardedGoPro');
  static String get rewardedUnavailable => _v('rewardedUnavailable');
  static String freeOpenCount(int open, int total) =>
      _f('freeOpenCount', [open, total]);
  static String get rewardedUnlock10 => _v('rewardedUnlock10');
  static String get rewardedUnlocked => _v('rewardedUnlocked');
  static String get proLifetime => _v('proLifetime');
  static String get proYearly => _v('proYearly');
  static String get pass1Week => _v('pass1Week');
  static String get pass1Month => _v('pass1Month');
  static String get payOnceKeepForever => _v('payOnceKeepForever');
  static String get billedYearly => _v('billedYearly');
  static String get proBestValue => _v('proBestValue');
  static String get passSectionLabel => _v('passSectionLabel');
  static String get proWelcomeOff => _v('proWelcomeOff');
  static String get continuePurchase => _v('continuePurchase');
  static String get restorePurchases => _v('restorePurchases');
  static String get purchaseLegal => _v('purchaseLegal');
  static String get proSection => _v('proSection');
  static String get upgradeToPro => _v('upgradeToPro');
  static String get goalTitle => _v('goalTitle');
  static String get goalSubtitle => _v('goalSubtitle');
  static String get interviewDateTitle => _v('interviewDateTitle');
  static String get interviewDateHint => _v('interviewDateHint');
  static String get interviewCountdownTitle => _v('interviewCountdownTitle');
  static String interviewInDays(int days) => _f('interviewInDays', [days]);
  static String get interviewToday => _v('interviewToday');
  static String get interviewTomorrow => _v('interviewTomorrow');
  static String get interviewDateEmpty => _v('interviewDateEmpty');
  static String get interviewClear => _v('interviewClear');
  static String get mockLimitTitle => _v('mockLimitTitle');
  static String get mockLimitBody => _v('mockLimitBody');
  static String get dailyQuestion => _v('dailyQuestion');
  static String get proLockTitle => _v('proLockTitle');
  static String get proLockBody => _v('proLockBody');
  static String get challengeMode => _v('challengeMode');
  static String get challengeRules => _v('challengeRules');
  static String get challengeOverTitle => _v('challengeOverTitle');
  static String get challengeNewBest => _v('challengeNewBest');
  static String get playAgain => _v('playAgain');
  static String get updateAvailableTitle => _v('updateAvailableTitle');
  static String updateAvailableBody(String version) =>
      _f('updateAvailableBody', [version]);
  static String get updateNow => _v('updateNow');
  static String get updateLater => _v('updateLater');
  static String get latestVersion => _v('latestVersion');
  static String get checkForUpdates => _v('checkForUpdates');
  static String get voiceGrading => _v('voiceGrading');
  static String get voiceGradingSub => _v('voiceGradingSub');
  static String get tapToSpeak => _v('tapToSpeak');
  static String get listeningTapStop => _v('listeningTapStop');
  static String heardYou(String text) => _f('heardYou', [text]);
  static String get verdictCorrect => _v('verdictCorrect');
  static String get verdictClose => _v('verdictClose');
  static String get verdictWrong => _v('verdictWrong');
  static String get voiceUnavailable => _v('voiceUnavailable');
  static String get voiceVariable => _v('voiceVariable');
  static String get micPermission => _v('micPermission');
  static String get n400FiledBeforeSub => _v('n400FiledBeforeSub');
  static String get n400FiledOnAfterSub => _v('n400FiledOnAfterSub');
  static String get privacyOptionsFailed => _v('privacyOptionsFailed');



  static String challengeBest(int n) => _f('challengeBest', [n]);
  static String challengeScore(int n) => _f('challengeScore', [n]);
  static String passDaysAccess(int days) => _f('passDaysAccess', [days]);
  static String proPassUntil(String date) => _f('proPassUntil', [date]);
  static String get arabicExplanation => _v('arabicExplanation');
  static String get journeyTitle => _v('journeyTitle');
  static String get journeyLearn => _v('journeyLearn');
  static String get journeySpeak => _v('journeySpeak');
  static String get journeyReadWrite => _v('journeyReadWrite');
  static String get journeyPlan => _v('journeyPlan');
  static String get planIntro => _v('planIntro');
  static String get planPickDate => _v('planPickDate');
  static String get planChangeDate => _v('planChangeDate');
  static String get planDeleteDate => _v('planDeleteDate');
  static String get planDeleteConfirm => _v('planDeleteConfirm');
  static String planDaysLeft(int n) => _f('planDaysLeft', [n]);
  static String get planToday => _v('planToday');
  static String planLearnNew(int n) => _f('planLearnNew', [n]);
  static String planReviewWeak(int n) => _f('planReviewWeak', [n]);
  static String get planReadWrite => _v('planReadWrite');
  static String get planMockToday => _v('planMockToday');
  static String planMockIn(int n) => _f('planMockIn', [n]);
  static String get planAllMastered => _v('planAllMastered');
  static String planPerDay(int n) => _f('planPerDay', [n]);
}

/// Paragraph direction for bank content, decided by the first
/// strong-directional character (the same rule bidi uses for paragraph
/// direction). The civics banks are English while the official 2008
/// translations include RTL languages, and the UI locale is independent of
/// both: without this, an English question in an Arabic UI inherits RTL
/// paragraph direction and its trailing punctuation jumps to the line start.
TextDirection directionOf(String text) {
  for (final r in text.runes) {
    if (r >= 0x0590 && r <= 0x08FF) return TextDirection.rtl; // Hebrew/Arabic
    if ((r >= 0x41 && r <= 0x5A) || (r >= 0x61 && r <= 0x7A)) {
      return TextDirection.ltr;
    }
  }
  return TextDirection.ltr;
}
