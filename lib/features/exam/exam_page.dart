import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/config/random_factory.dart';
import '../../core/l10n/strings.dart';
import '../../core/review_prompt.dart';
import '../../core/models/models.dart';
import '../../core/services/ad_service.dart';
import '../../core/services/exam_session.dart';
import '../../core/services/mock_quota.dart';
import '../../core/services/pro_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/official_translation_block.dart';
import '../paywall/paywall_page.dart';
import '../../core/clock.dart';

/// Official-rules exam simulation. The real test is oral: the question is
/// read, the applicant answers out loud, then marks their own result here.
class ExamPage extends ConsumerStatefulWidget {
  const ExamPage({super.key});

  @override
  ConsumerState<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends ConsumerState<ExamPage> {
  List<Question> _exam = [];
  int _index = 0;
  int _correct = 0;
  int _wrong = 0;
  bool _revealed = false;
  bool _started = false;
  bool? _passed;
  SavedExamSession? _saved;

  @override
  void initState() {
    super.initState();
    _loadSavedSession();
  }

  Future<void> _loadSavedSession() async {
    final s = await ExamSessionStore.load();
    if (!mounted) return;
    setState(() => _saved = s);
  }

  void _resume(QuestionBank bank) {
    final s = _saved;
    if (s == null) return;
    final byN = {for (final q in bank.questions) q.n: q};
    final exam = <Question>[];
    for (final n in s.ns) {
      final q = byN[n];
      if (q == null) {
        ExamSessionStore.clear();
        setState(() => _saved = null);
        return;
      }
      exam.add(q);
    }
    if (exam.isEmpty || s.index >= exam.length) {
      ExamSessionStore.clear();
      setState(() => _saved = null);
      return;
    }
    setState(() {
      _exam = exam;
      _index = s.index;
      _correct = s.correct;
      _wrong = s.wrong;
      _revealed = false;
      _started = true;
      _passed = null;
    });
  }

  int get _maxQuestions => _is2025() ? 20 : 10;
  int get _passAt => _is2025() ? 12 : 6;
  int get _failAt => _is2025() ? 9 : 5;

  bool _is2025() {
    final app = ref.read(appProvider);
    return app.testVersion == '2025' && !app.mode6520;
  }

  Future<void> _start(QuestionBank bank, AppState app) async {
    // Free tier: one full mock start per day; Pro is unlimited.
    if (!ProService.isPro && !await MockQuota.canStartFree()) {
      if (!mounted) return;
      final choice = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(S.rewardedMockTitle),
          content: Text(S.rewardedMockBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'ad'),
              child: Text(S.rewardedWatch),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'pro'),
              child: Text(S.rewardedGoPro),
            ),
          ],
        ),
      );
      if (choice == null || !mounted) return;
      if (choice == 'ad') {
        final earned = Completer<bool>();
        AdService.showRewarded(
          onReward: () async {
            await MockQuotaReward.grantBonus();
            if (!earned.isCompleted) earned.complete(true);
          },
          onFailed: () {
            if (!earned.isCompleted) earned.complete(false);
          },
          onClosed: () {
            Future.delayed(const Duration(milliseconds: 300), () {
              if (!earned.isCompleted) earned.complete(false);
            });
          },
        );
        final ok = await earned.future;
        if (!mounted) return;
        if (!ok) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(S.rewardedUnavailable)));
          return;
        }
      } else {
        final upgraded = await ensurePro(context, source: 'mock_limit');
        if (!upgraded || !mounted) return;
      }
    }
    await MockQuota.recordStart();
    if (!mounted) return;
    final pool = List<Question>.from(
      app.mode6520
          ? bank.starred
          : bank.questions.where((q) => !q.isSupplemental),
    )..shuffle(randomFactory());
    setState(() {
      _exam = pool.take(_maxQuestions).toList();
      _index = 0;
      _correct = 0;
      _wrong = 0;
      _revealed = false;
      _started = true;
      _passed = null;
    });
    final session = SavedExamSession(
      version: bank.version,
      mode6520: app.mode6520,
      ns: [for (final q in _exam) q.n],
      index: 0,
      correct: 0,
      wrong: 0,
    );
    await ExamSessionStore.save(session);
    if (!mounted) return;
    setState(() => _saved = session);
  }

  Future<void> _mark(bool correct, QuestionBank bank) async {
    final q = _exam[_index];
    setState(() {
      if (correct) {
        _correct++;
      } else {
        _wrong++;
      }
    });
    await ref
        .read(appProvider.notifier)
        .recordAnswer(bank.version, q.n, correct);

    final done =
        _correct >= _passAt || _wrong >= _failAt || _index + 1 >= _exam.length;
    if (done) {
      final passed = _correct >= _passAt;
      setState(() {
        _passed = passed;
        _saved = null;
      });
      await ExamSessionStore.clear();
      final prefs = await SharedPreferences.getInstance();
      final paywallDone = prefs.getBool('mockResultPaywallShown') ?? false;
      if (!ProService.isPro && !paywallDone) {
        // Once, after the first free mock result: never mid-quiz.
        await prefs.setBool('mockResultPaywallShown', true);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) ensurePro(context, source: 'mock_result');
        });
      } else if (AppConfig.adsEnabled) {
        // After the result is shown, never mid-quiz. The service enforces
        // the once-per-3-minutes cap.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          AdService.showInterstitial();
        });
      }
      await ref
          .read(appProvider.notifier)
          .addExamResult(
            ExamResult(
              date: AppClock.now(),
              version: bank.version,
              asked: _index + 1,
              correct: _correct,
              passed: passed,
              mode6520: ref.read(appProvider).mode6520,
            ),
          );
    } else {
      setState(() {
        _index++;
        _revealed = false;
      });
      await ExamSessionStore.save(
        SavedExamSession(
          version: bank.version,
          mode6520: ref.read(appProvider).mode6520,
          ns: [for (final q in _exam) q.n],
          index: _index,
          correct: _correct,
          wrong: _wrong,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final banksAsync = ref.watch(banksProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.examTitle)),
      body: SafeArea(
        child: banksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (banks) {
            final bank = banks[app.testVersion]!;
            if (_passed != null) return _result(theme);
            if (!_started) return _intro(theme, bank, app);
            return _question(theme, bank);
          },
        ),
      ),
    );
  }

  Widget _intro(ThemeData theme, QuestionBank bank, AppState app) {
    final rules = app.mode6520
        ? S.examRules6520
        : (app.testVersion == '2025'
              ? S.examRules2025(20, 12, 9)
              : S.examRules2008);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 8),
        Icon(
          Icons.record_voice_over_outlined,
          size: 56,
          color: AppColors.seedOf(context),
        ),
        const SizedBox(height: 16),
        Text(
          S.examHowItWorks,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          rules,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.volume_up_outlined,
                  color: AppColors.seedOf(context),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Answer OUT LOUD, like the real interview. Then compare with the official answers and grade yourself honestly.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (_saved != null &&
            _saved!.version == bank.version &&
            _saved!.mode6520 == app.mode6520) ...[
          OutlinedButton.icon(
            onPressed: () => _resume(bank),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.play_circle_outline),
            label: Text(
              '${S.resumeExam} - ${S.resumeExamSub(_saved!.index, _saved!.ns.length)}',
            ),
          ),
          const SizedBox(height: 12),
        ],
        FilledButton(
          onPressed: () => _start(bank, app),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(S.startExam),
        ),
      ],
    );
  }

  Widget _question(ThemeData theme, QuestionBank bank) {
    final q = _exam[_index];
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
      child: Column(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _pill(
                theme,
                '${_index + 1}/$_maxQuestions',
                AppColors.seedOf(context),
              ),
              _pill(theme, '$_correct ${S.rightLabel}', AppColors.successOf(context)),
              _pill(theme, '$_wrong ${S.wrongLabel}', AppColors.accentOf(context)),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                // Scrollable when a long official answer list exceeds the
                // card; centered when it fits.
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${q.section} · #${q.n}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            q.text,
                            textDirection: directionOf(q.text),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 16),
                          IconButton(
                            tooltip: S.readAloud,
                            icon: Icon(
                              Icons.volume_up_outlined,
                              color: AppColors.seedOf(context),
                            ),
                            onPressed: () =>
                                ref.read(ttsProvider).speak(q.text),
                          ),
                          if (_revealed) ...[
                            const Divider(height: 32),
                            Text(
                              S.officialAnswers,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: AppColors.seedOf(context),
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (final a in q.answers)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  bottom: 6,
                                ),
                                child: Text(
                                  a,
                                  textDirection: directionOf(a),
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            if (q.explanation.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                S.whyThisAnswer,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                q.explanation,
                                textDirection: directionOf(q.explanation),
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                            Builder(
                              builder: (context) {
                                final t =
                                    bank.i18n[ref
                                        .read(appProvider)
                                        .languageCode]?[q.n];
                                if (t == null) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: OfficialTranslationBlock(
                                    translation: t,
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (!_revealed)
            FilledButton.tonal(
              onPressed: () => setState(() => _revealed = true),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(S.showAnswers),
            )
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _mark(false, bank),
                    icon: Icon(Icons.close, color: AppColors.accentOf(context)),
                    label: Text(S.iWasWrong),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _mark(true, bank),
                    icon: const Icon(Icons.check),
                    label: Text(S.iAnsweredCorrectly),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.successLight,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _pill(ThemeData theme, String label, Color color) {
    final dark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        // Dark theme: tinted fills pull the background toward the text color
        // and break AA, so pills use a neutral fill + colored text/border.
        color: dark
            ? theme.colorScheme.surfaceContainerHighest
            : color.withValues(alpha: 0.12),
        border: dark ? Border.all(color: color) : null,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _result(ThemeData theme) {
    final passed = _passed!;
    final earlyStop = _index + 1 < _exam.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints:
              BoxConstraints(minHeight: constraints.maxHeight - 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ReviewPromptTrigger(eligible: passed),
                Icon(
                  passed ? Icons.emoji_events : Icons.refresh,
                  size: 72,
                  color: passed
                      ? AppColors.successOf(context)
                      : AppColors.accentOf(context),
                ),
                const SizedBox(height: 16),
                Text(
                  passed ? S.youPassed : S.youFailed,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$_correct ${S.correct.toLowerCase()} · $_wrong wrong · ${_index + 1} of $_maxQuestions',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  passed ? S.passMessage : S.failMessage,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (earlyStop) ...[
                  const SizedBox(height: 8),
                  Text(
                    S.examStoppedEarly,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () => setState(() {
                    _started = false;
                    _passed = null;
                  }),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(S.tryAgain),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.push('/mistakes'),
                  child: Text(S.reviewMistakes),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
