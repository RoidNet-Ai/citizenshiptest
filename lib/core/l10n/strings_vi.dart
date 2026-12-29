/// Vietnamese strings. Keys must match stringsEn.
/// Giữ nguyên các thuật ngữ chính thức: USCIS, N-400, 65/20.
const stringsVi = <String, String>{
  'appName': 'Thi Quốc Tịch Mỹ 2027',

  // Onboarding
  'welcomeTitle': 'Đậu kỳ thi quốc tịch Mỹ',
  'welcomeBody':
      'Toàn bộ câu hỏi công dân chính thức của USCIS, luật thi thật, và công cụ luyện tập cho buổi phỏng vấn vấn đáp.',
  'filingDateTitle': 'Bạn đã (hoặc sẽ) nộp Mẫu N-400 khi nào?',
  'filedBefore': 'Trước ngày 20 tháng 10, 2025',
  'filedOnAfter': 'Từ ngày 20 tháng 10, 2025',
  'whichTest2025':
      'Bạn sẽ thi bài thi 2025: trả lời miệng 20 câu trong ngân hàng 128 câu, đúng 12 câu là đậu.',
  'whichTest2008':
      'Bạn sẽ thi bài thi 2008: trả lời miệng 10 câu trong ngân hàng 100 câu, đúng 6 câu là đậu.',
  'notSureYet': 'Chưa chắc / chưa nộp đơn',
  'notSureNote':
      'Đa số người nộp đơn mới sẽ thi bài thi 2025. Bạn có thể đổi bất cứ lúc nào trong Cài đặt.',
  'seniorTitle': 'Bạn từ 65 tuổi trở lên và là thường trú nhân trên 20 năm?',
  'seniorNote':
      'Bạn có thể học danh sách rút gọn 20 câu và thi bằng ngôn ngữ bạn chọn.',
  'stateTitle': 'Bạn sống ở tiểu bang hoặc lãnh thổ nào?',
  'stateNote':
      'Dùng cho các câu trả lời phụ thuộc nơi bạn sống, như thủ phủ tiểu bang. Bạn có thể đổi lại sau.',
  'disclaimerTitle': 'Điều cần biết',
  'disclaimerBody':
      'Ứng dụng này không liên kết với USCIS hay bất kỳ cơ quan chính phủ nào. '
      'Mọi câu hỏi và câu trả lời là tài liệu học chính thức của USCIS, thuộc thông tin công khai. '
      'Một số câu trả lời thay đổi sau bầu cử hoặc bổ nhiệm - hãy luôn xác nhận các viên chức đương nhiệm trong buổi phỏng vấn của bạn. '
      'Ứng dụng sẽ chỉ cho bạn nơi kiểm tra.',
  'agreeContinue': 'Tôi hiểu - tiếp tục',
  'getStarted': 'Bắt đầu',
  'next': 'Tiếp',
  'back': 'Quay lại',
  'skip': 'Bỏ qua',

  // Navigation
  'navHome': 'Trang chủ',
  'navStudy': 'Học',
  'navExam': 'Thi thử',
  'navStats': 'Tiến độ',
  'navSettings': 'Cài đặt',

  // Home
  'readiness': 'Mức sẵn sàng',
  'masteredOf': 'đã thuộc',
  'continueStudying': 'Tiếp tục học',
  'practice': 'Luyện tập',
  'flashcards': 'Thẻ ghi nhớ',
  'mockExam': 'Thi thử',
  'mistakes': 'Câu sai',
  'bookmarks': 'Đã lưu',
  'listenMode': 'Nghe',
  'categories': 'Chủ đề',
  'dayStreak': 'ngày liên tiếp',
  'examsTaken': 'bài thi đã làm',
  'passRate': 'tỷ lệ đậu',
  'rulesShort': 'Bài thi {0} · đúng {1}/{2} là đậu',
  'quickActions': 'Lối tắt',
  'answersThatChange': 'Câu trả lời hay thay đổi',
  'answersThatChangeSub':
      'Viên chức, thượng nghị sĩ, thống đốc - kiểm tra trước phỏng vấn',

  // Study
  'studyAll': 'Tất cả câu hỏi',
  'searchQuestions': 'Tìm câu hỏi',
  'officialAnswers': 'Đáp án chính thức',
  'officialTranslation': 'Bản dịch chính thức của USCIS',
  'myAnswer': 'Đáp án của tôi',
  'chooseYourAnswer': 'Chạm vào một đáp án để chọn nó - nó hiển thị trước và phần phỏng vấn đọc nó trước.',
  'tapToReveal': 'Chạm để xem đáp án',
  'starredOnly': 'Danh sách 65/20',
  'variableAnswer': 'Câu trả lời này tùy thuộc vào bạn hoặc thay đổi theo thời gian',

  // Practice
  'practiceTitle': 'Luyện tập',
  'correct': 'Chính xác!',
  'rightLabel': 'đúng',
  'wrongLabel': 'sai',
  'notQuite': 'Chưa đúng',
  'acceptableAnswers': 'USCIS chấp nhận các đáp án sau:',
  'nextQuestion': 'Câu tiếp theo',
  'finish': 'Hoàn thành',
  'sessionComplete': 'Hoàn thành buổi luyện',
  'youAnswered': 'Bạn đã trả lời',

  // Flashcards
  'knewIt': 'Tôi biết',
  'didntKnow': 'Tôi không biết',
  'tapToFlip': 'Chạm vào thẻ để xem đáp án',
  'deckFinished': 'Đã hết thẻ',
  'restartDeck': 'Bắt đầu lại',

  // Exam
  'examTitle': 'Thi thử',
  'examHowItWorks': 'Giống hệt buổi phỏng vấn thật',
  'examRules2025':
      'Viên chức hỏi tối đa {0} câu. Đúng {1} câu là đậu, sai {2} câu là rớt. Buổi phỏng vấn dừng ngay khi bạn đậu hoặc rớt.',
  'examRules2008':
      'Viên chức hỏi tối đa 10 câu. Bạn đậu khi trả lời đúng 6 câu.',
  'examRules6520':
      'Bạn sẽ bị hỏi tối đa 10 câu trong danh sách đặc biệt 20 câu. Đúng 6 câu là đậu.',
  'startExam': 'Bắt đầu thi',
  'resumeExam': 'Tiếp tục bài thi thử',
  'resumeExamSub': 'Đã trả lời {0}/{1}',
  'bankShareLine': '{0} câu - {1}% ngân hàng câu hỏi',
  'readAloud': 'Đọc to',
  'saveQuestion': 'Lưu câu hỏi',
  'showAnswers': 'Xem đáp án chính thức',
  'iAnsweredCorrectly': 'Tôi trả lời đúng',
  'iWasWrong': 'Tôi trả lời sai',
  'youPassed': 'Bạn đậu rồi!',
  'youFailed': 'Chưa đậu lần này',
  'passMessage':
      'Hôm nay bạn đã có thể đậu bài thi công dân thật. Hãy giữ phong độ cho đến ngày phỏng vấn.',
  'failMessage':
      'Bài thi thật cũng dừng ở đây. Xem lại các câu sai và thử lại - bạn đang tiến gần hơn.',
  'examStoppedEarly': 'Buổi phỏng vấn kết thúc sớm, đúng như thật.',
  'tryAgain': 'Thử lại',
  'reviewMistakes': 'Xem lại câu sai',

  // Mistakes
  'mistakesTitle': 'Câu sai cần ôn',
  'noMistakes': 'Hiện không có câu sai. Làm tốt lắm.',
  'clearWhenMastered':
      'Một câu hỏi sẽ ra khỏi danh sách này khi bạn trả lời đúng hai lần.',

  // Stats
  'statsTitle': 'Tiến độ của bạn',
  'byCategory': 'Theo chủ đề',
  'examHistory': 'Lịch sử thi',
  'noExamsYet': 'Chưa có bài thi thử nào. Hãy làm một bài ở thẻ Thi thử.',
  'accuracy': 'Độ chính xác',
  'questionsSeen': 'Câu đã xem',
  'passed': 'ĐẬU',
  'failed': 'RỚT',

  // Officials page
  'officialsTitle': 'Câu trả lời hay thay đổi',
  'officialsIntro':
      'USCIS hỏi về các viên chức đương nhiệm vào ngày phỏng vấn của BẠN. Những người này thay đổi sau bầu cử và bổ nhiệm. Hãy luôn kiểm tra trước phỏng vấn:',
  'federalNow': 'Viên chức liên bang (trang cập nhật của USCIS, tháng 9/2025)',
  'president': 'Tổng thống',
  'vicePresident': 'Phó tổng thống',
  'speaker': 'Chủ tịch Hạ viện',
  'chiefJustice': 'Chánh án Tòa án Tối cao',
  'inYourState': 'Tại tiểu bang của bạn',
  'stateCapital': 'Thủ phủ tiểu bang',
  'yourSenators': 'Các thượng nghị sĩ của bạn',
  'yourRepresentative': 'Dân biểu của bạn',
  'yourGovernor': 'Thống đốc của bạn',
  'checkAt': 'Kiểm tra tại',
  'chooseStateFirst':
      'Chọn tiểu bang của bạn trong Cài đặt để xem câu trả lời địa phương tại đây.',
  'dcNote':
      'Washington, D.C. không có thượng nghị sĩ và không có dân biểu có quyền biểu quyết.',
  'territoryNote':
      'Các lãnh thổ không có thượng nghị sĩ; một số có đại biểu không có quyền biểu quyết.',
  'officialUpdates': 'USCIS: kiểm tra cập nhật bài thi',

  // Settings
  'appLanguage': 'Ngôn ngữ ứng dụng',
  'settingsTitle': 'Cài đặt',
  'testSection': 'Bài thi của bạn',
  'testVersion': 'Phiên bản bài thi',
  'test2025': 'Bài thi 2025 (128 câu)',
  'test2008': 'Bài thi 2008 (100 câu)',
  'mode6520label': 'Danh sách rút gọn 65/20',
  'mode6520sub': 'Chỉ học 20 câu đánh dấu sao',
  'stateOfResidence': 'Tiểu bang / lãnh thổ',
  'displaySection': 'Hiển thị',
  'themeLabel': 'Giao diện',
  'themeSystem': 'Theo hệ thống',
  'themeLight': 'Sáng',
  'themeDark': 'Tối',
  'textSize': 'Cỡ chữ',
  'speechRate': 'Tốc độ đọc',
  'voice': 'Giọng đọc',
  'hardestQuestions': 'Câu khó nhất',
  'missedTimes': 'Sai {0} lần',
  'voiceFemale': 'Nữ',
  'voiceMale': 'Nam',
  'dataSection': 'Dữ liệu của bạn',
  'resetProgress': 'Xóa toàn bộ tiến độ',
  'resetConfirm':
      'Thao tác này xóa thống kê, câu hỏi đã lưu và lịch sử thi trên thiết bị này. Tiếp tục?',
  'cancel': 'Hủy',
  'reset': 'Xóa',
  'aboutSection': 'Giới thiệu',
  'shareApp': 'Chia sẻ ứng dụng',
  'rateApp': 'Đánh giá ứng dụng',
  'feedback': 'Gửi góp ý',
  'privacyPolicy': 'Chính sách riêng tư',
  'adsPrivacyOptions': 'Tùy chọn riêng tư quảng cáo',
  'termsOfUse': 'Điều khoản sử dụng',
  'disclaimerEntry': 'Tuyên bố pháp lý & nguồn',
  'version': 'Phiên bản',
  'shareText':
      'Đang học thi quốc tịch Mỹ? Ứng dụng này có đầy đủ câu hỏi chính thức của USCIS với luật thi thật: ',
  'feedbackSubject': 'Thi Quốc Tịch Mỹ - góp ý',
  'sourcesBody':
      'Câu hỏi và câu trả lời: tài liệu học công dân chính thức của USCIS (thông tin công khai theo chính sách của trang uscis.gov). '
      'Ứng dụng này không liên kết, không được bảo trợ hay chứng thực bởi USCIS, DHS hay bất kỳ cơ quan chính phủ nào. '
      'Không sử dụng hình ảnh, logo hay con dấu của USCIS. Hãy luôn xác nhận các câu trả lời hay thay đổi trong buổi phỏng vấn.',

  // Splash
  'loading': 'Đang chuẩn bị câu hỏi...',
  'ready': 'Sẵn sàng',

  // Reading test
  'readingTest': 'Bài thi đọc',
  'readingIntro':
      'Trong buổi phỏng vấn thật, viên chức cho bạn xem một câu trên máy tính bảng và yêu cầu bạn đọc to. Bạn phải đọc đúng 1 trong 3 câu. Luyện với các câu chỉ dùng danh sách từ vựng chính thức của USCIS.',
  'readThisSentence': 'Đọc to câu này, rồi tự chấm điểm thật lòng:',
  'iReadIt': 'Tôi đọc đúng',
  'needsPractice': 'Cần luyện thêm',

  // Writing test
  'writingTest': 'Bài thi viết',
  'writingIntro':
      'Trong buổi phỏng vấn thật, viên chức đọc to một câu và yêu cầu bạn viết lại trên máy tính bảng. Bạn phải viết đúng 1 trong 3 câu. Nghe từng câu và gõ lại những gì bạn nghe. Mọi câu chỉ dùng danh sách từ vựng chính thức của USCIS.',
  'listenAndWrite': 'Nghe câu và viết lại những gì bạn nghe.',
  'playSentence': 'Phát câu',
  'typeWhatYouHear': 'Gõ những gì bạn nghe',
  'checkAnswer': 'Kiểm tra',

  // N-400 interview practice
  'n400Title': 'Luyện phỏng vấn N-400',
  'n400Short': 'Phỏng vấn N-400',
  'whyOfficerAsks': 'Vì sao viên chức hỏi câu này',
  'hearQuestion': 'Nghe câu hỏi',
  'allParts': 'Tất cả phần',
  'practiceAnswering':
      'Trả lời to bằng thông tin THẬT của bạn, như trong buổi phỏng vấn.',
  'previousQuestion': 'Câu trước',

  // Explanations
  'whyThisAnswer': 'Vì sao đây là đáp án đúng',

  // Listen mode
  'listenTitle': 'Chế độ nghe',

  // Daily plan + reminders
  'studyPlan': 'Kế hoạch học',
  'processGuide': 'Hướng dẫn quy trình',
  'dailyGoalLabel': 'Mục tiêu mỗi ngày',
  'questionsPerDay': '{0} câu mỗi ngày',
  'dailyReminder': 'Nhắc nhở hằng ngày',
  'reminderSubtitle':
      'Một thông báo cục bộ mỗi ngày. Không có gì rời khỏi điện thoại của bạn.',
  'reminderOff': 'Tắt',
  'reminderDenied':
      'Thông báo của ứng dụng đang tắt. Hãy bật trong cài đặt hệ thống để nhận nhắc nhở.',
  'reminderTitle': 'Đến giờ luyện thi công dân',
  'reminderBody': 'Học {0} câu hôm nay để giữ chuỗi ngày liên tiếp.',

  // Spoken mock interview
  'spokenInterview': 'Phỏng vấn nói',
  'spokenIntro':
      'Luyện tập gần với thực tế nhất: ứng dụng đọc to từng câu hỏi, bạn trả lời bằng giọng nói, rồi nghe đáp án chính thức và tự chấm điểm thật lòng.',
  'yourTurn': 'Đến lượt bạn - trả lời to',
  'hearOfficialAnswers': 'Nghe đáp án chính thức',
  'question': 'Câu hỏi',
  'listenIntro':
      'Luyện rảnh tay: từng câu hỏi và đáp án chính thức được đọc to lần lượt. Buổi phỏng vấn thật là vấn đáp, nên luyện tai rất quan trọng.',
  'playAll': 'Phát tất cả câu hỏi',
  'speechSpeed': 'Tốc độ',
  'listenFinished': 'Đã nghe hết ngân hàng câu hỏi. Làm tốt lắm!',

  // Misc
  'pressBackAgainToExit': 'Nhấn quay lại lần nữa để thoát',
  'notNow': 'Để sau',
  'storeUnavailable': 'Cửa hàng không khả dụng. Kiểm tra kết nối và thử lại.',
  'purchaseNotCompleted': 'Giao dịch mua chưa hoàn tất.',
  'proActive': 'Pro đang hoạt động',
  'restoreNoneFound': 'Không tìm thấy giao dịch mua nào để khôi phục.',
  'proWelcomeTitle': 'Ưu đãi chào mừng: giảm 40%',
  'proHeadline': 'Bước vào buổi phỏng vấn tự tin với Pro',
  'proWelcomeBody': 'Giảm giá một lần dành riêng cho bạn. Quyền Pro trọn đời với mức giá thấp nhất.',
  'proFeatureMocks': 'Thi thử không giới hạn',
  'proFeatureDrills': 'Luyện tập điểm yếu',
  'proFeatureReadAloud': 'Chế độ đọc to',
  'proFeatureChallenge': 'Cấp độ thử thách khó',
  'proFeatureOffline': 'Hoạt động hoàn toàn ngoại tuyến',
  'proFeatureRemoveAds': 'Gỡ toàn bộ quảng cáo',
  'rewardedMockTitle': 'Thêm một bài thi thử',
  'rewardedMockBody': 'Xem một quảng cáo ngắn để mở khóa thêm một bài thi thử, hoặc nâng cấp Pro để thi thử không giới hạn.',
  'rewardedWatch': 'Xem quảng cáo',
  'rewardedGoPro': 'Nâng cấp Pro',
  'rewardedUnavailable': 'Hiện chưa có quảng cáo. Hãy thử lại sau ít phút.',
  'proLifetime': 'Trọn đời',
  'proYearly': 'Hàng năm',
  'pass1Week': 'Thẻ 1 tuần',
  'pass1Month': 'Thẻ 1 tháng',
  'payOnceKeepForever': 'Trả một lần, dùng mãi mãi',
  'billedYearly': 'Thanh toán một lần mỗi năm',
  'proBestValue': 'Đáng giá nhất',
  'passSectionLabel': 'Thẻ ngắn hạn',
  'passDaysAccess': 'Thanh toán một lần · {0} ngày Pro',
  'proWelcomeOff': 'Giảm 40%',
  'continuePurchase': 'Tiếp tục',
  'restorePurchases': 'Khôi phục giao dịch mua',
  'purchaseLegal': 'Khoản thanh toán được trừ vào tài khoản cửa hàng của bạn. Gói hàng năm là gói đăng ký tự động gia hạn cho đến khi bạn hủy trong tài khoản cửa hàng. Thẻ và gói Trọn đời là giao dịch mua một lần, không gia hạn.',
  'proSection': 'Pro',
  'upgradeToPro': 'Nâng cấp lên Pro',
  'proPassUntil': 'Pro đến {0}',
  'goalTitle': 'Mục tiêu hàng ngày của bạn',
  'goalSubtitle': 'Thói quen nhỏ mỗi ngày giúp bạn đậu kỳ thi.',
  'interviewDateTitle': 'Ngày phỏng vấn (không bắt buộc)',
  'interviewDateHint': 'Chúng tôi sẽ sắp xếp kế hoạch theo ngày này.',
  'interviewCountdownTitle': 'Đếm ngược tới phỏng vấn',
  'interviewInDays': 'Còn {0} ngày tới ngày phỏng vấn',
  'interviewToday': 'Hôm nay là ngày phỏng vấn của bạn!',
  'interviewTomorrow': 'Ngày mai là ngày phỏng vấn của bạn!',
  'interviewDateEmpty': 'Chưa đặt',
  'interviewClear': 'Xóa ngày',
  'mockLimitTitle': 'Đã dùng bài thi thử miễn phí hôm nay',
  'mockLimitBody': 'Bản miễn phí gồm một bài thi thử đầy đủ mỗi ngày. Nâng cấp Pro để thi thử không giới hạn.',
  'dailyQuestion': 'Câu hỏi trong ngày',
  'proLockTitle': 'Tính năng Pro',
  'proLockBody': 'Tính năng này thuộc gói Pro. Nâng cấp lên Pro để mở khóa.',
  'challengeMode': 'Thử thách',
  'challengeRules': 'Sai một câu hoặc hết giờ là kết thúc lượt chơi. 15 giây mỗi câu. Bạn trụ được bao lâu?',
  'challengeBest': 'Chuỗi tốt nhất: {0}',
  'challengeOverTitle': 'Hết lượt',
  'challengeScore': 'Bạn đã trả lời đúng {0} câu liên tiếp',
  'challengeNewBest': 'Kỷ lục mới!',
  'playAgain': 'Chơi lại',
  'updateAvailableTitle': 'Có bản cập nhật',
  'updateAvailableBody': 'Phiên bản mới ({0}) đã có với các cải tiến và sửa lỗi. Cập nhật ngay để có trải nghiệm tốt nhất.',
  'updateNow': 'Cập nhật ngay',
  'updateLater': 'Để sau',
  'latestVersion': 'Bạn đang dùng phiên bản mới nhất',
  'checkForUpdates': 'Kiểm tra cập nhật',
  'voiceGrading': 'Chấm điểm bằng giọng nói',
  'voiceGradingSub': 'Nói câu trả lời và ứng dụng sẽ chấm điểm (chỉ tiếng Anh)',
  'tapToSpeak': 'Chạm vào micrô và nói câu trả lời của bạn',
  'listeningTapStop': 'Đang nghe… chạm để dừng',
  'heardYou': 'Tôi nghe được: "{0}"',
  'verdictCorrect': 'Chính xác!',
  'verdictClose': 'Gần đúng - hãy so sánh với đáp án chính thức',
  'verdictWrong': 'Chưa đúng - hãy so sánh với đáp án chính thức',
  'voiceUnavailable': 'Nhận dạng giọng nói không khả dụng trên thiết bị này - hãy tự chấm điểm',
  'voiceVariable': 'Câu trả lời này thay đổi (theo bang/bầu cử), hãy tự chấm điểm',
  'micPermission': 'Cần quyền truy cập micrô để chấm điểm bằng giọng nói',
  'n400FiledBeforeSub': 'N-400 nộp trước 20/10/2025',
  'n400FiledOnAfterSub': 'N-400 nộp vào/sau 20/10/2025',
  'privacyOptionsFailed': 'Không thể mở tùy chọn quyền riêng tư.',
  'freeOpenCount': '{0} trong {1} câu hỏi được mở miễn phí',
  'rewardedUnlock10': 'Xem video, mở thêm 10 câu hỏi',
  'rewardedUnlocked': 'Xong. Đã mở thêm 10 câu hỏi.',
  'arabicExplanation': 'Giải thích đơn giản bằng tiếng Ả Rập',
  'journeyTitle': 'Con đường đến buổi phỏng vấn',
  'journeyLearn': 'Học với giải thích tiếng Ả Rập',
  'journeySpeak': 'Nói trong phỏng vấn thử',
  'journeyReadWrite': 'Luyện đọc và viết',
  'journeyPlan': 'Kế hoạch đến ngày phỏng vấn',
  'planIntro': 'Chọn ngày phỏng vấn. Chúng tôi chia câu hỏi theo số ngày của bạn, thêm ôn câu yếu và cho biết khi nào nên phỏng vấn thử.',
  'planPickDate': 'Chọn ngày phỏng vấn',
  'planChangeDate': 'Đổi ngày',
  'planDeleteDate': 'Xóa ngày',
  'planDeleteConfirm': 'Xóa ngày phỏng vấn? Tiến trình của bạn vẫn còn.',
  'planDaysLeft': 'Còn {0} ngày đến buổi phỏng vấn',
  'planToday': 'Hôm nay',
  'planLearnNew': 'Học {0} câu hỏi mới',
  'planReviewWeak': 'Ôn {0} câu hỏi yếu',
  'planReadWrite': 'Đọc và viết: 10 phút',
  'planMockToday': 'Hôm nay hãy phỏng vấn thử bằng giọng nói',
  'planMockIn': 'Phỏng vấn thử tiếp theo sau {0} ngày',
  'planAllMastered': 'Bạn đã thuộc mọi câu hỏi. Hãy tiếp tục ôn câu yếu.',
  'planPerDay': 'Khoảng {0} câu mỗi ngày để xong đúng hạn',
};
