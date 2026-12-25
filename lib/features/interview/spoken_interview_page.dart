import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/random_factory.dart';
import '../../core/engine/answer_matcher.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/services/pro_service.dart';
import '../../core/services/speech_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../paywall/paywall_page.dart';
import '../../core/clock.dart';

/// Spoken mock interview: the closest practice to the real thing. The app
/// asks each question out loud, the user answers with their voice, then
/// hears the official answers and grades themselves. Official exam rules:
/// 2025 test stops at 12 right (pass) or 9 wrong (fail); 2008 at 6/5.
class SpokenInterviewPage extends ConsumerStatefulWidget {
  const SpokenInterviewPage({super.key});

  @override
  ConsumerState<SpokenInterviewPage> createState() =>
      _SpokenInterviewPageState();
}

enum _Phase { asking, awaiting, grading }

class _SpokenInterviewPageState extends ConsumerState<SpokenInterviewPage> {
  List<Question> _exam = [];
  int _index = 0;
  int _correct = 0;
  int _wrong = 0;
  bool _started = false;
  bool? _passed;
  _Phase _phase = _Phase.asking;

  /// Voice grading (Pro): on-device speech recognition grades the spoken
  /// answer automatically; free users keep the self-grade flow.
  bool _voiceOn = ProService.isPro;
  bool _listening = false;
  String _partial = '';
  MatchResult? _voiceResult;
  bool _voiceFailed = false;

  late final TtsService _tts;
  late final SpeechService _speech;

  @override
  void initState() {
    super.initState();
    _tts = ref.read(ttsProvider);
    _speech = ref.read(speechProvider);
  }

  @override
  void dispose() {
    _tts.stop();
    _speech.cancel();
    super.dispose();
  }

  Future<void> _toggleListening(Question q) async {
    if (_listening) {
      final transcript = await _speech.stop();
      if (!mounted) return;
      if (transcript.trim().isEmpty) {
        setState(() {
          _listening = false;
          _partial = '';
        });
        return;
      }
      final result = AnswerMatcher.grade(transcript, q.answers);
      setState(() {
        _listening = false;
        _partial = transcript;
        _voiceResult = result;
      });
      if (result.verdict == MatchVerdict.correct) {
        // Clear pass: show the green card briefly, then advance.
        final asked = _index;
        await Future.delayed(const Duration(milliseconds: 1400));
        if (mounted && _index == asked && _voiceResult == result) {
          final bank = ref.read(banksProvider).asData?.value;
          if (bank != null) {
            _mark(true, bank[ref.read(appProvider).testVersion]!);
          }
        }
      } else {
        // Close/wrong: show transcript + official answers, user decides.
        setState(() => _phase = _Phase.grading);
        _tts.speak(_orderedAnswers(q).join('. '));
      }
      return;
    }
    await _tts.stop();
    final ok = await _speech.start(
      onPartial: (text) {
        if (mounted) setState(() => _partial = text);
      },
    );
    if (!mounted) return;
    if (!ok) {
      setState(() => _voiceFailed = true);
      return;
    }
    setState(() {
      _listening = true;
      _partial = '';
      _voiceResult = null;
    });
  }

  int get _maxQuestions => _is2025() ? 20 : 10;
  int get _passAt => _is2025() ? 12 : 6;
  int get _failAt => _is2025() ? 9 : 5;

  bool _is2025() {
    final app = ref.read(appProvider);
    return app.testVersion == '2025' && !app.mode6520;
  }

  void _start(QuestionBank bank, AppState app) {
    final pool = List<Question>.from(
      app.mode6520 ? bank.starred : bank.questions,
    )..shuffle(randomFactory());
    _exam = pool.take(_maxQuestions).toList();
    _index = 0;
    _correct = 0;
    _wrong = 0;
    _passed = null;
    setState(() {
      _started = true;
      _phase = _Phase.asking;
    });
    _askCurrent();
  }

  void _askCurrent() {
    if (_index < _exam.length) {
      _tts.speak(
        _exam[_index].text,
        onDone: () {
          if (!mounted || _phase != _Phase.asking) return;
          setState(() => _phase = _Phase.awaiting);
        },
      );
    }
  }

  void _hearAnswers() {
    final q = _exam[_index];
    _speech.cancel();
    setState(() {
      _phase = _Phase.grading;
      _listening = false;
      _voiceResult = null;
    });
    _tts.speak(_orderedAnswers(q).join('. '));
  }

  /// Official answers with the user's pinned answer first, so they hear and
  /// see the one they chose to memorize before the alternatives.
  List<String> _orderedAnswers(Question q) {
    final app = ref.read(appProvider);
    final preferred = app.preferredAnswers[app.key(app.testVersion, q.n)];
    return [
      if (preferred != null && q.answers.contains(preferred)) preferred,
      ...q.answers.where((a) => a != preferred),
    ];
  }

  Future<void> _mark(bool correct, QuestionBank bank) async {
    final q = _exam[_index];
    _tts.stop();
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
      setState(() => _passed = passed);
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
      _tts.speak(passed ? S.youPassed : S.youFailed);
    } else {
      setState(() {
        _index++;
        _phase = _Phase.asking;
        _voiceResult = null;
        _partial = '';
        _listening = false;
      });
      _askCurrent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final banksAsync = ref.watch(banksProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.spokenInterview)),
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
        : (bank.version == '2025' ? S.examRules2025(20, 12, 9) : S.examRules2008);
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
                Icon(Icons.mic_outlined, size: 56, color: AppColors.seedOf(context)),
                const SizedBox(height: 16),
                Text(
                  S.spokenInterview,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  S.spokenIntro,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  rules,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                ValueListenableBuilder<bool>(
                  valueListenable: ProService.proNotifier,
                  builder: (context, isPro, _) {
                    return Card(
                      child: SwitchListTile(
                        value: _voiceOn,
                        onChanged: (v) {
                          if (v && !isPro) {
                            PaywallPage.show(context, source: 'voice');
                            return;
                          }
                          setState(() => _voiceOn = v);
                        },
                        title: Row(
                          children: [
                            Flexible(child: Text(S.voiceGrading)),
                            if (!isPro) ...[
                              const SizedBox(width: 8),
                              const Icon(Icons.lock_outline, size: 16),
                            ],
                          ],
                        ),
                        subtitle: Text(S.voiceGradingSub),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => _start(bank, app),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow),
                  label: Text(S.startExam),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _question(ThemeData theme, QuestionBank bank) {
    final q = _exam[_index];
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _pill(
              theme,
              '${S.question} ${_index + 1}',
              AppColors.seedOf(context),
            ),
            _pill(theme, '$_correct ${S.rightLabel}', AppColors.successOf(context)),
            _pill(theme, '$_wrong ${S.wrongLabel}', AppColors.accentOf(context)),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  q.text,
                  textDirection: directionOf(q.text),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                IconButton(
                  tooltip: S.readAloud,
                  icon: Icon(
                    Icons.volume_up_outlined,
                    color: AppColors.seedOf(context),
                  ),
                  onPressed: () => _tts.speak(q.text),
                ),
                if (_phase == _Phase.awaiting) ...[
                  Text(
                    S.yourTurn,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.seedOf(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (_voiceOn && q.variable) ...[
                    const SizedBox(height: 8),
                    Text(
                      S.voiceVariable,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (_voiceOn && !q.variable && _voiceFailed) ...[
                    const SizedBox(height: 8),
                    Text(
                      S.voiceUnavailable,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (_listening && _partial.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      S.heardYou(_partial),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
                if (_phase == _Phase.awaiting &&
                    _voiceResult != null &&
                    _voiceResult!.verdict == MatchVerdict.correct) ...[
                  const Divider(height: 32),
                  Icon(
                    Icons.check_circle,
                    color: AppColors.successOf(context),
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    S.verdictCorrect,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: AppColors.successOf(context),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    S.heardYou(_partial),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                if (_phase == _Phase.grading && _voiceResult != null) ...[
                  const Divider(height: 32),
                  Text(
                    _voiceResult!.verdict == MatchVerdict.close
                        ? S.verdictClose
                        : S.verdictWrong,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.accentOf(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    S.heardYou(_partial),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                if (_phase == _Phase.grading) ...[
                  const Divider(height: 32),
                  Text(
                    S.officialAnswers,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.seedOf(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          for (final a in _orderedAnswers(q))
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
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (_phase != _Phase.grading) ...[
          if (_voiceOn && !q.variable && !_voiceFailed) ...[
            FilledButton.icon(
              onPressed: _voiceResult != null
                  ? null
                  : () => _toggleListening(q),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: _listening
                    ? AppColors.accentOf(context)
                    : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: Icon(_listening ? Icons.stop : Icons.mic),
              label: Text(_listening ? S.listeningTapStop : S.tapToSpeak),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _hearAnswers,
              icon: const Icon(Icons.hearing),
              label: Text(S.hearOfficialAnswers),
            ),
          ] else
            FilledButton.icon(
              onPressed: _hearAnswers,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.hearing),
              label: Text(S.hearOfficialAnswers),
            ),
        ] else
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
    );
  }

  Widget _pill(ThemeData theme, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _result(ThemeData theme) {
    final passed = _passed!;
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
                  passed ? Icons.emoji_events_outlined : Icons.school_outlined,
                  size: 64,
                  color: passed
                      ? AppColors.successOf(context)
                      : AppColors.seedOf(context),
                ),
                const SizedBox(height: 16),
                Text(
                  passed ? S.youPassed : S.youFailed,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$_correct / ${_index + 1}',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  passed ? S.passMessage : S.failMessage,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () => context.pop(),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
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
