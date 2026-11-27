# Store metadata (fastlane supply / deliver layout)

Text metadata for a later metadata-only upload. Sources of truth live in
`store/`; these files are copies - regenerate them from `store/` if listings
change.

## Google Play (supply)

```
fastlane/metadata/android/en-US/
  title.txt              (29/30)   from store/title_en.txt
  short_description.txt  (78/80)   from store/short_en.txt
  full_description.txt   (3965/4000) from store/full_en.txt
  changelogs/3.txt       (387/500) from store/whats_new_en.txt  (matches live v1.0.1+3)
```

Images for a full upload (not included here; metadata-only):
- Phone screenshots: `store/frames/v3/play/en/frame_1..8.png` -> `images/phoneScreenshots/1.png..8.png`
- Feature graphic: `store/frames/v2/feature_graphic.png` -> `images/featureGraphic.png`

## Apple App Store (deliver)

```
fastlane/metadata/en-US/
  name.txt               (29/30)   from store/appstore/title_en.txt
  subtitle.txt           (26/30)   from store/appstore/subtitle_en.txt
  keywords.txt           (97/100)  from store/appstore/keywords_en.txt
  promotional_text.txt   (137/170) from store/appstore/promo_en.txt
  description.txt        (2123/4000) from store/appstore/description_en.txt
  release_notes.txt      (525/4000)  from store/appstore/whats_new_en.txt
```

Screenshots: `store/frames/v3/apple/en/frame_1..10.png` (1290x2796) map to
deliver's `fastlane/screenshots/en-US/`. Creative assets:
`store/frames/v3/creative_en.png` (universal 5244x2950).
Categories: primary Education, secondary Reference (store/appstore/categories.md).

## Locales

Only `en-US` is included: the app UI is English-only, and listings are
published only for UI-supported languages. Arabic listing text and frames
are ready in `store/` (Play `title_ar/short_ar/full_ar/whats_new_ar`,
App Store `store/appstore/*_ar.txt`, frames `store/frames/v3/*/ar/`,
feature graphic `store/frames/v2/feature_graphic_ar.png`) and move here as
`android/ar` + `metadata/ar-SA` once Arabic UI ships.
