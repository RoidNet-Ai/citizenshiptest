import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/random_factory.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/services/tts_service.dart';
import '../../core/theme/app_theme.dart';

/// English reading test practice. In the real interview the officer shows
/// up to 3 sentences and the applicant must read 1 aloud correctly. Every
/// sentence here uses only the official USCIS reading vocabulary.
class ReadingPage extends ConsumerStatefulWidget {
  const ReadingPage({super.key});

  @override
  ConsumerState<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends ConsumerState<ReadingPage> {
  List<String> _sentences = const [];
  int _index = 0;
  int _read = 0;
  bool _started = false;

  Future<void> _load() async {
    final data = await VocabData.load('reading');
    final s = List<String>.from(data.sentences)..shuffle(randomFactory());
    setState(() => _sentences = s);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _grade(bool ok) {
    if (ok) _read++;
    setState(() => _index++);
    if (_index < _sentences.length) _speak();
  }

  void _speak() {
    if (_index < _sentences.length) {
      ref.read(ttsProvider).speak(_sentences[_index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(S.readingTest)),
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
                        Text(S.readThisSentence,
                            style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                        const SizedBox(height: 16),
                        Text(s,
                            textDirection: directionOf(s),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        IconButton(
                          tooltip: S.readAloud,
                          icon: Icon(Icons.volume_up_outlined,
                              color: AppColors.seedOf(context)),
                          onPressed: _speak,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _grade(false),
                        icon: Icon(Icons.refresh,
                            color: AppColors.accentOf(context)),
                        label: Text(S.needsPractice),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _grade(true),
                        icon: const Icon(Icons.check),
                        label: Text(S.iReadIt),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.successLight,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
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
                Icon(Icons.menu_book_outlined,
                    size: 56, color: AppColors.seedOf(context)),
                const SizedBox(height: 16),
                Text(S.readingTest,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Text(S.readingIntro,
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
        );
      },
    );
  }

  Widget _summary(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24),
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
          Text('$_read/${_sentences.length}',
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
    );
  }
}
