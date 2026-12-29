# Store images v4 - citizenshiptest 1.1.0

Real screens captured in CI from the 1.1.0+11 UI (capture branch
store-images/capture-v4, run 52517391121; +12 is font-subset only, no
visible UI change). Brief order: home path, study with Arabic
explanation, spoken mock interview, reading, writing, plan to interview
date, mock exam result, flashcards with Arabic explanation, N-400
officer questions, officials/state answers. No price/free/discount
wording in frames or captured screens. Latin digits only.

Counts (259 store images):
- Apple, 8 locales (ar-SA, en-US, es-MX, hi, ko, vi, zh-Hans, zh-Hant):
  10 iPhone 1290x2796 + 10 iPad 2048x2732 + header 3840x1646 +
  search 3840x2560 per locale = 176
  Path: store/frames/v4/apple/<locale>/iphone|ipad/01..10.png,
  store/frames/v4/apple/<locale>/header.png, search.png
- Google Play, 9 locales (ar, en-US, es-US, fil, hi-IN, ko-KR, vi,
  zh-CN, zh-TW): 8 phone 1080x1920 + feature graphic 1024x500 per
  locale = 81, plus icon 512x512
  Path: store/frames/v4/play/<locale>/phone/01..08.png,
  store/frames/v4/play/<locale>/featureGraphic.png,
  store/frames/v4/play/icon-512.png
- Icon 1024x1024: store/frames/v4/icon-1024.png, also committed as
  assets/icon/icon.png with Android mipmap and iOS AppIcon sets.
  The final store build must include these launcher assets.

Icon: navy, cream open book, large gold star above the book, small
brick-red ribbon at the bottom. Distinct from sibling exam icons.
