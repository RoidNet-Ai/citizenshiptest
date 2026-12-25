import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/engine/distractors.dart';
import '../../core/engine/srs.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/services/pro_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/config/random_factory.dart';
import '../../core/widgets/official_translation_block.dart';
import '../../core/clock.dart';

class PracticePage extends ConsumerStatefulWidget {
  const PracticePage({super.key});

  @override
  ConsumerState<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends ConsumerState<PracticePage> {
  static const sessionLength = 10;

  List<Question> _session = [];
  List<String> _options = [];
  int _index = 0;
  int _correct = 0;
  int? _picked;
  bool _started = false;

  void _start(QuestionBank bank, AppState app) {
    final pool = ProService.limitFree(List<Question>.from(
      app.mode6520 ? bank.starred : bank.questions,
    ));
    // Spaced repetition: missed questions come back soonest, then unseen,
    // then reviews whose interval elapsed (see engine/srs.dart).
    final ordered = orderForPractice(
      pool,
      statsOf: (q) {
        final k = app.key(bank.version, q.n);
        return SrsStats(
          correct: app.correctCounts[k] ?? 0,
          wrong: app.wrongCounts[k] ?? 0,
          lastSeenMs: app.lastSeenAt[k] ?? 0,
        );
      },
      now: AppClock.now(),
      random: randomFactory(),
    );
    _session = ordered.take(sessionLength).toList();
    _index = 0;
    _correct = 0;
    _picked = null;
    _started = true;
    _dealOptions(bank);
  }

  void _dealOptions(QuestionBank bank) {
    _options = buildOptions(_session[_index], bank);
  }

  Future<void> _pick(int i, AppState app, QuestionBank bank) async {
    if (_picked != null) return;
    setState(() => _picked = i);
    final q = _session[_index];
    final isCorrect = _options[i] == q.answers.first;
    if (isCorrect) _correct++;
    await ref
        .read(appProvider.notifier)
        .recordAnswer(bank.version, q.n, isCorrect);
  }

  void _next(QuestionBank bank) {
    if (_index + 1 >= _session.length) {
      setState(() => _index++);
      return;
    }
    setState(() {
      _index++;
      _picked = null;
    });
    _dealOptions(bank);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final banksAsync = ref.watch(banksProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.practiceTitle)),
      body: SafeArea(
        child: banksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (banks) {
            final bank = banks[app.testVersion]!;
            if (!_started) {
              return _intro(theme, bank, app);
            }
            if (_index >= _session.length) {
              return _summary(theme);
            }
            final q = _session[_index];
            final answered = _picked != null;
            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: (_index + (answered ? 1 : 0)) / _session.length,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(4),
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${_index + 1}/${_session.length}',
                      style: theme.textTheme.labelLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        q.text,
                        textDirection: directionOf(q.text),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: S.readAloud,
                      icon: const Icon(Icons.volume_up_outlined),
                      onPressed: () => ref
                          .read(ttsProvider)
                          .speak('${q.text}. ${q.answers.join(". ")}'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < _options.length; i++)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 10),
                    child: _optionTile(theme, q, i),
                  ),
                if (answered) ...[
                  const SizedBox(height: 4),
                  _feedback(theme, q),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => _next(bank),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _index + 1 >= _session.length ? S.finish : S.nextQuestion,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _intro(ThemeData theme, QuestionBank bank, AppState app) {
    final count = app.mode6520 ? bank.starred.length : bank.questions.length;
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
                Icon(Icons.quiz_outlined, size: 56, color: AppColors.seedOf(context)),
                const SizedBox(height: 16),
                Text(
                  S.practiceTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$sessionLength questions · $count in your ${bank.version} bank${app.mode6520 ? ' (65/20 list)' : ''}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () => setState(() => _start(bank, app)),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(S.getStarted),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _optionTile(ThemeData theme, Question q, int i) {
    final scheme = theme.colorScheme;
    final answered = _picked != null;
    final isCorrectOption = _options[i] == q.answers.first;
    final isPicked = _picked == i;

    Color border = scheme.outline;
    Color? bg;
    IconData? icon;
    Color? iconColor;
    final dark = scheme.brightness == Brightness.dark;
    if (answered) {
      if (isCorrectOption) {
        border = AppColors.successOf(context);
        bg = dark
            ? scheme.surfaceContainerHighest
            : AppColors.successOf(context).withValues(alpha: 0.12);
        icon = Icons.check_circle;
        iconColor = AppColors.successOf(context);
      } else if (isPicked) {
        border = AppColors.accentOf(context);
        bg = dark
            ? scheme.surfaceContainerHighest
            : AppColors.accentOf(context).withValues(alpha: 0.10);
        icon = Icons.cancel;
        iconColor = AppColors.accentOf(context);
      }
    }

    return InkWell(
      onTap: answered ? null : () => _pick(i, ref.read(appProvider), _bank()),
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: border,
            width: answered && (isCorrectOption || isPicked) ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: scheme.surfaceContainerHighest,
              child: Text(
                String.fromCharCode(65 + i),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _options[i],
                textDirection: directionOf(_options[i]),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (icon != null) Icon(icon, color: iconColor),
          ],
        ),
      ),
    );
  }

  QuestionBank _bank() {
    final app = ref.read(appProvider);
    return ref.read(banksProvider).value![app.testVersion]!;
  }

  TranslatedQA? _translationFor(Question q) {
    final app = ref.read(appProvider);
    return ref
        .read(banksProvider)
        .asData
        ?.value[app.testVersion]
        ?.i18n[app.languageCode]?[q.n];
  }

  Widget _feedback(ThemeData theme, Question q) {
    final isCorrect = _options[_picked!] == q.answers.first;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isCorrect ? S.correct : S.notQuite,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: isCorrect
                    ? AppColors.successOf(context)
                    : AppColors.accentOf(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              S.acceptableAnswers,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            for (final a in q.answers)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(child: Text(a)),
                  ],
                ),
              ),
            if (q.explanation.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                S.whyThisAnswer,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(q.explanation,
                  textDirection: directionOf(q.explanation),
                  style: theme.textTheme.bodyMedium),
            ],
            if (_translationFor(q) != null) ...[
              const SizedBox(height: 10),
              OfficialTranslationBlock(translation: _translationFor(q)!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _summary(ThemeData theme) {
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
                Icon(
                  _correct >= 8 ? Icons.emoji_events_outlined : Icons.school_outlined,
                  size: 56,
                  color: _correct >= 8
                      ? AppColors.successOf(context)
                      : AppColors.warningOf(context),
                ),
                const SizedBox(height: 16),
                Text(
                  S.sessionComplete,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${S.youAnswered} $_correct/${_session.length}',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () => setState(() => _started = false),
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
                  onPressed: () => context.pop(),
                  child: Text(S.finish),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
