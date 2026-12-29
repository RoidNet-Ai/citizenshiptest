# Competitor study — citizenshiptest (2026-12-17)

Sources checked 2026-12-17 (store listings / comparison pages):
- Citizenry / USCIS Civics Test App: 128 questions, mock interview;
  Pro monthly $9.99, weekly $9.99, annual $29.99. Repeated complaints:
  mock interview freezing / "doesn't work most of the time".
- US Citizenship Test (4.8, 1.9K ratings): 128 + 100 banks, flashcards,
  audiobook, reading/writing, N-400; IAP from $3.99 / 7 days.
  Complaints: screen turns off during study.
- USCIS official app (4.0): free, no IAP. Complaints: outdated content,
  wrong current officials, not updated to the 128 format, multiple-choice
  marked wrong, audio/speaker not working.
- USCIS Civic Test (small): 50 free questions, $2.99 one-time unlock.
  Requests: go back to previous question, retake quizzes, random order,
  explanations for correct answers.
- Civics 128: free Q1-25 + 65/20 set, $4.99 one-time, no ads/subscription.
- Citizen Now / US Citizenship Test 2026 Plus: both banks, state answers,
  speech checker; Premium $3.99/month or $19.99; complaints: speech
  checker marks right answers wrong.
- Others: weekly $2.99-$4.99, monthly $7.99-$9.99, yearly $24.99-$29.99,
  lifetime $14.99-$24.99.

## How this app beats each gap (evidence in code)
- Outdated / wrong officials: BOTH official banks (2025: 128, 2008: 100)
  with source URLs, variable-answer flags, officials page with live
  lookup links (Senate/House/governor), state capitals.
- No explanations / no random / no retake: every question has a plain
  explanation (128/128 and 100/100), SRS-ordered practice, exam resume,
  mistakes review, hardest questions, daily question, streaks.
- Audio broken: TTS read-aloud (listen mode), voice-graded spoken
  interview with tolerant answer matching (answer_matcher tests),
  reading + writing vocabulary drills.
- Mock freezing: offline bundled data, exam session persistence/resume,
  release-emulator smoke proof in CI.
- Language: 9 UI languages (en/ar/es/zh/zh-Hant/vi/tl/hi/ko) + official
  USCIS translations for the 2008 bank; most rivals are EN/ES only.
- Extra content rivals lack together: N-400 practice, guide, plan to
  interview date, 65/20 mode, 32 original supplemental questions,
  flashcards, challenge tier, stats.
- Free value: 35% of EACH section open (2025 bank: 44 of 128 official
  questions) + 1 full free mock + rewarded video opens 10 more questions
  or 1 more mock. Bigger and clearer than Q1-25-only free tiers.
- Price position: keep lifetime at/below the $14.99-$24.99 rival band and
  passes below $9.99/month rivals; final prices are set in the stores /
  RevenueCat and shown from the store offering only (no hard-coded price
  in the app). Discount (welcome) lifetime is shown on first paywall
  close with its real store price.

## Update 2026-12-29 (Apple 4.3(a) differentiation, 1.1.0)
Apple rejected 1.0 (3) as similar to other civics apps. Gaps rivals still
leave, and what 1.1.0 adds with evidence in code:
- Explanations only in English (or none): now an original simple Arabic
  explanation with memory tips for all 260 questions, visible in Study,
  Practice, Flashcards, Daily Question and exam review
  (assets/data/*.json explanationAr, lib/core/widgets/explanation_block.dart,
  bank_test counts 260).
- Mock interview freezing / speech checker marking right answers wrong:
  offline bundled content, tolerant answer matching with self-grade
  fallback, exam session resume (spoken_interview_page.dart).
- Reading/writing as an afterthought: 60 + 60 sentences built only from
  official USCIS vocabulary, enforced by vocab_test.
- No plan tied to the real date: personal plan from interview date with
  per-day load, weak review and mock cadence (plan_page.dart).
- Generic question-list home: 4-step interview path card with own
  navy/cream/brick/gold identity (home_page.dart _journeyCard).
Note: rival complaint summary above is from the 2026-12-17 listing study
in this file; no new review quotes were collected for this update.
