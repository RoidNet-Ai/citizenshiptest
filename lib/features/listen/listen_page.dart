import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/services/tts_service.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/official_translation_block.dart';
import '../../core/widgets/pro_gate.dart';

/// Listen mode: hands-free playback of the whole question bank. The real
/// interview is spoken, so hearing every question and its official answers
/// builds the listening comprehension the interview needs.
class ListenPage extends ConsumerStatefulWidget {
  const ListenPage({super.key});

  @override
  ConsumerState<ListenPage> createState() => _ListenPageState();
}

class _ListenPageState extends ConsumerState<ListenPage> {
  static const _rates = [0.35, 0.45, 0.55];
  static const _rateLabels = ['Slow', 'Normal', 'Fast'];

  List<Question> _questions = const [];
  int _index = 0;
  int _rateIdx = 1;
  bool _playing = false;
  bool _started = false;
  Timer? _gap;

  late final TtsService _tts;

  @override
  void initState() {
    super.initState();
    _tts = ref.read(ttsProvider);
  }

  @override
  void dispose() {
    _gap?.cancel();
    _tts.stop();
    super.dispose();
  }

  Future<void> _playCurrent() async {
    if (!_playing || _index >= _questions.length) return;
    final q = _questions[_index];
    await _tts.setRate(_rates[_rateIdx]);
    if (!mounted || !_playing) return;
    await _tts.speak(q.text);
    if (!mounted || !_playing) return;
    final done = Completer<void>();
    _gap = Timer(const Duration(milliseconds: 500), done.complete);
    await done.future;
    if (!mounted || !_playing) return;
    _tts.speak(
      q.answers.join('. '),
      onDone: () {
        if (!mounted || !_playing) return;
        if (_index < _questions.length - 1) {
          setState(() => _index++);
          _playCurrent();
        } else {
          setState(() => _playing = false);
        }
      },
    );
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _playCurrent();
    } else {
      _tts.stop();
    }
  }

  void _jump(int delta) {
    final next = (_index + delta).clamp(0, _questions.length - 1);
    _tts.stop();
    setState(() => _index = next);
    if (_playing) _playCurrent();
  }

  void _cycleRate() {
    setState(() => _rateIdx = (_rateIdx + 1) % _rates.length);
    _tts.setRate(_rates[_rateIdx]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final banksAsync = ref.watch(banksProvider);
    return Scaffold(
      appBar: AppBar(title: Text(S.listenTitle)),
      body: SafeArea(
        child: ProGate(
          source: 'listen',
          child: banksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (banks) {
            if (_questions.isEmpty) {
              _questions = banks[app.testVersion]!.questions;
            }
            if (!_started) return _intro(theme);
            final q = _questions[_index];
            final translation = banks[app.testVersion]
                ?.i18n[app.languageCode]?[q.n];
            final atEnd = !_playing && _index >= _questions.length - 1;
            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: (_index + 1) / _questions.length,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(4),
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('${_index + 1}/${_questions.length}',
                        style: theme.textTheme.labelLarge),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(q.section,
                            style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                        const SizedBox(height: 12),
                        Text(q.text,
                            textDirection: directionOf(q.text),
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 16),
                        Text(S.officialAnswers,
                            style: theme.textTheme.labelMedium?.copyWith(
                                color: AppColors.seedOf(context))),
                        const SizedBox(height: 6),
                        for (final a in q.answers)
                          Padding(
                            padding:
                                const EdgeInsetsDirectional.only(bottom: 4),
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
                        if (translation != null) ...[
                          const SizedBox(height: 12),
                          OfficialTranslationBlock(translation: translation),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (atEnd)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 12),
                    child: Text(S.listenFinished,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.successOf(context),
                            fontWeight: FontWeight.w600)),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: S.previousQuestion,
                      iconSize: 32,
                      onPressed: _index > 0 ? () => _jump(-1) : null,
                      icon: const Icon(Icons.skip_previous_outlined),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: _togglePlay,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(140, 56),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28)),
                      ),
                      child: Icon(
                          _playing ? Icons.pause : Icons.play_arrow,
                          size: 32),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      tooltip: S.nextQuestion,
                      iconSize: 32,
                      onPressed: _index < _questions.length - 1
                          ? () => _jump(1)
                          : null,
                      icon: const Icon(Icons.skip_next_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Center(
                  child: ActionChip(
                    avatar: const Icon(Icons.speed, size: 18),
                    label: Text(
                        '${S.speechSpeed}: ${_rateLabels[_rateIdx]}'),
                    onPressed: _cycleRate,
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
                Icon(Icons.headphones_outlined,
                    size: 56, color: AppColors.seedOf(context)),
                const SizedBox(height: 16),
                Text(S.listenTitle,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Text(S.listenIntro,
                    textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: () {
                    setState(() {
                      _started = true;
                      _playing = true;
                    });
                    _playCurrent();
                  },
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                  icon: const Icon(Icons.play_arrow),
                  label: Text(S.playAll),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
