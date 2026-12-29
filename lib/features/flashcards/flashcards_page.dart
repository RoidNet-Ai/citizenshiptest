import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/services/pro_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/store/app_store.dart';
import '../../core/widgets/state_capital_chip.dart';
import '../../core/theme/app_theme.dart';

class FlashcardsPage extends ConsumerStatefulWidget {
  const FlashcardsPage({super.key});

  @override
  ConsumerState<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends ConsumerState<FlashcardsPage> {
  List<Question> _deck = [];
  int _index = 0;
  bool _flipped = false;
  bool _started = false;
  int _known = 0;

  void _start(QuestionBank bank, AppState app) {
    final pool = ProService.limitFree(List<Question>.from(
      app.mode6520 ? bank.starred : bank.questions,
    ))..shuffle(Random());
    _deck = pool;
    _index = 0;
    _flipped = false;
    _known = 0;
    _started = true;
  }

  Future<void> _mark(bool known, QuestionBank bank) async {
    final q = _deck[_index];
    if (known) _known++;
    await ref.read(appProvider.notifier).recordAnswer(bank.version, q.n, known);
    setState(() {
      _index++;
      _flipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final banksAsync = ref.watch(banksProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.flashcards)),
      body: SafeArea(
        child: banksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (banks) {
            final bank = banks[app.testVersion]!;
            if (!_started) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.style_outlined,
                        size: 56,
                        color: AppColors.seedOf(context),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${bank.questions.length} ${S.flashcards.toLowerCase()}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        S.tapToFlip,
                        style: theme.textTheme.bodyMedium?.copyWith(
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
            }
            if (_index >= _deck.length) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.done_all,
                        size: 56,
                        color: AppColors.successOf(context),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        S.deckFinished,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$_known/${_deck.length} ${S.knewIt.toLowerCase()}',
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
                        child: Text(S.restartDeck),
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
            }
            final q = _deck[_index];
            return Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: _index / _deck.length,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(4),
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_index + 1}/${_deck.length}',
                    style: theme.textTheme.labelMedium,
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(() => _flipped = !_flipped),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _flipped
                                ? [AppColors.seed, AppColors.navy]
                                : [
                                    theme.colorScheme.surfaceContainerHighest,
                                    theme.colorScheme.surfaceContainerHigh,
                                  ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: _flipped ? _back(theme, q) : _front(theme, q),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      IconButton(
                        tooltip: S.readAloud,
                        icon: Icon(Icons.volume_up_outlined),
                        onPressed: () => ref
                            .read(ttsProvider)
                            .speak('${q.text}. ${q.answers.join(". ")}'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _mark(false, bank),
                          icon: Icon(
                            Icons.close,
                            color: AppColors.accentOf(context),
                          ),
                          label: Text(S.didntKnow),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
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
                          label: Text(S.knewIt),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.successLight,
                            minimumSize: const Size.fromHeight(50),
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
          },
        ),
      ),
    );
  }

  Widget _front(ThemeData theme, Question q) {
    return Column(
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
        const SizedBox(height: 24),
        Text(
          S.tapToFlip,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _back(ThemeData theme, Question q) {
    // Scrollable when a long official answer list exceeds the card;
    // centered when it fits. The user's pinned answer leads and is starred.
    final app = ref.read(appProvider);
    final preferred = app.preferredAnswers[app.key(app.testVersion, q.n)];
    final translation = ref
        .read(banksProvider)
        .asData
        ?.value[app.testVersion]
        ?.i18n[app.languageCode]?[q.n];
    final ordered = [
      if (preferred != null && q.answers.contains(preferred)) preferred,
      ...q.answers.where((a) => a != preferred),
    ];
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                S.officialAnswers,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 12),
              for (final a in ordered)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 6),
                  child: Text(
                    a == preferred ? '★ $a' : a,
                    textDirection: directionOf(a),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              StateCapitalChip(question: q, dark: true),
              if (q.explanationAr.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  S.arabicExplanation,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  q.explanationAr,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white,
                    height: 1.6,
                  ),
                ),
              ],
              if (translation != null) ...[
                const SizedBox(height: 16),
                const Divider(color: Colors.white24, height: 1),
                const SizedBox(height: 12),
                Text(
                  S.officialTranslation,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  translation.q,
                  textDirection: directionOf(translation.q),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                for (final a in translation.answers)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 4),
                    child: Text(
                      a,
                      textDirection: directionOf(a),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
