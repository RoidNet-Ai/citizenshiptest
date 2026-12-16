import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../services/ad_service.dart';
import '../services/pro_service.dart';
import '../theme/app_theme.dart';

/// Free-tier status + rewarded entry, visible BEFORE the free questions
/// run out: how many questions are open, and a clear button to watch a
/// video and open 10 more. Hidden for Pro users and when nothing is
/// locked. Rebuilds when a rewarded unlock is granted.
class RewardedUnlockCard extends StatelessWidget {
  const RewardedUnlockCard({super.key, required this.questions});

  final List<Question> questions;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ProService.proNotifier,
      builder: (context, isPro, _) {
        if (isPro) return const SizedBox.shrink();
        return ValueListenableBuilder<int>(
          valueListenable: ProService.bonusNotifier,
          builder: (context, bonus, _) {
            final open = ProService.limitFree(questions).length;
            if (open >= questions.length) return const SizedBox.shrink();
            final theme = Theme.of(context);
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lock_open_outlined,
                            color: AppColors.seedOf(context)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            S.freeOpenCount(open, questions.length),
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _watch(context),
                        icon: const Icon(Icons.play_circle_outline),
                        label: Text(S.rewardedUnlock10),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _watch(BuildContext context) {
    AdService.showRewarded(
      onReward: () async {
        await ProService.grantRewardedUnlock();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(S.rewardedUnlocked)),
          );
        }
      },
      onFailed: () {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(S.rewardedUnavailable)),
          );
        }
      },
    );
  }
}
