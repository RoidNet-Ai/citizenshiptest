import 'package:material_ui/material_ui.dart';

class AppColors {
  // Patriotic but restrained: deep navy primary, flag-red accent.
  static const Color seed = Color(0xFF1B3A6B);
  static const Color accent = Color(0xFFB22234);
  static const Color success = Color(0xFF1F8A4C);
  static const Color warning = Color(0xFFC77800);
  static const Color navy = Color(0xFF14264A);
}

class AppTheme {
  static ThemeData build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      appBarTheme: const AppBarTheme(centerTitle: false),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
