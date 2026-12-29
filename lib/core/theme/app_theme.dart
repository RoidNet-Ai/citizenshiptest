import 'package:material_ui/material_ui.dart';

/// Brand + semantic colors. Accent/success/warning/seed come in light and
/// dark variants so every text/background pair meets WCAG AA (4.5:1 for
/// body text, 3:1 for large text) in BOTH themes - verified by
/// test/contrast_audit_test.dart, which hard-fails on any regression.
class AppColors {
  // Brand constants (used on known dark backgrounds or as gradients).
  static const Color seed = Color(0xFF1F3A6E); // navy
  static const Color navy = Color(0xFF14264A);
  static const Color cream = Color(0xFFF8F5EE);
  static const Color brick = Color(0xFFB3422F);
  static const Color star = Color(0xFFD4A94A); // small gold star
  static const Color nightSurface = Color(0xFF101A2E);
  static const Color nightText = Color(0xFFF3EEDF);

  // Light-theme semantic colors (on ~#F9F9FF surfaces).
  static const Color accentLight = Color(0xFFA63A28); // brick, darkened for AA text
  static const Color successLight = Color(0xFF146C36); // 6.0:1
  static const Color warningLight = Color(0xFF8F5600); // 5.5:1
  static const Color seedLight = Color(0xFF1F3A6E); // navy

  // Dark-theme semantic colors (on ~#111318 surfaces).
  static const Color accentDark = Color(0xFFFF8FA0); // 8.7:1 on dark surface
  static const Color successDark = Color(0xFF4CC97B); // 9.0:1
  static const Color warningDark = Color(0xFFF0B44C); // 9.7:1
  static const Color seedDark = Color(0xFF8FB4F0); // 9.0:1

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color accentOf(BuildContext context) =>
      _isDark(context) ? accentDark : accentLight;
  static Color successOf(BuildContext context) =>
      _isDark(context) ? successDark : successLight;
  static Color warningOf(BuildContext context) =>
      _isDark(context) ? warningDark : warningLight;
  static Color seedOf(BuildContext context) =>
      _isDark(context) ? seedDark : seedLight;
}

class AppTheme {
  static ThemeData build(Brightness brightness, {String languageCode = 'en'}) {
    final dark = brightness == Brightness.dark;
    var scheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
    );
    scheme = dark
        ? scheme.copyWith(
            surface: AppColors.nightSurface,
            onSurface: AppColors.nightText,
          )
        : scheme.copyWith(
            surface: AppColors.cream,
            primary: AppColors.seed,
            onPrimary: Colors.white,
            secondary: AppColors.brick,
            onSecondary: Colors.white,
          );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    // Per-style fallbacks must name the script fonts too: a style's own
    // fontFamilyFallback replaces the theme-level list, and Latin families
    // alone leave Arabic/Devanagari/CJK as boxes in headless captures.
    // Script subsets shipped in pubspec (assets/fonts/subset) so zh, zh-Hant,
    // ko and hi strings draw real glyphs on every device instead of relying
    // on system fallback. Traditional Chinese puts TC before SC so shared
    // code points use traditional forms; every other locale puts SC first.
    // Keep each fallback list on ONE line: the glyph-coverage guard reads
    // family names from the fontFamilyFallback line.
    final fallback = languageCode == 'zh-Hant'
        ? const ['Almarai', 'NotoSans', 'NotoSansTC', 'NotoSansSC', 'NotoSansKR', 'NotoSansDevanagari', 'NotoSansSymbols2']
        : const ['Almarai', 'NotoSans', 'NotoSansSC', 'NotoSansTC', 'NotoSansKR', 'NotoSansDevanagari', 'NotoSansSymbols2'];
    final body = base.textTheme.apply(
      fontFamily: 'SourceSans3',
      fontFamilyFallback: fallback,
    );
    TextStyle? serif(TextStyle? s) => s?.copyWith(
      fontFamily: 'SourceSerif4',
      fontFamilyFallback: const ['SourceSans3', ...fallback],
      fontWeight: FontWeight.w700,
    );
    final text = body.copyWith(
      displayLarge: serif(body.displayLarge),
      displayMedium: serif(body.displayMedium),
      displaySmall: serif(body.displaySmall),
      headlineLarge: serif(body.headlineLarge),
      headlineMedium: serif(body.headlineMedium),
      headlineSmall: serif(body.headlineSmall),
      titleLarge: serif(body.titleLarge),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'SourceSans3',
      textTheme: text,
      primaryTextTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      colorScheme: scheme,
      // Script fallbacks for the 9-language UI, shipped as subsets.
      fontFamilyFallback: languageCode == 'zh-Hant' ? const ['Almarai', 'NotoSans', 'NotoSansTC', 'NotoSansSC', 'NotoSansKR', 'NotoSansDevanagari', 'NotoSansSymbols2'] : const ['Almarai', 'NotoSans', 'NotoSansSC', 'NotoSansTC', 'NotoSansKR', 'NotoSansDevanagari', 'NotoSansSymbols2'],
      // Solid cards with a visible border: alpha-blended fills read as
      // washed-out and sink secondary text below AA.
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: dark ? scheme.surfaceContainerHigh : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outline),
        ),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: scheme.outline),
        // Name the family: a null fontFamily falls back to the platform
        // default on devices, but renders as boxes in headless tests.
        labelStyle: TextStyle(
          fontFamily: 'Almarai',
          fontFamilyFallback: fallback,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        backgroundColor: dark ? scheme.surfaceContainerHigh : scheme.surface,
      ),
      appBarTheme: const AppBarTheme(centerTitle: false),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
