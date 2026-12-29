import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

/// Why-this-answer block shown in study, practice and exam review.
///
/// Every question carries two original explanations written for this app:
/// plain English and simple Arabic (with a memory tip where it helps).
/// Arabic speakers are the audience this app is built for, so the Arabic
/// explanation is always visible, in every UI language, in its own
/// colored block with correct right-to-left direction.
class ExplanationBlock extends StatelessWidget {
  const ExplanationBlock({super.key, required this.question});

  final Question question;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = question;
    if (q.explanation.isEmpty && q.explanationAr.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (q.explanation.isNotEmpty) ...[
          Text(
            S.whyThisAnswer,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            q.explanation,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.bodyLarge,
          ),
        ],
        if (q.explanationAr.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.star.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.star.withValues(alpha: 0.55),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 20,
                      color: AppColors.accentOf(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        S.arabicExplanation,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  q.explanationAr,
                  textDirection: TextDirection.rtl,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
