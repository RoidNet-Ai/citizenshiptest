/// English-first strings (architecture ready for more locales later).
/// Kept as one class so every user-facing string is easy to find and audit.
class S {
  S._();

  static const appName = 'Citizenship Test Prep 2027';

  // Onboarding
  static const welcomeTitle = 'Pass your U.S. citizenship test';
  static const welcomeBody =
      'Every official USCIS civics question, the real exam rules, and tools built for the oral interview.';
  static const filingDateTitle = 'When did you (or will you) file Form N-400?';
  static const filedBefore = 'Before October 20, 2025';
  static const filedOnAfter = 'On or after October 20, 2025';
  static const whichTest2025 =
      'You will take the 2025 test: 20 spoken questions from 128, 12 correct to pass.';
  static const whichTest2008 =
      'You will take the 2008 test: 10 spoken questions from 100, 6 correct to pass.';
  static const notSureYet = 'Not sure / not filed yet';
  static const notSureNote =
      'Most new applicants take the 2025 test. You can switch any time in Settings.';
  static const seniorTitle =
      'Are you 65 or older and a 20+ year permanent resident?';
  static const seniorNote =
      'You may study a shorter list of 20 questions and take the test in the language of your choice.';
  static const stateTitle = 'Which state or territory do you live in?';
  static const stateNote =
      'Used for answers that depend on where you live, like your state capital. You can change it later.';
  static const disclaimerTitle = 'Good to know';
  static const disclaimerBody =
      'This app is not affiliated with USCIS or any government agency. '
      'All questions and answers are the official USCIS study materials, which are public information. '
      'Some answers change after elections or appointments - always confirm the current officials at your interview. '
      'The app shows you where to check.';
  static const agreeContinue = 'I understand - continue';
  static const getStarted = 'Get started';
  static const next = 'Next';
  static const back = 'Back';
  static const skip = 'Skip for now';

  // Navigation
  static const navHome = 'Home';
  static const navStudy = 'Study';
  static const navExam = 'Exam';
  static const navStats = 'Stats';
  static const navSettings = 'Settings';

  // Home
  static const readiness = 'Readiness';
  static const masteredOf = 'mastered';
  static const continueStudying = 'Continue studying';
  static const practice = 'Practice';
  static const flashcards = 'Flashcards';
  static const mockExam = 'Mock exam';
  static const mistakes = 'Mistakes';
  static const bookmarks = 'Saved';
  static const listenMode = 'Listen';
  static const categories = 'Categories';
  static const dayStreak = 'day streak';
  static const examsTaken = 'exams taken';
  static const passRate = 'pass rate';
  static const quickActions = 'Quick actions';
  static const answersThatChange = 'Answers that change';
  static const answersThatChangeSub =
      'Officials, senators, your governor - check before the interview';

  // Study
  static const studyAll = 'All questions';
  static const searchQuestions = 'Search questions';
  static const officialAnswers = 'Official answers';
  static const tapToReveal = 'Tap to reveal the answers';
  static const starredOnly = '65/20 list';
  static const variableAnswer =
      'This answer depends on you or changes over time';

  // Practice
  static const practiceTitle = 'Practice';
  static const correct = 'Correct!';
  static const notQuite = 'Not quite';
  static const acceptableAnswers = 'USCIS accepts these answers:';
  static const nextQuestion = 'Next question';
  static const finish = 'Finish';
  static const sessionComplete = 'Session complete';
  static const youAnswered = 'You answered';

  // Flashcards
  static const knewIt = 'I knew it';
  static const didntKnow = 'I didn\'t know';
  static const tapToFlip = 'Tap the card to see the answers';
  static const deckFinished = 'Deck finished';
  static const restartDeck = 'Restart deck';

  // Exam
  static const examTitle = 'Mock exam';
  static const examHowItWorks = 'Just like the real interview';
  static String examRules2025(int asked, int pass, int fail) =>
      'The officer asks up to $asked questions. $pass correct answers pass, $fail wrong answers fail. The interview stops as soon as you pass or fail.';
  static const examRules2008 =
      'The officer asks up to 10 questions. You pass with 6 correct answers.';
  static const examRules6520 =
      'You will be asked up to 10 questions from your special list of 20. You pass with 6 correct answers.';
  static const startExam = 'Start exam';
  static const readAloud = 'Read aloud';
  static const showAnswers = 'Show official answers';
  static const iAnsweredCorrectly = 'I answered correctly';
  static const iWasWrong = 'I got it wrong';
  static const youPassed = 'You passed!';
  static const youFailed = 'Not this time';
  static const passMessage =
      'You would have passed the real civics test today. Keep the streak going until your interview.';
  static const failMessage =
      'The real test stops here too. Review your mistakes and try again - you are getting closer.';
  static const examStoppedEarly =
      'The interview ended early, exactly like the real one.';
  static const tryAgain = 'Try again';
  static const reviewMistakes = 'Review mistakes';

  // Mistakes
  static const mistakesTitle = 'Mistakes to review';
  static const noMistakes = 'No mistakes right now. Great work.';
  static const clearWhenMastered =
      'A question leaves this list once you answer it correctly twice.';

  // Stats
  static const statsTitle = 'Your progress';
  static const byCategory = 'By category';
  static const examHistory = 'Exam history';
  static const noExamsYet = 'No mock exams yet. Take one from the Exam tab.';
  static const accuracy = 'Accuracy';
  static const questionsSeen = 'Questions seen';
  static const passed = 'PASSED';
  static const failed = 'FAILED';

  // Officials page
  static const officialsTitle = 'Answers that change';
  static const officialsIntro =
      'USCIS asks for the officials serving at the time of YOUR interview. These change after elections and appointments. Always verify before your interview:';
  static const federalNow = 'Federal officials (USCIS update page, Sept 2025)';
  static const president = 'President';
  static const vicePresident = 'Vice President';
  static const speaker = 'Speaker of the House';
  static const chiefJustice = 'Chief Justice';
  static const inYourState = 'In your state';
  static const stateCapital = 'State capital';
  static const yourSenators = 'Your U.S. senators';
  static const yourRepresentative = 'Your U.S. representative';
  static const yourGovernor = 'Your governor';
  static const checkAt = 'Check at';
  static const chooseStateFirst =
      'Choose your state in Settings to see local answers here.';
  static const dcNote =
      'Washington, D.C. has no U.S. senators and no voting representative.';
  static const territoryNote =
      'Territories have no U.S. senators; some have a nonvoting delegate.';
  static const officialUpdates = 'USCIS: check for test updates';

  // Settings
  static const settingsTitle = 'Settings';
  static const testSection = 'Your test';
  static const testVersion = 'Test version';
  static const test2025 = '2025 test (128 questions)';
  static const test2008 = '2008 test (100 questions)';
  static const mode6520label = '65/20 shorter list';
  static const mode6520sub = 'Study only the 20 starred questions';
  static const stateOfResidence = 'State / territory';
  static const displaySection = 'Display';
  static const themeLabel = 'Theme';
  static const themeSystem = 'System';
  static const themeLight = 'Light';
  static const themeDark = 'Dark';
  static const textSize = 'Text size';
  static const speechRate = 'Reading speed';
  static const dataSection = 'Your data';
  static const resetProgress = 'Reset all progress';
  static const resetConfirm =
      'This clears your stats, saved questions and exam history on this device. Continue?';
  static const cancel = 'Cancel';
  static const reset = 'Reset';
  static const aboutSection = 'About';
  static const shareApp = 'Share this app';
  static const rateApp = 'Rate this app';
  static const feedback = 'Send feedback';
  static const privacyPolicy = 'Privacy policy';
  static const adsPrivacyOptions = 'Ad privacy options';
  static const termsOfUse = 'Terms of use';
  static const disclaimerEntry = 'Legal disclaimer & sources';
  static const version = 'Version';
  static const shareText =
      'Studying for the U.S. citizenship test? This app has every official USCIS question with the real exam rules: ';
  static const feedbackSubject = 'Citizenship Test Prep - feedback';
  static const sourcesBody =
      'Questions and answers: official USCIS civics study materials (public information per uscis.gov website policies). '
      'This app is not affiliated with, endorsed by, or connected to USCIS, DHS, or any government agency. '
      'No USCIS images, logos, or seals are used. Always confirm answers that change at your interview.';

  // Splash
  static const loading = 'Preparing your questions...';
  static const ready = 'Ready';

  // Reading test (USCIS reading vocabulary, M-1122)
  static const readingTest = 'Reading test';
  static const readingIntro =
      'In the real interview the officer shows you a sentence on a tablet and asks you to read it out loud. You must read 1 of 3 sentences correctly. Practice with sentences built only from the official USCIS vocabulary list.';
  static const readThisSentence = 'Read this sentence out loud, then grade yourself honestly:';
  static const iReadIt = 'I read it correctly';
  static const needsPractice = 'Needs practice';

  // Writing test (USCIS writing vocabulary, M-1122)
  static const writingTest = 'Writing test';
  static const writingIntro =
      'In the real interview the officer reads a sentence out loud and asks you to write it on a tablet. You must write 1 of 3 sentences correctly. Listen to each sentence and type what you hear. All sentences use only the official USCIS vocabulary list.';
  static const listenAndWrite = 'Listen to the sentence and write what you hear.';
  static const playSentence = 'Play sentence';
  static const typeWhatYouHear = 'Type what you hear';
  static const checkAnswer = 'Check answer';

  // N-400 interview practice
  static const n400Title = 'N-400 interview practice';
  static const n400Short = 'N-400 interview';
  static const whyOfficerAsks = 'Why the officer asks this';
  static const hearQuestion = 'Hear the question';
  static const allParts = 'All parts';
  static const practiceAnswering =
      'Answer out loud with YOUR real information, like in the interview.';
  static const previousQuestion = 'Previous';

  // Explanations
  static const whyThisAnswer = 'Why this is the answer';

  // Listen mode
  static const listenTitle = 'Listen mode';

  // Daily plan + reminders (local notifications only)
  static const studyPlan = 'Study plan';
  static const dailyGoalLabel = 'Daily goal';
  static String questionsPerDay(int n) => '$n questions per day';
  static const dailyReminder = 'Daily reminder';
  static const reminderSubtitle =
      'One local notification per day. Nothing leaves your phone.';
  static const reminderOff = 'Off';
  static const reminderDenied =
      'Notifications are off for this app. Enable them in system settings to get reminders.';
  static const reminderTitle = 'Time for your civics practice';
  static String reminderBody(int goal) =>
      'Study $goal questions today to keep your streak going.';

  // Spoken mock interview
  static const spokenInterview = 'Spoken interview';
  static const spokenIntro =
      'The closest practice to the real thing: the app asks each question out loud, you answer with your voice, then you hear the official answers and grade yourself honestly.';
  static const yourTurn = 'Your turn - answer out loud';
  static const hearOfficialAnswers = 'Hear the official answers';
  static const question = 'Question';
  static const listenIntro =
      'Hands-free practice: every question and its official answers read out loud, one after another. The real interview is spoken, so training your ear matters.';
  static const playAll = 'Play all questions';
  static const speechSpeed = 'Speed';
  static const listenFinished = 'Finished the whole bank. Well done!';

  // Misc
  static const pressBackAgainToExit = 'Press back again to exit';
}
