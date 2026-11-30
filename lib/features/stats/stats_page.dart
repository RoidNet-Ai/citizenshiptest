import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/banner_ad_widget.dart';

/// The [limit] questions with the most wrong answers (ties: fewer correct,
/// then question number), for the 'hardest questions' stats section.
List<Question> pickHardest(
  List<Question> pool,
  Map<String, int> wrongCounts,
  Map<String, int> correctCounts,
  String version, {
  int limit = 5,
}) {
  final keyed = pool
      .where((q) => (wrongCounts['$version:${q.n}'] ?? 0) > 0)
      .toList();
  keyed.sort((a, b) {
    final wa = wrongCounts['$version:${a.n}'] ?? 0;
    final wb = wrongCounts['$version:${b.n}'] ?? 0;
    if (wa != wb) return wb - wa;
    final ca = correctCounts['$version:${a.n}'] ?? 0;
    final cb = correctCounts['$version:${b.n}'] ?? 0;
    if (ca != cb) return ca - cb;
    return a.n - b.n;
  });
  return keyed.take(limit).toList();
}

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final banksAsync = ref.watch(banksProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.statsTitle)),
      bottomNavigationBar: const BannerAdWidget(),
      body: SafeArea(
        child: banksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (banks) {
            final bank = banks[app.testVersion]!;
            final pool = app.mode6520 ? bank.starred : bank.questions;
            final mastered = app.masteredCount(app.testVersion, pool);
            final total = app.totalCorrect + app.totalWrong;
            final accuracy = total == 0 ? 0.0 : app.totalCorrect / total;
            final seen = pool.where((q) {
              final k = app.key(app.testVersion, q.n);
              return (app.correctCounts[k] ?? 0) + (app.wrongCounts[k] ?? 0) >
                  0;
            }).length;

            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _bigStat(
                        theme,
                        S.masteredOf,
                        '$mastered/${pool.length}',
                        AppColors.seedOf(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _bigStat(
                        theme,
                        S.accuracy,
                        '${(accuracy * 100).round()}%',
                        AppColors.successOf(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _bigStat(
                        theme,
                        S.questionsSeen,
                        '$seen/${pool.length}',
                        AppColors.warningOf(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  S.byCategory,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                for (final section in bank.sections) ...[
                  Builder(
                    builder: (context) {
                      final qs = bank.bySection(section);
                      var c = 0, w = 0;
                      for (final q in qs) {
                        final k = app.key(app.testVersion, q.n);
                        c += app.correctCounts[k] ?? 0;
                        w += app.wrongCounts[k] ?? 0;
                      }
                      final t = c + w;
                      final pct = t == 0 ? 0.0 : c / t;
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      section,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    t == 0 ? '—' : '${(pct * 100).round()}%',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                S.bankShareLine(
                                  qs.length,
                                  bank.questions.isEmpty
                                      ? 0
                                      : (100 * qs.length /
                                              bank.questions.length)
                                          .round(),
                                ),
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: pct,
                                minHeight: 6,
                                borderRadius: BorderRadius.circular(4),
                                backgroundColor:
                                    theme.colorScheme.surfaceContainerHighest,
                                color: t == 0
                                    ? theme.colorScheme.outlineVariant
                                    : AppColors.successOf(context),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
                if (pickHardest(
                  pool,
                  app.wrongCounts,
                  app.correctCounts,
                  app.testVersion,
                ).isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          S.hardestQuestions,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/mistakes'),
                        child: Text(S.reviewMistakes),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  for (final q in pickHardest(
                    pool,
                    app.wrongCounts,
                    app.correctCounts,
                    app.testVersion,
                  ))
                    Card(
                      child: ListTile(
                        title: Text(
                          q.text,
                          textDirection: directionOf(q.text),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          q.answers.first,
                          textDirection: directionOf(q.answers.first),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.successOf(context),
                          ),
                        ),
                        trailing: Text(
                          S.missedTimes(app.wrongCounts[
                              '${app.testVersion}:${q.n}']!),
                          style: TextStyle(
                            color: AppColors.accentOf(context),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 20),
                Text(
                  S.examHistory,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                if (app.examHistory.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        S.noExamsYet,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  for (final r in app.examHistory.take(20))
                    Card(
                      child: ListTile(
                        leading: Icon(
                          r.passed ? Icons.check_circle : Icons.cancel,
                          color: r.passed
                              ? AppColors.successOf(context)
                              : AppColors.accentOf(context),
                        ),
                        title: Text(
                          '${r.correct}/${r.asked} · ${r.passed ? S.passed : S.failed}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${DateFormat.yMMMd().add_jm().format(r.date)} · ${r.version}${r.mode6520 ? ' · 65/20' : ''}',
                        ),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _bigStat(ThemeData theme, String label, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
