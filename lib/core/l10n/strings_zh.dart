/// Simplified Chinese strings. Keys must match stringsEn.
/// USCIS、N-400、65/20 等官方术语保留英文。
const stringsZh = <String, String>{
  'appName': '美国入籍考试 2027',

  // Onboarding
  'welcomeTitle': '通过美国公民入籍考试',
  'welcomeBody': 'USCIS 官方公民考试全部题目、真实考试规则，以及为面谈口试打造的备考工具。',
  'filingDateTitle': '您何时提交（或将要提交）N-400 表格？',
  'filedBefore': '2025 年 10 月 20 日之前',
  'filedOnAfter': '2025 年 10 月 20 日当天或之后',
  'whichTest2025': '您将参加 2025 年版考试：从 128 题中口头提问 20 题，答对 12 题即可通过。',
  'whichTest2008': '您将参加 2008 年版考试：从 100 题中口头提问 10 题，答对 6 题即可通过。',
  'notSureYet': '不确定 / 尚未提交',
  'notSureNote': '大多数新申请人参加 2025 年版考试。您可以随时在"设置"中更改。',
  'seniorTitle': '您是否年满 65 岁，且已是 20 年以上的永久居民？',
  'seniorNote': '您可以学习仅 20 题的精简清单，并用您选择的语言参加考试。',
  'stateTitle': '您居住在哪个州或领地？',
  'stateNote': '用于与您居住地相关的答案，例如您州的首府。之后可以随时更改。',
  'disclaimerTitle': '须知',
  'disclaimerBody':
      '本应用不隶属于 USCIS 或任何政府机构。'
      '所有题目和答案均为 USCIS 官方学习材料，属于公开信息。'
      '部分答案会在选举或任命后发生变化——请务必在面谈时确认现任官员。'
      '应用会告诉您在哪里查询。',
  'agreeContinue': '我已了解 - 继续',
  'getStarted': '开始使用',
  'next': '下一步',
  'back': '返回',
  'skip': '暂时跳过',

  // Navigation
  'navHome': '首页',
  'navStudy': '学习',
  'navExam': '考试',
  'navStats': '进度',
  'navSettings': '设置',

  // Home
  'readiness': '准备程度',
  'masteredOf': '已掌握',
  'continueStudying': '继续学习',
  'practice': '练习',
  'flashcards': '抽认卡',
  'mockExam': '模拟考试',
  'mistakes': '错题',
  'bookmarks': '已收藏',
  'listenMode': '听力',
  'categories': '分类',
  'dayStreak': '连续天数',
  'examsTaken': '已完成考试',
  'passRate': '通过率',
  'quickActions': '快捷操作',
  'answersThatChange': '会变化的答案',
  'answersThatChangeSub': '官员、参议员、您的州长——面谈前请核实',

  // Study
  'studyAll': '全部题目',
  'searchQuestions': '搜索题目',
  'officialAnswers': '官方答案',
  'tapToReveal': '点击查看答案',
  'starredOnly': '65/20 清单',
  'variableAnswer': '此答案因您而异或会随时间变化',

  // Practice
  'practiceTitle': '练习',
  'correct': '正确！',
  'notQuite': '不太对',
  'acceptableAnswers': 'USCIS 接受以下答案：',
  'nextQuestion': '下一题',
  'finish': '完成',
  'sessionComplete': '本次练习完成',
  'youAnswered': '您回答了',

  // Flashcards
  'knewIt': '我会',
  'didntKnow': '我不会',
  'tapToFlip': '点击卡片查看答案',
  'deckFinished': '本组卡片已完成',
  'restartDeck': '重新开始',

  // Exam
  'examTitle': '模拟考试',
  'examHowItWorks': '与真实面谈完全一致',
  'examRules2025': '考官最多提问 {0} 题。答对 {1} 题通过，答错 {2} 题不通过。一旦通过或不通过，面谈立即结束。',
  'examRules2008': '考官最多提问 10 题。答对 6 题即可通过。',
  'examRules6520': '将从您专属的 20 题清单中最多提问 10 题。答对 6 题即可通过。',
  'startExam': '开始考试',
  'readAloud': '朗读',
  'showAnswers': '查看官方答案',
  'iAnsweredCorrectly': '我答对了',
  'iWasWrong': '我答错了',
  'youPassed': '通过了！',
  'youFailed': '这次没有通过',
  'passMessage': '今天的真实公民考试您就能通过。请保持势头，直到面谈那天。',
  'failMessage': '真实考试也会在这里结束。复习错题再试一次——您离目标更近了。',
  'examStoppedEarly': '面谈提前结束，与真实情况完全相同。',
  'tryAgain': '再试一次',
  'reviewMistakes': '复习错题',

  // Mistakes
  'mistakesTitle': '待复习的错题',
  'noMistakes': '当前没有错题。做得很好。',
  'clearWhenMastered': '一道题答对两次后，就会从此列表中移除。',

  // Stats
  'statsTitle': '您的进度',
  'byCategory': '按分类',
  'examHistory': '考试记录',
  'noExamsYet': '还没有模拟考试。请到"考试"标签页开始一次。',
  'accuracy': '正确率',
  'questionsSeen': '已见题目',
  'passed': '通过',
  'failed': '未通过',

  // Officials page
  'officialsTitle': '会变化的答案',
  'officialsIntro': 'USCIS 会问您面谈当天在任的官员。这些人选在选举和任命后会变化。面谈前请务必核实：',
  'federalNow': '联邦官员（USCIS 更新页面，2025 年 9 月）',
  'president': '总统',
  'vicePresident': '副总统',
  'speaker': '众议院议长',
  'chiefJustice': '首席大法官',
  'inYourState': '您所在的州',
  'stateCapital': '州首府',
  'yourSenators': '您州的联邦参议员',
  'yourRepresentative': '您的联邦众议员',
  'yourGovernor': '您州的州长',
  'checkAt': '查询网址',
  'chooseStateFirst': '请先在"设置"中选择您的州，这里会显示本地答案。',
  'dcNote': '华盛顿特区没有联邦参议员，也没有有投票权的众议员。',
  'territoryNote': '领地没有联邦参议员；部分领地有一位无投票权的代表。',
  'officialUpdates': 'USCIS：查看考试更新',

  // Settings
  'appLanguage': '应用语言',
  'settingsTitle': '设置',
  'testSection': '您的考试',
  'testVersion': '考试版本',
  'test2025': '2025 年版考试（128 题）',
  'test2008': '2008 年版考试（100 题）',
  'mode6520label': '65/20 精简清单',
  'mode6520sub': '只学习 20 道星标题',
  'stateOfResidence': '所在州 / 领地',
  'displaySection': '显示',
  'themeLabel': '主题',
  'themeSystem': '跟随系统',
  'themeLight': '浅色',
  'themeDark': '深色',
  'textSize': '文字大小',
  'speechRate': '朗读速度',
  'dataSection': '您的数据',
  'resetProgress': '清除全部进度',
  'resetConfirm': '这将清除本设备上的统计数据、收藏题目和考试记录。继续吗？',
  'cancel': '取消',
  'reset': '清除',
  'aboutSection': '关于',
  'shareApp': '分享此应用',
  'rateApp': '为此应用评分',
  'feedback': '发送反馈',
  'privacyPolicy': '隐私政策',
  'adsPrivacyOptions': '广告隐私选项',
  'termsOfUse': '使用条款',
  'disclaimerEntry': '法律声明与来源',
  'version': '版本',
  'shareText': '在准备美国公民入籍考试吗？这款应用包含 USCIS 全部官方题目和真实考试规则：',
  'feedbackSubject': '美国入籍考试 - 用户反馈',
  'sourcesBody':
      '题目和答案：USCIS 官方公民学习材料（根据 uscis.gov 网站政策属于公开信息）。'
      '本应用不隶属于 USCIS、DHS 或任何政府机构，也未获得其认可或关联。'
      '应用未使用任何 USCIS 的图片、标志或印章。会变化的答案请务必在面谈时确认。',

  // Splash
  'loading': '正在准备您的题目...',
  'ready': '就绪',

  // Reading test
  'readingTest': '阅读考试',
  'readingIntro':
      '在真实面谈中，考官会在平板电脑上显示一个句子，请您大声朗读。3 个句子中必须读对 1 个。这里的练习句全部只用 USCIS 官方词汇表编写。',
  'readThisSentence': '请大声朗读这个句子，然后如实自评：',
  'iReadIt': '我读对了',
  'needsPractice': '需要练习',

  // Writing test
  'writingTest': '写作考试',
  'writingIntro':
      '在真实面谈中，考官朗读一个句子，请您在平板电脑上写出来。3 个句子中必须写对 1 个。请听每个句子并写出您听到的内容。所有句子只用 USCIS 官方词汇表。',
  'listenAndWrite': '听句子，写出您听到的内容。',
  'playSentence': '播放句子',
  'typeWhatYouHear': '输入您听到的内容',
  'checkAnswer': '检查答案',

  // N-400 interview practice
  'n400Title': 'N-400 面谈练习',
  'n400Short': 'N-400 面谈',
  'whyOfficerAsks': '考官为什么问这个问题',
  'hearQuestion': '收听题目',
  'allParts': '所有部分',
  'practiceAnswering': '像在面谈中一样，用您的真实信息大声回答。',
  'previousQuestion': '上一题',

  // Explanations
  'whyThisAnswer': '为什么这是正确答案',

  // Listen mode
  'listenTitle': '听力模式',

  // Daily plan + reminders
  'studyPlan': '学习计划',
  'dailyGoalLabel': '每日目标',
  'questionsPerDay': '每天 {0} 题',
  'dailyReminder': '每日提醒',
  'reminderSubtitle': '每天一条本地通知。任何数据都不会离开您的手机。',
  'reminderOff': '关闭',
  'reminderDenied': '此应用的通知已关闭。请在系统设置中开启以接收提醒。',
  'reminderTitle': '该练习公民考试题了',
  'reminderBody': '今天学习 {0} 题，保持连续记录。',

  // Spoken mock interview
  'spokenInterview': '口语面谈',
  'spokenIntro': '最接近真实情况的练习：应用朗读每个问题，您用语音回答，然后收听官方答案并如实自评。',
  'yourTurn': '轮到您了——请大声回答',
  'hearOfficialAnswers': '收听官方答案',
  'question': '问题',
  'listenIntro': '免提练习：每道题及其官方答案依次朗读。真实面谈是口语进行的，因此训练听力很重要。',
  'playAll': '播放全部题目',
  'speechSpeed': '语速',
  'listenFinished': '已完成全部题库。做得好！',

  // Misc
  'pressBackAgainToExit': '再按一次返回退出',
  'notNow': '暂不',
  'storeUnavailable': '商店不可用。请检查网络后重试。',
  'purchaseNotCompleted': '购买未完成。',
  'proActive': 'Pro 已激活',
  'restoreNoneFound': '未找到可恢复的购买记录。',
  'proWelcomeTitle': '欢迎优惠：六折',
  'proHeadline': '用 Pro 通过入籍面试',
  'proWelcomeBody': '专为您准备的一次性折扣，以最低价格获得终身 Pro 权限。',
  'proFeatureMocks': '无限次模拟考试',
  'proFeatureDrills': '薄弱环节强化练习',
  'proFeatureReadAloud': '朗读模式',
  'proFeatureChallenge': '高难度挑战模式',
  'proFeatureOffline': '完全离线可用',
  'proFeatureRemoveAds': '移除广告',
  'proLifetime': '终身版',
  'proYearly': '年度版',
  'pass1Week': '一周通行证',
  'pass1Month': '一个月通行证',
  'payOnceKeepForever': '一次购买，终身使用',
  'billedYearly': '每年收费一次',
  'proBestValue': '最超值',
  'passSectionLabel': '短期通行证',
  'passDaysAccess': '一次性付款 · {0} 天 Pro 权限',
  'proWelcomeOff': '六折',
  'continuePurchase': '继续',
  'restorePurchases': '恢复购买',
  'purchaseLegal': '费用将从您的商店账户扣除。通行证为一次性购买，不会自动续订。',
  'proSection': 'Pro',
  'upgradeToPro': '升级到 Pro',
  'proPassUntil': 'Pro 有效期至 {0}',
  'goalTitle': '您的每日目标',
  'goalSubtitle': '每天坚持一点点，就能通过考试。',
  'interviewDateTitle': '面试日期（可选）',
  'interviewDateHint': '我们将根据此日期安排您的学习计划。',
  'mockLimitTitle': '今日免费模拟考已用完',
  'mockLimitBody': '免费版每天包含一次完整模拟考试。升级 Pro 可无限次模拟。',
};
