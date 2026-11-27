import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:citizenship_test/core/theme/app_theme.dart';

double _lum(Color c) {
  double ch(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double ratio(Color a, Color b) {
  final l1 = _lum(a), l2 = _lum(b);
  final hi = math.max(l1, l2), lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

Color blend(Color fg, double alpha, Color bg) =>
    Color.alphaBlend(fg.withValues(alpha: alpha), bg);

void main() {
  test('every text/background pair meets WCAG AA in both themes', () {
    final failures = <String>[];
    for (final brightness in [Brightness.light, Brightness.dark]) {
      final theme = AppTheme.build(brightness);
      final s = theme.colorScheme;
      final card = theme.cardTheme.color!;
      final dark = brightness == Brightness.dark;
      final accent = dark ? AppColors.accentDark : AppColors.accentLight;
      final success = dark ? AppColors.successDark : AppColors.successLight;
      final warning = dark ? AppColors.warningDark : AppColors.warningLight;
      final seed = dark ? AppColors.seedDark : AppColors.seedLight;

      // body text pairs must reach 4.5:1
      final body = <String, double>{
        'onSurface/surface': ratio(s.onSurface, s.surface),
        'onSurface/card': ratio(s.onSurface, card),
        'onSurfaceVariant/surface': ratio(s.onSurfaceVariant, s.surface),
        'onSurfaceVariant/card': ratio(s.onSurfaceVariant, card),
        'accent/surface': ratio(accent, s.surface),
        'accent/card': ratio(accent, card),
        'accent/accentA10': ratio(accent, blend(accent, 0.10, s.surface)),
        dark ? 'accent/neutralPillDark' : 'accent/accentA12onCard': dark
            ? ratio(accent, s.surfaceContainerHighest)
            : ratio(accent, blend(accent, 0.12, card)),
        'success/surface': ratio(success, s.surface),
        'success/card': ratio(success, card),
        dark ? 'success/neutralPillDark' : 'success/successA12': dark
            ? ratio(success, s.surfaceContainerHighest)
            : ratio(success, blend(success, 0.12, s.surface)),
        'warning/surface': ratio(warning, s.surface),
        'warning/card': ratio(warning, card),
        'seed/surface': ratio(seed, s.surface),
        'seed/card': ratio(seed, card),
        'seed/seedA08': ratio(seed, blend(seed, 0.08, s.surface)),
        'onPrimary/primary': ratio(s.onPrimary, s.primary),
        'white/successButton': ratio(Colors.white, AppColors.successLight),
        'white70/navy': ratio(Colors.white70, AppColors.navy),
        'white60/navy': ratio(Colors.white60, AppColors.navy),
        'white/navyGradientEnd': ratio(Colors.white, AppColors.seed),
      };
      for (final e in body.entries) {
        if (e.value < 4.5) {
          failures.add(
            '$brightness ${e.key} = ${e.value.toStringAsFixed(2)} (< 4.5)',
          );
        }
      }
      // large text / icons: 3:1
      final large = <String, double>{
        'accentLarge/navy(splash star)': ratio(
          AppColors.accentDark,
          AppColors.navy,
        ),
        'outline/surface (borders)': ratio(s.outline, s.surface),
        'outline/card': ratio(s.outline, card),
      };
      for (final e in large.entries) {
        if (e.value < 3.0) {
          failures.add(
            '$brightness ${e.key} = ${e.value.toStringAsFixed(2)} (< 3.0)',
          );
        }
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });
}
