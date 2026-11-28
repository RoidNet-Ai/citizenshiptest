import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/store/app_store.dart';
import '../../core/widgets/official_translation_block.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/pro_gate.dart';

class MistakesPage extends ConsumerWidget {
  const MistakesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final banksAsync = ref.watch(banksProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.mistakesTitle)),
      body: SafeArea(
        child: ProGate(
          source: 'mistakes',
          child: banksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (banks) {
            final bank = banks[app.testVersion]!;
            // A mistake stays until correct answers outnumber wrong ones by 2.
            final mistakes = bank.questions.where((q) {
              final k = app.key(bank.version, q.n);
              final wrong = app.wrongCounts[k] ?? 0;
              final correct = app.correctCounts[k] ?? 0;
              return wrong > 0 && correct < wrong + 2;
            }).toList();

            if (mistakes.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        size: 56,
                        color: AppColors.successOf(context),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        S.noMistakes,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
              children: [
                Text(
                  S.clearWhenMastered,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                for (final q in mistakes)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${q.section} · #${q.n}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            q.text,
                            textDirection: directionOf(q.text),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final a in q.answers)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                bottom: 2,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('•  '),
                                  Expanded(
                                    child: Text(
                                      a,
                                      textDirection: directionOf(a),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (bank.i18n[app.languageCode]?[q.n]
                              case final t?) ...[
                            const SizedBox(height: 10),
                            OfficialTranslationBlock(translation: t),
                          ],
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => context.push('/practice'),
                  icon: const Icon(Icons.quiz_outlined),
                  label: Text(S.practice),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            );
          },
          ),
        ),
      ),
    );
  }
}
