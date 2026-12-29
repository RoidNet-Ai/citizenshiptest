/// Arabic strings (فصحى). Keys must match stringsEn.
const stringsAr = <String, String>{
  'appName': 'اختبار الجنسية الأمريكية 2027',

  // Onboarding
  'welcomeTitle': 'اجتز اختبار الجنسية الأمريكية',
  'welcomeBody':
      'كل أسئلة التربية المدنية الرسمية من USCIS، وقواعد الامتحان الحقيقية، وأدوات مصممة للمقابلة الشفهية.',
  'filingDateTitle': 'متى قدمت (أو ستقدم) نموذج N-400؟',
  'filedBefore': 'قبل 20 أكتوبر 2025',
  'filedOnAfter': 'في 20 أكتوبر 2025 أو بعده',
  'whichTest2025':
      'ستخضع لاختبار 2025: \u206620\u2069 سؤالًا شفهيًا من أصل 128، وتحتاج 12 إجابة صحيحة للنجاح.',
  'whichTest2008':
      'ستخضع لاختبار 2008: \u206610\u2069 أسئلة شفهية من أصل 100، وتحتاج 6 إجابات صحيحة للنجاح.',
  'notSureYet': 'لست متأكدًا / لم أقدم بعد',
  'notSureNote':
      'معظم المتقدمين الجدد يخضعون لاختبار 2025. يمكنك التغيير في أي وقت من الإعدادات.',
  'seniorTitle': 'هل عمرك 65 عامًا أو أكثر وكنت مقيمًا دائمًا لأكثر من 20 عامًا؟',
  'seniorNote':
      'يمكنك دراسة قائمة مختصرة من 20 سؤالًا وأداء الاختبار باللغة التي تختارها.',
  'stateTitle': 'في أي ولاية أو إقليم تعيش؟',
  'stateNote':
      'تُستخدم للإجابات التي تعتمد على مكان إقامتك، مثل عاصمة ولايتك. يمكنك تغييرها لاحقًا.',
  'disclaimerTitle': 'معلومات مهمة',
  'disclaimerBody':
      'هذا التطبيق غير تابع لـ USCIS أو أي جهة حكومية. '
      'جميع الأسئلة والأجوبة هي مواد الدراسة الرسمية من USCIS، وهي معلومات عامة. '
      'بعض الأجوبة تتغير بعد الانتخابات أو التعيينات - تأكد دائمًا من المسؤولين الحاليين في مقابلتك. '
      'يرشدك التطبيق إلى أماكن التحقق.',
  'agreeContinue': 'فهمت - متابعة',
  'getStarted': 'ابدأ الآن',
  'next': 'التالي',
  'back': 'رجوع',
  'skip': 'تخطَّ الآن',

  // Navigation
  'navHome': 'الرئيسية',
  'navStudy': 'الدراسة',
  'navExam': 'الامتحان',
  'navStats': 'التقدم',
  'navSettings': 'الإعدادات',

  // Home
  'readiness': 'الجاهزية',
  'masteredOf': 'أتقنت',
  'continueStudying': 'متابعة الدراسة',
  'practice': 'تدريب',
  'flashcards': 'بطاقات تعليمية',
  'mockExam': 'امتحان تجريبي',
  'mistakes': 'الأخطاء',
  'bookmarks': 'المحفوظات',
  'listenMode': 'استماع',
  'categories': 'الفئات',
  'dayStreak': 'أيام متتالية',
  'examsTaken': 'امتحانات مكتملة',
  'passRate': 'نسبة النجاح',
  'rulesShort': 'اختبار {0} · {1} من {2} للنجاح',
  'quickActions': 'إجراءات سريعة',
  'answersThatChange': 'أجوبة تتغير',
  'answersThatChangeSub':
      'المسؤولون وأعضاء مجلس الشيوخ والحاكم - تحقق منهم قبل المقابلة',

  // Study
  'studyAll': 'كل الأسئلة',
  'searchQuestions': 'ابحث في الأسئلة',
  'officialAnswers': 'الأجوبة الرسمية',
  'officialTranslation': 'الترجمة الرسمية من USCIS',
  'myAnswer': 'إجابتي',
  'chooseYourAnswer': 'اضغط على جواب لجعله إجابتك - يظهر أولاً وتقرأه المقابلة أولاً.',
  'tapToReveal': 'اضغط لإظهار الأجوبة',
  'starredOnly': 'قائمة 65/20',
  'variableAnswer': 'هذه الإجابة تعتمد عليك أو تتغير بمرور الوقت',

  // Practice
  'practiceTitle': 'تدريب',
  'correct': 'صحيح!',
  'rightLabel': 'صحيحة',
  'wrongLabel': 'خاطئة',
  'notQuite': 'ليست الإجابة الصحيحة',
  'acceptableAnswers': 'تقبل USCIS هذه الأجوبة:',
  'nextQuestion': 'السؤال التالي',
  'finish': 'إنهاء',
  'sessionComplete': 'اكتملت الجلسة',
  'youAnswered': 'أجبت على',

  // Flashcards
  'knewIt': 'كنت أعرفها',
  'didntKnow': 'لم أكن أعرفها',
  'tapToFlip': 'اضغط على البطاقة لرؤية الأجوبة',
  'deckFinished': 'انتهت البطاقات',
  'restartDeck': 'إعادة البطاقات',

  // Exam
  'examTitle': 'امتحان تجريبي',
  'examHowItWorks': 'تمامًا كما في المقابلة الحقيقية',
  'examRules2025':
      'يسألك الموظف حتى {0} سؤالًا. النجاح بـ {1} إجابات صحيحة، والرسوب بـ {2} إجابات خاطئة. تتوقف المقابلة فور نجاحك أو رسوبك.',
  'examRules2008':
      'يسألك الموظف حتى 10 أسئلة. تنجح بـ 6 إجابات صحيحة.',
  'examRules6520':
      'سيُسأل حتى 10 أسئلة من قائمتك الخاصة المكونة من 20 سؤالًا. تنجح بـ 6 إجابات صحيحة.',
  'startExam': 'ابدأ الامتحان',
  'resumeExam': 'متابعة الاختبار التجريبي',
  'resumeExamSub': 'تمت الإجابة على {0} من {1}',
  'bankShareLine': '{0} سؤالًا - {1}% من بنك الأسئلة',
  'readAloud': 'اقرأ بصوت عالٍ',
  'saveQuestion': 'حفظ السؤال',
  'showAnswers': 'أظهر الأجوبة الرسمية',
  'iAnsweredCorrectly': 'أجبت إجابة صحيحة',
  'iWasWrong': 'أخطأت',
  'youPassed': 'نجحت!',
  'youFailed': 'ليس هذه المرة',
  'passMessage':
      'كنت ستجتاز اختبار التربية المدنية الحقيقي اليوم. واصل الاستعداد حتى موعد مقابلتك.',
  'failMessage':
      'الاختبار الحقيقي يتوقف هنا أيضًا. راجع أخطاءك وحاول مجددًا - أنت تقترب.',
  'examStoppedEarly': 'انتهت المقابلة مبكرًا، تمامًا كما يحدث في الحقيقة.',
  'tryAgain': 'حاول مجددًا',
  'reviewMistakes': 'مراجعة الأخطاء',

  // Mistakes
  'mistakesTitle': 'أخطاء للمراجعة',
  'noMistakes': 'لا أخطاء حاليًا. عمل رائع.',
  'clearWhenMastered':
      'يُحذف السؤال من هذه القائمة بعد أن تجيب عنه إجابة صحيحة مرتين.',

  // Stats
  'statsTitle': 'تقدمك',
  'byCategory': 'حسب الفئة',
  'examHistory': 'سجل الامتحانات',
  'noExamsYet': 'لا امتحانات تجريبية بعد. ابدأ واحدًا من تبويب الامتحان.',
  'accuracy': 'الدقة',
  'questionsSeen': 'أسئلة اطّلعت عليها',
  'passed': 'ناجح',
  'failed': 'راسب',

  // Officials page
  'officialsTitle': 'أجوبة تتغير',
  'officialsIntro':
      'تسأل USCIS عن المسؤولين الموجودين في مناصبهم وقت مقابلتك أنت. وتتغير هذه الأسماء بعد الانتخابات والتعيينات. تحقق دائمًا قبل مقابلتك:',
  'federalNow': 'المسؤولون الفيدراليون (صفحة تحديثات USCIS، سبتمبر 2025)',
  'president': 'الرئيس',
  'vicePresident': 'نائب الرئيس',
  'speaker': 'رئيس مجلس النواب',
  'chiefJustice': 'رئيس المحكمة العليا',
  'inYourState': 'في ولايتك',
  'stateCapital': 'عاصمة الولاية',
  'yourSenators': 'أعضاء مجلس الشيوخ عن ولايتك',
  'yourRepresentative': 'عضو مجلس النواب عن منطقتك',
  'yourGovernor': 'حاكم ولايتك',
  'checkAt': 'تحقق عبر',
  'chooseStateFirst': 'اختر ولايتك في الإعدادات لرؤية الأجوبة المحلية هنا.',
  'dcNote':
      'لا يوجد لواشنطن العاصمة أعضاء في مجلس الشيوخ ولا عضو مصوّت في مجلس النواب.',
  'territoryNote':
      'لا يوجد للأقاليم أعضاء في مجلس الشيوخ؛ وبعضها له مندوب غير مصوّت.',
  'officialUpdates': 'USCIS: تحقق من تحديثات الاختبار',

  // Settings
  'appLanguage': 'لغة التطبيق',
  'settingsTitle': 'الإعدادات',
  'testSection': 'اختبارك',
  'testVersion': 'نسخة الاختبار',
  'test2025': 'اختبار 2025 (128 سؤالًا)',
  'test2008': 'اختبار 2008 (100 سؤال)',
  'mode6520label': 'قائمة 65/20 المختصرة',
  'mode6520sub': 'ادرس الأسئلة الـ 20 المميزة بنجمة فقط',
  'stateOfResidence': 'الولاية / الإقليم',
  'displaySection': 'العرض',
  'themeLabel': 'المظهر',
  'themeSystem': 'النظام',
  'themeLight': 'فاتح',
  'themeDark': 'داكن',
  'textSize': 'حجم النص',
  'speechRate': 'سرعة القراءة',
  'voice': 'الصوت',
  'hardestQuestions': 'أصعب الأسئلة',
  'missedTimes': '{0}× خطأ',
  'voiceFemale': 'أنثى',
  'voiceMale': 'ذكر',
  'dataSection': 'بياناتك',
  'resetProgress': 'إعادة تعيين كل التقدم',
  'resetConfirm':
      'سيؤدي هذا إلى مسح إحصاءاتك وأسئلتك المحفوظة وسجل امتحاناتك على هذا الجهاز. متابعة؟',
  'cancel': 'إلغاء',
  'reset': 'إعادة تعيين',
  'aboutSection': 'حول',
  'shareApp': 'شارك التطبيق',
  'rateApp': 'قيّم التطبيق',
  'feedback': 'أرسل ملاحظات',
  'privacyPolicy': 'سياسة الخصوصية',
  'adsPrivacyOptions': 'خيارات خصوصية الإعلانات',
  'termsOfUse': 'شروط الاستخدام',
  'disclaimerEntry': 'إخلاء المسؤولية القانوني والمصادر',
  'version': 'الإصدار',
  'shareText':
      'تستعد لاختبار الجنسية الأمريكية؟ هذا التطبيق يحتوي كل أسئلة USCIS الرسمية مع قواعد الامتحان الحقيقية: ',
  'feedbackSubject': 'اختبار الجنسية الأمريكية - ملاحظات',
  'sourcesBody':
      'الأسئلة والأجوبة: مواد الدراسة الرسمية للتربية المدنية من USCIS (معلومات عامة وفق سياسات موقع uscis.gov). '
      'هذا التطبيق غير تابع لـ USCIS أو DHS أو أي جهة حكومية ولا يقرّه أي منها. '
      'لا يستخدم التطبيق أي صور أو شعارات أو أختام رسمية لـ USCIS. تأكد دائمًا من الأجوبة المتغيرة في مقابلتك.',

  // Splash
  'loading': 'جارٍ تجهيز أسئلتك...',
  'ready': 'جاهز',

  // Reading test
  'readingTest': 'اختبار القراءة',
  'readingIntro':
      'في المقابلة الحقيقية يعرض عليك الموظف جملة على جهاز لوحي ويطلب منك قراءتها بصوت عالٍ. يجب أن تقرأ جملة واحدة من 3 جمل قراءة صحيحة. تدرّب بجمل مبنية حصريًا من قائمة المفردات الرسمية لـ USCIS.',
  'readThisSentence': 'اقرأ هذه الجملة بصوت عالٍ، ثم قيّم نفسك بصراحة:',
  'iReadIt': 'قرأتها قراءة صحيحة',
  'needsPractice': 'تحتاج تدريبًا',

  // Writing test
  'writingTest': 'اختبار الكتابة',
  'writingIntro':
      'في المقابلة الحقيقية يقرأ الموظف جملة بصوت عالٍ ويطلب منك كتابتها على جهاز لوحي. يجب أن تكتب جملة واحدة من 3 جمل كتابة صحيحة. استمع لكل جملة واكتب ما تسمعه. جميع الجمل مبنية حصريًا من قائمة المفردات الرسمية لـ USCIS.',
  'listenAndWrite': 'استمع إلى الجملة واكتب ما تسمعه.',
  'playSentence': 'شغّل الجملة',
  'typeWhatYouHear': 'اكتب ما تسمعه',
  'checkAnswer': 'تحقق من الإجابة',

  // N-400 interview practice
  'n400Title': 'تدريب على مقابلة N-400',
  'n400Short': 'مقابلة N-400',
  'whyOfficerAsks': 'لماذا يسأل الموظف هذا السؤال',
  'hearQuestion': 'استمع إلى السؤال',
  'allParts': 'كل الأقسام',
  'practiceAnswering':
      'أجب بصوت عالٍ بمعلوماتك الحقيقية، كما في المقابلة.',
  'previousQuestion': 'السابق',

  // Explanations
  'whyThisAnswer': 'لماذا هذه هي الإجابة',

  // Listen mode
  'listenTitle': 'وضع الاستماع',

  // Daily plan + reminders
  'studyPlan': 'خطة الدراسة',
  'processGuide': 'دليل العملية',
  'dailyGoalLabel': 'الهدف اليومي',
  'questionsPerDay': '{0} سؤالًا يوميًا',
  'dailyReminder': 'تذكير يومي',
  'reminderSubtitle': 'إشعار محلي واحد يوميًا. لا يغادر أي شيء هاتفك.',
  'reminderOff': 'متوقف',
  'reminderDenied':
      'الإشعارات متوقفة لهذا التطبيق. فعّلها من إعدادات النظام لتصلك التذكيرات.',
  'reminderTitle': 'حان وقت تدريب التربية المدنية',
  'reminderBody': 'ادرس {0} سؤالًا اليوم للحفاظ على سلسلة أيامك.',

  // Spoken mock interview
  'spokenInterview': 'مقابلة شفهية',
  'spokenIntro':
      'أقرب تدريب إلى المقابلة الحقيقية: يقرأ التطبيق كل سؤال بصوت عالٍ، وتجيب أنت بصوتك، ثم تسمع الأجوبة الرسمية وتقيّم نفسك بصراحة.',
  'yourTurn': 'دورك - أجب بصوت عالٍ',
  'hearOfficialAnswers': 'استمع إلى الأجوبة الرسمية',
  'question': 'سؤال',
  'listenIntro':
      'تدريب بدون استخدام اليدين: كل سؤال وأجوبته الرسمية تُقرأ بصوت عالٍ واحدًا تلو الآخر. المقابلة الحقيقية شفهية، لذا تدريب أذنك مهم.',
  'playAll': 'تشغيل كل الأسئلة',
  'speechSpeed': 'السرعة',
  'listenFinished': 'أنهيت البنك كاملًا. أحسنت!',

  // Misc
  'pressBackAgainToExit': 'اضغط رجوع مرة أخرى للخروج',
  'notNow': 'ليس الآن',
  'storeUnavailable': 'المتجر غير متاح. تحقق من اتصالك وحاول مرة أخرى.',
  'purchaseNotCompleted': 'لم يكتمل الشراء.',
  'proActive': 'Pro مفعّل',
  'restoreNoneFound': 'لم يتم العثور على مشتريات لاستعادتها.',
  'proWelcomeTitle': 'عرض ترحيبي: خصم 40٪',
  'proHeadline': 'احضر مقابلتك وأنت مستعد مع Pro',
  'proWelcomeBody': 'خصم لمرة واحدة خاص بك. وصول Pro مدى الحياة بأقل سعر لدينا.',
  'proFeatureMocks': 'اختبارات تجريبية غير محدودة',
  'proFeatureDrills': 'تدريبات على نقاط ضعفك',
  'proFeatureReadAloud': 'وضع القراءة بصوت عالٍ',
  'proFeatureChallenge': 'مستوى التحدي الصعب',
  'proFeatureOffline': 'يعمل دون اتصال بالكامل',
  'proFeatureRemoveAds': 'إزالة كل الإعلانات',
  'rewardedMockTitle': 'اختبار تجريبي إضافي',
  'rewardedMockBody': 'شاهد إعلانًا قصيرًا لفتح اختبار تجريبي إضافي واحد، أو اشترك في برو لاختبارات تجريبية غير محدودة.',
  'rewardedWatch': 'شاهد إعلانًا',
  'rewardedGoPro': 'احصل على برو',
  'rewardedUnavailable': 'لا يتوفر إعلان الآن. حاول بعد قليل.',
  'proLifetime': 'مدى الحياة',
  'proYearly': 'سنوي',
  'pass1Week': 'تصريح أسبوع واحد',
  'pass1Month': 'تصريح شهر واحد',
  'payOnceKeepForever': 'ادفع مرة واحدة واحتفظ به للأبد',
  'billedYearly': 'تُدفع مرة واحدة في السنة',
  'proBestValue': 'أفضل قيمة',
  'passSectionLabel': 'تصاريح قصيرة المدى',
  'passDaysAccess': 'دفعة واحدة · {0} يوم من Pro',
  'proWelcomeOff': 'خصم 40٪',
  'continuePurchase': 'متابعة',
  'restorePurchases': 'استعادة المشتريات',
  'purchaseLegal': 'يُخصم الدفع من حساب متجرك. الخطة السنوية اشتراك يتجدد تلقائيًا حتى تلغيه من حساب متجرك. التصاريح وخطة مدى الحياة مشتريات لمرة واحدة لا تتجدد.',
  'proSection': 'Pro',
  'upgradeToPro': 'الترقية إلى Pro',
  'proPassUntil': 'Pro حتى {0}',
  'goalTitle': 'هدفك اليومي',
  'goalSubtitle': 'عادة يومية صغيرة تجتاز الاختبار.',
  'interviewDateTitle': 'تاريخ المقابلة (اختياري)',
  'interviewDateHint': 'سننظم خطتك وفقًا لهذا التاريخ.',
  'interviewCountdownTitle': 'العد التنازلي للمقابلة',
  'interviewInDays': 'متبقى {0} يوم على مقابلتك',
  'interviewToday': 'مقابلتك اليوم!',
  'interviewTomorrow': 'مقابلتك غدًا!',
  'interviewDateEmpty': 'غير محدد',
  'interviewClear': 'مسح التاريخ',
  'mockLimitTitle': 'استخدمت الاختبار التجريبي المجاني لهذا اليوم',
  'mockLimitBody': 'تتضمن النسخة المجانية اختبارًا تجريبيًا كاملًا واحدًا في اليوم. رقِّ إلى Pro للحصول على اختبارات غير محدودة.',
  'dailyQuestion': 'سؤال اليوم',
  'proLockTitle': 'ميزة Pro',
  'proLockBody': 'هذه الميزة جزء من Pro. رقِّ إلى Pro لفتحها.',
  'challengeMode': 'التحدي',
  'challengeRules': 'إجابة خاطئة واحدة أو انتهاء الوقت ينهي الجولة. 15 ثانية لكل سؤال. كم يمكنك أن تصمد؟',
  'challengeBest': 'أفضل سلسلة: {0}',
  'challengeOverTitle': 'انتهت الجولة',
  'challengeScore': 'أجبت على {0} بالتتابع',
  'challengeNewBest': 'سلسلة قياسية جديدة!',
  'playAgain': 'العب مرة أخرى',
  'updateAvailableTitle': 'تحديث متوفر',
  'updateAvailableBody': 'يتوفر إصدار جديد ({0}) مع تحسينات وإصلاحات. حدّث الآن للحصول على أفضل تجربة.',
  'updateNow': 'حدّث الآن',
  'updateLater': 'لاحقاً',
  'latestVersion': 'أنت تستخدم أحدث إصدار',
  'checkForUpdates': 'التحقق من التحديثات',
  'voiceGrading': 'تقييم صوتي',
  'voiceGradingSub': 'تحدث بإجابتك وسيقيّمها التطبيق (بالإنجليزية فقط)',
  'tapToSpeak': 'اضغط على الميكروفون وقل إجابتك',
  'listeningTapStop': 'يستمع... اضغط للإيقاف',
  'heardYou': 'سمعتك تقول: "{0}"',
  'verdictCorrect': 'صحيح!',
  'verdictClose': 'قريب - قارن مع الإجابات الرسمية',
  'verdictWrong': 'ليست الإجابة - قارن مع الإجابات الرسمية',
  'voiceUnavailable': 'التعرف على الكلام غير متوفر على هذا الجهاز - قيّم نفسك بنفسك',
  'voiceVariable': 'هذه الإجابة تتغير (حسب الولاية/الانتخابات)، لذا قيّم نفسك',
  'micPermission': 'يحتاج التقييم الصوتي إلى إذن الميكروفون',
  'n400FiledBeforeSub': 'طلب N-400 مقدم قبل 20 أكتوبر 2025',
  'n400FiledOnAfterSub': 'طلب N-400 مقدم في/بعد 20 أكتوبر 2025',
  'privacyOptionsFailed': 'تعذر فتح خيارات الخصوصية.',
  'freeOpenCount': '{0} من {1} سؤال مفتوح مجانًا',
  'rewardedUnlock10': 'شاهد فيديو وافتح 10 أسئلة إضافية',
  'rewardedUnlocked': 'تم. فُتحت 10 أسئلة إضافية.',
  'arabicExplanation': 'شرح بسيط بالعربية',
  'journeyTitle': 'طريقك إلى المقابلة',
  'journeyLearn': 'تعلّم مع شرح بالعربية',
  'journeySpeak': 'تكلّم في مقابلة تجريبية',
  'journeyReadWrite': 'تدريب القراءة والكتابة',
  'journeyPlan': 'خطة حتى تاريخ مقابلتك',
  'planIntro': 'اختر تاريخ مقابلتك. نقسّم الأسئلة على أيامك، ونضيف مراجعة أسئلتك الضعيفة، ونخبرك متى تأخذ مقابلة تجريبية.',
  'planPickDate': 'اختر تاريخ المقابلة',
  'planChangeDate': 'تعديل التاريخ',
  'planDeleteDate': 'حذف التاريخ',
  'planDeleteConfirm': 'هل تريد حذف تاريخ المقابلة؟ تقدّمك سيبقى كما هو.',
  'planDaysLeft': 'بقي {0} يوم على مقابلتك',
  'planToday': 'اليوم',
  'planLearnNew': 'تعلّم {0} أسئلة جديدة',
  'planReviewWeak': 'راجع {0} من أسئلتك الضعيفة',
  'planReadWrite': 'قراءة وكتابة: 10 دقائق',
  'planMockToday': 'خذ مقابلة تجريبية صوتية اليوم',
  'planMockIn': 'المقابلة التجريبية الصوتية التالية بعد {0} يوم',
  'planAllMastered': 'أتقنت كل الأسئلة. تابع مراجعة أسئلتك الضعيفة.',
  'planPerDay': 'حوالي {0} أسئلة في اليوم لتنتهي في الوقت',
};
