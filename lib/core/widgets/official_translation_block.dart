import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../models/models.dart';

/// Official USCIS translation for a civics question, shown under the English
/// content when the app language has an official translation available.
class OfficialTranslationBlock extends StatelessWidget {
  const OfficialTranslationBlock({super.key, required this.translation});

  final TranslatedQA translation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.officialTranslation,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            translation.q,
            textDirection: directionOf(translation.q),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          for (final a in translation.answers)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 2),
              child: Text(
              '•  $a',
              textDirection: directionOf(a),
              style: theme.textTheme.bodyMedium,
            ),
            ),
        ],
      ),
    );
  }
}
