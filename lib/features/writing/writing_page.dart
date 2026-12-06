import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/random_factory.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/services/tts_service.dart';
import '../../core/theme/app_theme.dart';

/// English writing test practice. In the real interview the officer reads
/// up to 3 sentences aloud and the applicant must write 1 correctly. Every
/// sentence here uses only the official USCIS writing vocabulary.
class WritingPage extends ConsumerStatefulWidget {
  const WritingPage({super.key});

  @override
  ConsumerState<WritingPage> createState() => _WritingPageState();
}

class _WritingPageState extends ConsumerState<WritingPage> {
  final _controller = TextEditingController();
  List<String> _sentences = const [];
  Map<String, String> _alternates = const {};
  int _index = 0;
  int _correct = 0;
  bool _started = false;
  bool _checked = false;

  Future<void> _load() async {
    final data = await VocabData.load('writing');
    final s = List<String>.from(data.sentences)..shuffle(randomFactory());
    setState(() {
      _sentences = s;
      _alternates = data.digitAlternates();
    });
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _normalize(String s) => VocabData.normalizeWriting(s, _alternates);

  bool get _matches =>
      _checked &&
      _index < _sentences.length &&
      _normalize(_controller.text) == _normalize(_sentences[_index]);

  void _check() {
    if (_normalize(_controller.text) == _normalize(_sentences[_index])) {
      _correct++;
    }
    setState(() => _checked = true);
  }

  void _next() {
    _controller.clear();
    setState(() {
      _index++;
      _checked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(S.writingTest)),
      body: SafeArea(
        child: Builder(
          builder: (context) {
            if (_sentences.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!_started) return _intro(theme);
            if (_index >= _sentences.length) return _summary(theme);
            final s = _sentences[_index];
            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: _index / _sentences.length,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(4),
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('${_index + 1}/${_sentences.length}',
                        style: theme.textTheme.labelLarge),
                  ],
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text(S.listenAndWrite,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        FilledButton.tonalIcon(
                          onPressed: () => ref.read(ttsProvider).speak(s),
                          icon: const Icon(Icons.volume_up_outlined),
                          label: Text(S.playSentence),
                          style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14))),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _controller,
                  enabled: !_checked,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: S.typeWhatYouHear,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 16),
                if (!_checked)
                  FilledButton(
                    onPressed: _check,
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14))),
                    child: Text(S.checkAnswer),
                  )
                else ...[
                  Card(
                    color: _matches
                        ? AppColors.successLight.withValues(alpha: 0.12)
                        : AppColors.accentOf(context).withValues(alpha: 0.08),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _matches ? S.correct : S.notQuite,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: _matches
                                  ? AppColors.successOf(context)
                                  : AppColors.accentOf(context),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(S.officialAnswers,
                              style: theme.textTheme.labelMedium?.copyWith(
                                  color:
                                      theme.colorScheme.onSurfaceVariant)),
                          const SizedBox(height: 4),
                          Text(s,
                              textDirection: directionOf(s),
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _next,
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14))),
                    child: Text(_index + 1 >= _sentences.length
                        ? S.finish
                        : S.nextQuestion),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _intro(ThemeData theme) {
    // Centered when it fits, scrollable when large text makes it taller
    // than the viewport (1.3x text scale).
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
          Icon(Icons.edit_note, size: 56, color: AppColors.seedOf(context)),
          const SizedBox(height: 16),
          Text(S.writingTest,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text(S.writingIntro,
              textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: () => setState(() => _started = true),
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14))),
            child: Text(S.getStarted),
          ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summary(ThemeData theme) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
          Icon(Icons.emoji_events_outlined,
              size: 56, color: AppColors.successOf(context)),
          const SizedBox(height: 16),
          Text(S.sessionComplete,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('$_correct/${_sentences.length}',
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: () => context.pop(),
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14))),
            child: Text(S.finish),
          ),
            ],
          ),
        ),
      ),
    );
  }
}
