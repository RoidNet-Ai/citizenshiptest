# Citizenship Test Prep 2027

Flutter app (Android; iOS-ready code) to prepare for the U.S. naturalization civics test.

- Package id: `com.roidnet.citizenshiptest`
- Content: official USCIS civics banks, bundled as JSON - the 2025 test (128 questions, M-1778) and the 2008 test (100 questions), each with the 20-question 65/20 special bank flagged. USCIS study materials are public information per uscis.gov website policies; no USCIS images or logos are used. The app states it is not affiliated with USCIS.
- Which test applies: N-400 filed on/after Oct 20, 2025 → 2025 test (20 asked, 12 to pass, fail at 9 wrong); filed before → 2008 test (10 asked, 6 to pass). The app asks at onboarding and simulates the real rules, including the early stop.
- Answers that change (officials, senators, governors): federal officials come from the USCIS test-updates page with its date; state answers link out to senate.gov / house.gov / usa.gov. Capitals are bundled (stable).
- Modes: study (search, filters, bookmarks, read-aloud TTS), practice (multiple choice), flashcards (self-graded), mock exam (oral-style, self-graded, official pass/fail rules), mistakes queue, per-category stats, exam history, streaks.
- Firebase, ads and subscriptions are disabled hooks (`AppConfig` flags + `AdConfig`/`IAPConfig`); no third-party keys ship in this build.
- Build: GitHub Actions. `ci.yml` runs analyze + tests + debug-signed APK on push; `android_release.yml` (manual) builds a signed AAB/APK and can send the APK to Telegram. Release signing needs repo secrets `KEYSTORE_BASE64`, `KEYSTORE_STORE_PASSWORD`, `KEYSTORE_KEY_PASSWORD`, `KEYSTORE_KEY_ALIAS`; Telegram needs `TELEGRAM_API_ID`, `TELEGRAM_API_HASH`, `TELEGRAM_SESSION`, `TELEGRAM_CHAT_ID`; `FIREBASE_SA_JSON` is only needed once Firebase is enabled.

Versioning: `pubspec.yaml` 1.0.0+1 is a placeholder; `android_release.yml` sets version name/code from its manual workflow inputs at build time (internal builds have used vc3-vc6).
