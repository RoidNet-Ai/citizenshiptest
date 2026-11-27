import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/services/tts_service.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/banner_ad_widget.dart';

class StudyPage extends ConsumerStatefulWidget {
  const StudyPage({super.key});

  @override
  ConsumerState<StudyPage> createState() => _StudyPageState();
}

class _StudyPageState extends ConsumerState<StudyPage> {
  String _query = '';
  String? _sectionFilter;
  bool _bookmarkedOnly = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final banksAsync = ref.watch(banksProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.navStudy)),
      bottomNavigationBar: const BannerAdWidget(),
      body: SafeArea(
        child: banksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (banks) {
            final bank = banks[app.testVersion]!;
            final base = app.mode6520 ? bank.starred : bank.questions;
            var pool = base;
            if (_sectionFilter != null) {
              pool = pool.where((q) => q.section == _sectionFilter).toList();
            }
            if (_bookmarkedOnly) {
              pool = pool.where((q) => app.bookmarks.contains(q.n)).toList();
            }
            if (_query.trim().isNotEmpty) {
              final needle = _query.toLowerCase();
              pool = pool
                  .where(
                    (q) =>
                        q.text.toLowerCase().contains(needle) ||
                        q.answers.any((a) => a.toLowerCase().contains(needle)),
                  )
                  .toList();
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
                  child: SearchBar(
                    hintText: S.searchQuestions,
                    leading: const Icon(Icons.search),
                    onChanged: (v) => setState(() => _query = v),
                    elevation: const WidgetStatePropertyAll(0),
                  ),
                ),
                SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      10,
                      16,
                      4,
                    ),
                    children: [
                      FilterChip(
                        label: Text(S.bookmarks),
                        avatar: const Icon(Icons.bookmark_outline, size: 18),
                        selected: _bookmarkedOnly,
                        onSelected: (v) => setState(() => _bookmarkedOnly = v),
                      ),
                      const SizedBox(width: 8),
                      for (final s in bank.sections) ...[
                        FilterChip(
                          label: Text(s),
                          selected: _sectionFilter == s,
                          onSelected: (v) =>
                              setState(() => _sectionFilter = v ? s : null),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: pool.isEmpty
                      ? Center(
                          child: Text('—', style: theme.textTheme.bodyLarge),
                        )
                      : ListView.builder(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            16,
                            4,
                            16,
                            24,
                          ),
                          itemCount: pool.length,
                          itemBuilder: (context, i) =>
                              _QuestionCard(question: pool[i]),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _QuestionCard extends ConsumerStatefulWidget {
  const _QuestionCard({required this.question});
  final Question question;

  @override
  ConsumerState<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends ConsumerState<_QuestionCard> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final tts = ref.read(ttsProvider);
    final q = widget.question;
    final bookmarked = app.bookmarks.contains(q.n);
    final k = app.key(app.testVersion, q.n);
    final correct = app.correctCounts[k] ?? 0;
    final wrong = app.wrongCounts[k] ?? 0;
    final preferred = app.preferredAnswers[k];
    final translation = ref
        .watch(banksProvider)
        .asData
        ?.value[app.testVersion]
        ?.i18n[app.languageCode]?[q.n];
    final orderedAnswers = [
      if (preferred != null && q.answers.contains(preferred)) preferred,
      ...q.answers.where((a) => a != preferred),
    ];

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
                    '${q.subsection.isEmpty ? q.section : q.subsection} · #${q.n}${q.star ? ' · 65/20' : ''}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (correct > 0 || wrong > 0)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 4),
                    child: Icon(
                      wrong > 0 && correct == 0
                          ? Icons.error_outline
                          : Icons.check_circle_outline,
                      size: 18,
                      color: wrong > 0 && correct == 0
                          ? AppColors.accentOf(context)
                          : AppColors.successOf(context),
                    ),
                  ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: S.readAloud,
                  icon: Icon(Icons.volume_up_outlined, size: 20),
                  onPressed: () =>
                      tts.speak('${q.text}. ${q.answers.join(". ")}'),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    bookmarked ? Icons.bookmark : Icons.bookmark_outline,
                    size: 20,
                    color: bookmarked ? AppColors.accentOf(context) : null,
                  ),
                  onPressed: () =>
                      ref.read(appProvider.notifier).toggleBookmark(q.n),
                ),
              ],
            ),
            Text(
              q.text,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (!_revealed)
              InkWell(
                onTap: () => setState(() => _revealed = true),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    S.tapToReveal,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else ...[
              Text(
                S.officialAnswers,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.seedOf(context),
                ),
              ),
              if (q.answers.length > 1) ...[
                const SizedBox(height: 4),
                Text(
                  S.chooseYourAnswer,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 6),
              for (final a in orderedAnswers)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: q.answers.length > 1
                        ? () => ref
                              .read(appProvider.notifier)
                              .setPreferredAnswer(app.testVersion, q.n, a)
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 2,
                        horizontal: 4,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (a == preferred)
                            Icon(
                              Icons.check_circle,
                              size: 18,
                              color: AppColors.accentOf(context),
                            )
                          else
                            const Text('•  '),
                          if (a == preferred) const SizedBox(width: 4),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                text: a,
                                style: a == preferred
                                    ? const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      )
                                    : null,
                                children: [
                                  if (a == preferred)
                                    TextSpan(
                                      text: '  ·  ${S.myAnswer}',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: AppColors.accentOf(context),
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (translation != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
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
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      for (final a in translation.answers)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                              bottom: 2),
                          child: Text('•  $a',
                              style: theme.textTheme.bodyMedium),
                        ),
                    ],
                  ),
                ),
              ],
              if (q.explanation.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  S.whyThisAnswer,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(q.explanation, style: theme.textTheme.bodyMedium),
              ],
              if (q.variable)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 6),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: AppColors.warningOf(context),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          S.variableAnswer,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.warningOf(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
