import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/exam_session.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/utils/dates.dart';
import '../../core/models/models.dart';
import '../../core/config/random_factory.dart';
import '../../core/services/app_update_service.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/explanation_block.dart';
import '../../core/widgets/native_ad_tile.dart';
import '../../core/widgets/rewarded_unlock_card.dart';
import '../../core/clock.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    // One-time silent update check (Firestore config/app_control, read-only).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppUpdateService.instance.checkForUpdates(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final banksAsync = ref.watch(banksProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.appName)),
      body: SafeArea(
        child: banksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (banks) {
            final bank = banks[app.testVersion]!;
            final pool = app.mode6520 ? bank.starred : bank.questions;
            final mastered = app.masteredCount(app.testVersion, pool);
            final pct = pool.isEmpty ? 0.0 : mastered / pool.length;
            final streak = app.streakDays();
            final next = _nextQuestion(pool, app);

            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
              children: [
                if (daysUntil(app.interviewDate, AppClock.now())
                    case final days? when days >= 0) ...[
                  _CountdownHero(days: days),
                  const SizedBox(height: 12),
                ],
                _readinessCard(theme, mastered, pool.length, pct, bank),
                const SizedBox(height: 12),
                _journeyCard(context, theme),
                const SizedBox(height: 12),
                RewardedUnlockCard(questions: bank.questions),
                const NativeAdTile(),
                FutureBuilder<SavedExamSession?>(
                  future: ExamSessionStore.load(),
                  builder: (context, snap) {
                    final s = snap.data;
                    if (s == null ||
                        s.version != app.testVersion ||
                        s.mode6520 != app.mode6520) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.play_circle_outline),
                          title: Text(S.resumeExam),
                          subtitle: Text(S.resumeExamSub(s.index, s.ns.length)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.go('/exam'),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _DailyQuestionCard(pool: pool, bank: bank),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _statTile(
                        theme,
                        Icons.local_fire_department,
                        '$streak',
                        S.dayStreak,
                        AppColors.warningOf(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statTile(
                        theme,
                        Icons.fact_check_outlined,
                        '${app.examHistory.length}',
                        S.examsTaken,
                        AppColors.seedOf(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statTile(
                        theme,
                        Icons.bookmark_outline,
                        '${app.bookmarks.length}',
                        S.bookmarks,
                        AppColors.accentOf(context),
                      ),
                    ),
                  ],
                ),
                if (next != null) ...[
                  const SizedBox(height: 12),
                  _continueCard(context, theme, next, bank),
                ],
                const SizedBox(height: 12),
                _officialsBanner(context, theme),
                const SizedBox(height: 20),
                Text(
                  S.quickActions,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                _actionsGrid(context),
                const SizedBox(height: 20),
                Text(
                  S.categories,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                for (final section in bank.sections)
                  _categoryTile(theme, bank, section, app),
              ],
            );
          },
        ),
      ),
    );
  }

  Question? _nextQuestion(List<Question> pool, AppState app) {
    for (final q in pool) {
      final k = app.key(app.testVersion, q.n);
      if ((app.correctCounts[k] ?? 0) == 0 && (app.wrongCounts[k] ?? 0) == 0) {
        return q;
      }
    }
    return null;
  }

  Widget _readinessCard(
    ThemeData theme,
    int mastered,
    int total,
    double pct,
    QuestionBank bank,
  ) {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.navy, AppColors.seed],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 84,
              height: 84,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: pct,
                    strokeWidth: 7,
                    backgroundColor: Colors.white24,
                    color: Colors.white,
                  ),
                  Text(
                    '${(pct * 100).round()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.readiness,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$mastered / $total ${S.masteredOf}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    bank.version == '2025'
                        ? S.rulesShort('2025', '12', '20')
                        : S.rulesShort('2008', '6', '10'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white60,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  /// The interview path: the four steps that make this app different from
  /// a plain question list, in order, one tap each. Learn every answer
  /// with a simple Arabic explanation, speak it in a mock interview,
  /// practice reading and writing, and follow a plan to the real date.
  Widget _journeyCard(BuildContext context, ThemeData theme) {
    final steps = <(IconData, String, String)>[
      (Icons.lightbulb_outline, S.journeyLearn, '/study'),
      (Icons.mic_outlined, S.journeySpeak, '/interview'),
      (Icons.edit_note_outlined, S.journeyReadWrite, '/reading'),
      (Icons.route_outlined, S.journeyPlan, '/plan'),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.star, color: AppColors.star, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    S.journeyTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.seedOf(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < steps.length; i++) ...[
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => steps[i].$3 == '/study'
                    ? context.go('/study')
                    : context.push(steps[i].$3),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.star.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.navy,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(steps[i].$1, color: AppColors.accentOf(context)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          steps[i].$2,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
              if (i < steps.length - 1) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statTile(
    ThemeData theme,
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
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

  Widget _continueCard(
    BuildContext context,
    ThemeData theme,
    Question next,
    QuestionBank bank,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${next.section} · ${S.studyAll} ${next.n}/${bank.questions.length}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              next.text,
              textDirection: directionOf(next.text),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () => context.go('/study'),
              icon: const Icon(Icons.play_arrow),
              label: Text(S.continueStudying),
            ),
          ],
        ),
      ),
    );
  }

  Widget _officialsBanner(BuildContext context, ThemeData theme) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.sync_alt),
        title: Text(
          S.answersThatChange,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(S.answersThatChangeSub),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/officials'),
      ),
    );
  }

  Widget _actionsGrid(BuildContext context) {
    final items = [
      (Icons.quiz_outlined, S.practice, '/practice'),
      (Icons.style_outlined, S.flashcards, '/flashcards'),
      (Icons.fact_check_outlined, S.mockExam, '/exam'),
      (Icons.refresh, S.mistakes, '/mistakes'),
      (Icons.menu_book_outlined, S.readingTest, '/reading'),
      (Icons.edit_note, S.writingTest, '/writing'),
      (Icons.record_voice_over_outlined, S.n400Short, '/n400'),
      (Icons.headphones_outlined, S.listenMode, '/listen'),
      (Icons.bolt_outlined, S.challengeMode, '/challenge'),
      (Icons.mic_outlined, S.spokenInterview, '/interview'),
      (Icons.notifications_active_outlined, S.studyPlan, '/plan'),
      (Icons.route_outlined, S.processGuide, '/guide'),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.4,
      children: [
        for (final item in items)
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => item.$3 == '/exam'
                  ? context.go('/exam')
                  : context.push(item.$3),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.$1, color: AppColors.seedOf(context)),
                    const SizedBox(width: 8),
                    // Long translations (e.g. ES 'Entrevista hablada')
                    // must ellipsize instead of overflowing the tile.
                    Flexible(
                      child: Text(
                        item.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _categoryTile(
    ThemeData theme,
    QuestionBank bank,
    String section,
    AppState app,
  ) {
    final qs = bank.bySection(section);
    final seen = qs.where((q) {
      final k = app.key(app.testVersion, q.n);
      return (app.correctCounts[k] ?? 0) > 0;
    }).length;
    final pct = qs.isEmpty ? 0.0 : seen / qs.length;
    // A stack of flash cards: two offset cards peek out behind the top one.
    final back = theme.colorScheme.outlineVariant;
    Widget ghost(double inset, double dy) => Positioned.fill(
      top: dy,
      left: inset,
      right: inset,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: back),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Stack(
        children: [
          ghost(16, 10),
          ghost(8, 5),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star, size: 14, color: AppColors.star),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            section,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontFamily: 'SourceSerif4',
                              fontFamilyFallback: const [
                                'SourceSans3',
                                'Almarai',
                                'NotoSans',
                              ],
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '$seen/${qs.length}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: pct,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(4),
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interview-day countdown: the big number with a small gold star.
class _CountdownHero extends StatelessWidget {
  const _CountdownHero({required this.days});
  final int days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = days == 0
        ? S.interviewToday
        : days == 1
            ? S.interviewTomorrow
            : S.interviewInDays(days);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(
            '$days',
            style: const TextStyle(
              fontFamily: 'SourceSerif4',
              fontWeight: FontWeight.w700,
              fontSize: 64,
              height: 1,
              color: AppColors.nightText,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: AppColors.star),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        S.interviewCountdownTitle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.nightText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.nightText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Question of the day: one deterministic question per calendar day from
/// the active pool, with reveal + self-grading (records study activity).
class _DailyQuestionCard extends ConsumerStatefulWidget {
  const _DailyQuestionCard({required this.pool, required this.bank});

  final List<Question> pool;
  final QuestionBank bank;

  @override
  ConsumerState<_DailyQuestionCard> createState() => _DailyQuestionCardState();
}

class _DailyQuestionCardState extends ConsumerState<_DailyQuestionCard> {
  bool _revealed = false;
  bool _graded = false;

  Question get _today {
    final pool = widget.pool;
    final day = nowFactory().difference(DateTime(2026)).inDays;
    return pool[day % pool.length];
  }

  Future<void> _grade(bool correct) async {
    await ref
        .read(appProvider.notifier)
        .recordAnswer(widget.bank.version, _today.n, correct);
    if (mounted) setState(() => _graded = true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = _today;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.today_outlined,
                    size: 20, color: AppColors.seedOf(context)),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    S.dailyQuestion,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.seedOf(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(q.text,
                textDirection: directionOf(q.text),
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            if (!_revealed)
              TextButton.icon(
                onPressed: () => setState(() => _revealed = true),
                icon: const Icon(Icons.visibility_outlined),
                label: Text(S.tapToReveal),
              )
            else ...[
              for (final a in q.answers)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle_outline,
                          size: 18,
                          color: AppColors.successOf(context)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          a,
                          textDirection: directionOf(a),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              ExplanationBlock(question: q),
              if (_graded)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    S.dailyQuestion,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _grade(false),
                          icon: Icon(Icons.close,
                              color: AppColors.accentOf(context)),
                          label: Flexible(
                            child: Text(
                              S.iWasWrong,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _grade(true),
                          icon: const Icon(Icons.check),
                          label: Flexible(
                            child: Text(
                              S.iAnsweredCorrectly,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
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
