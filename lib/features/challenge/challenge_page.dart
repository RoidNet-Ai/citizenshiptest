import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/random_factory.dart';
import '../../core/engine/distractors.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/pro_gate.dart';

/// Challenge tier (Pro): sudden-death streak run. One wrong answer or a
/// 15-second timeout ends the run; the score is the correct-answer streak.
/// Harder than practice by design: timer pressure, no explanations
/// mid-run, and no second chances.
class ChallengePage extends ConsumerStatefulWidget {
  const ChallengePage({super.key});

  @override
  ConsumerState<ChallengePage> createState() => _ChallengePageState();
}

class _ChallengePageState extends ConsumerState<ChallengePage> {
  static const _secondsPerQuestion = 15;

  List<Question> _pool = [];
  List<String> _options = const [];
  int _index = 0;
  int _streak = 0;
  int _best = 0;
  bool _started = false;
  bool _over = false;
  bool _newBest = false;
  double _fractionLeft = 1;
  Timer? _timer;

  String get _bestKey => 'challengeBest:${ref.read(appProvider).testVersion}';

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _best = prefs.getInt(_bestKey) ?? 0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start(QuestionBank bank, AppState app) {
    _pool = List<Question>.from(
      app.mode6520 ? bank.starred : bank.questions,
    )..shuffle(randomFactory());
    _streak = 0;
    _over = false;
    _newBest = false;
    _started = true;
    _deal(bank);
  }

  void _deal(QuestionBank bank) {
    final q = _pool[_index % _pool.length];
    _options = buildOptions(q, bank, random: randomFactory())
        .toList()
      ..shuffle(randomFactory());
    _fractionLeft = 1;
    _timer?.cancel();
    const tick = Duration(milliseconds: 100);
    var elapsedMs = 0;
    _timer = Timer.periodic(tick, (t) {
      elapsedMs += tick.inMilliseconds;
      final left = 1 - elapsedMs / (_secondsPerQuestion * 1000);
      if (left <= 0) {
        t.cancel();
        _endRun();
      } else if (mounted) {
        setState(() => _fractionLeft = left);
      }
    });
    setState(() {});
  }

  Future<void> _answer(String option, QuestionBank bank) async {
    if (_over) return;
    final q = _pool[_index % _pool.length];
    if (option == q.answers.first) {
      _streak++;
      _index++;
      await ref
          .read(appProvider.notifier)
          .recordAnswer(bank.version, q.n, true);
      if (!mounted) return;
      _deal(bank);
    } else {
      await ref
          .read(appProvider.notifier)
          .recordAnswer(bank.version, q.n, false);
      _endRun();
    }
  }

  Future<void> _endRun() async {
    _timer?.cancel();
    final isBest = _streak > _best;
    if (isBest) {
      _best = _streak;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_bestKey, _best);
    }
    if (!mounted) return;
    setState(() {
      _over = true;
      _newBest = isBest && _streak > 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final banksAsync = ref.watch(banksProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.challengeMode)),
      body: SafeArea(
        child: ProGate(
          source: 'challenge',
          child: banksAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (banks) {
              final bank = banks[app.testVersion]!;
              if (_over) return _result(theme, bank, app);
              if (!_started) return _intro(theme);
              return _question(theme, bank);
            },
          ),
        ),
      ),
    );
  }

  Widget _intro(ThemeData theme) {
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
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.navy, AppColors.seed],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: const Icon(Icons.bolt, color: Colors.white, size: 52),
                ),
                const SizedBox(height: 24),
                Text(
                  S.challengeMode,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  S.challengeRules,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                Text(
                  S.challengeBest(_best),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.seedOf(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    final app = ref.read(appProvider);
                    final banks = ref.read(banksProvider).value;
                    if (banks != null) _start(banks[app.testVersion]!, app);
                  },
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

  Widget _question(ThemeData theme, QuestionBank bank) {
    final q = _pool[_index % _pool.length];
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _fractionLeft,
                    minHeight: 6,
                    backgroundColor:
                        theme.colorScheme.outline.withValues(alpha: 0.25),
                    color: _fractionLeft > 0.3
                        ? AppColors.seedOf(context)
                        : AppColors.accentOf(context),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$_streak',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.seedOf(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                q.text,
                textDirection: directionOf(q.text),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final option in _options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OutlinedButton(
                onPressed: () => _answer(option, bank),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  alignment: AlignmentDirectional.centerStart,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  option,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _result(ThemeData theme, QuestionBank bank, AppState app) {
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
                  _newBest ? Icons.emoji_events : Icons.bolt,
                  size: 72,
                  color: _newBest
                      ? AppColors.warningOf(context)
                      : AppColors.seedOf(context),
                ),
                const SizedBox(height: 16),
                Text(
                  S.challengeOverTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  S.challengeScore(_streak),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                if (_newBest) ...[
                  const SizedBox(height: 8),
                  Text(
                    S.challengeNewBest,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.warningOf(context),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  S.challengeBest(_best),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _start(bank, app),
                  icon: const Icon(Icons.replay),
                  label: Text(S.playAgain),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
