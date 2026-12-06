# Store metadata (fastlane supply / deliver layout)

Text metadata for a later metadata-only upload. Sources of truth live in
`store/`; these files are copies - regenerate them from `store/` if listings
change.

## Google Play (supply) - 7 locales

`fastlane/metadata/android/<locale>/` with `title.txt`, `short_description.txt`,
`full_description.txt`, `changelogs/3.txt` (matches live v1.0.1+3).

| Dir | Language | Title (limit 30) |
|---|---|---|
| en-US | English | US Citizenship Test Prep 2027 (29) |
| ar | العربية (RTL) | اختبار الجنسية الأمريكية 2027 (29) |
| es-US | Español | Examen de Ciudadanía 2027 (25) |
| zh-CN | 中文（简体） | 美国入籍考试 2027 (11) |
| vi | Tiếng Việt | Thi Quốc Tịch Mỹ 2027 (21) |
| tl | Filipino | US Citizenship Test 2027 (24) |
| hi | हिन्दी | अमेरिकी नागरिकता परीक्षा 2027 (29) |

Images for a full upload (not included here; metadata-only):
- Phone screenshots: `store/frames/v3/play/<lang>/frame_*.png` -> `images/phoneScreenshots/`
- Feature graphic: `store/frames/v2/feature_graphic(_ar).png` -> `images/featureGraphic.png`

## Apple App Store (deliver) - 8 locales

`fastlane/metadata/<locale>/` with `name.txt`, `subtitle.txt`, `keywords.txt`,
`promotional_text.txt`, `description.txt`, `release_notes.txt`.

Locales: en-US, ar-SA, es-MX, zh-Hans, zh-Hant, vi, hi, ko.
**No Filipino**: the App Store has no Filipino/Tagalog locale (verified against
Apple's App Store localizations reference); TL users see the EN listing.

Screenshots: `store/frames/v3/apple/<lang>/frame_*.png` (1290x2796) map to
deliver's `fastlane/screenshots/<locale>/`. Creative assets:
`store/frames/v3/creative_<lang>.png` (universal 5244x2950).
Categories: primary Education, secondary Reference (store/appstore/categories.md).

## Rules applied (standing ASO instructions)

- 2027 in every store name; primary keyword in every title.
- Apple: zero repeated words between name / subtitle / keyword field
  (verified per locale); keyword field comma-separated without spaces.
- No "no ads"/"ad-free" claims anywhere; no banned superlatives.
- Play tags (EN, pick in Console): Test preparation, Education, Study guide,
  Language education, Books & reference, Personal assistant.
- Categories (Play): Education > Reference > Books & Reference.

iOS metadata: `fastlane/metadata/ios/<locale>/` is the canonical iOS source; top-level `fastlane/metadata/<locale>/` dirs are synced copies of it.
