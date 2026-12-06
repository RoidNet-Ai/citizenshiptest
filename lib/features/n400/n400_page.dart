import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/services/tts_service.dart';
import '../../core/theme/app_theme.dart';

/// N-400 interview practice. Officers ask questions drawn from the
/// applicant's own N-400 application; this screen walks through the
/// standard topics with the officer's intent for each question, so the
/// user rehearses answering out loud with their real information.
class N400Page extends ConsumerStatefulWidget {
  const N400Page({super.key});

  @override
  ConsumerState<N400Page> createState() => _N400PageState();
}

class _N400PageState extends ConsumerState<N400Page> {
  N400Data? _data;
  String? _part; // null = all parts
  int _index = 0;
  bool _noteVisible = false;

  @override
  void initState() {
    super.initState();
    N400Data.load().then((d) => setState(() => _data = d));
  }

  List<N400Question> get _questions {
    final d = _data;
    if (d == null) return const [];
    if (_part == null) return d.questions;
    return d.questions.where((q) => q.part == _part).toList();
  }

  void _selectPart(String? part) {
    setState(() {
      _part = part;
      _index = 0;
      _noteVisible = false;
    });
  }

  void _step(int delta) {
    final qs = _questions;
    final next = (_index + delta).clamp(0, qs.length - 1);
    setState(() {
      _index = next;
      _noteVisible = false;
    });
    _speak();
  }

  void _speak() {
    final qs = _questions;
    if (_index < qs.length) {
      ref.read(ttsProvider).speak(qs[_index].q);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(S.n400Title)),
      body: SafeArea(
        child: Builder(
          builder: (context) {
            final d = _data;
            if (d == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final qs = _questions;
            final q = qs[_index];
            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(S.allParts),
                          selected: _part == null,
                          onSelected: (_) => _selectPart(null),
                        ),
                      ),
                      for (final p in d.parts)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(p),
                            selected: _part == p,
                            onSelected: (_) => _selectPart(p),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: (_index + 1) / qs.length,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(4),
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('${_index + 1}/${qs.length}',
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
                        Text(q.part,
                            style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                        const SizedBox(height: 12),
                        Text(q.q,
                            textDirection: directionOf(q.q),
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            IconButton(
                              tooltip: S.hearQuestion,
                              icon: Icon(Icons.volume_up_outlined,
                                  color: AppColors.seedOf(context)),
                              onPressed: _speak,
                            ),
                            Expanded(
                              child: Text(S.practiceAnswering,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme
                                          .colorScheme.onSurfaceVariant)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () =>
                        setState(() => _noteVisible = !_noteVisible),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.psychology_alt_outlined,
                                  size: 20,
                                  color: AppColors.seedOf(context)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(S.whyOfficerAsks,
                                    style: theme.textTheme.titleSmall
                                        ?.copyWith(
                                            fontWeight: FontWeight.w700)),
                              ),
                              Icon(
                                _noteVisible
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                          if (_noteVisible) ...[
                            const SizedBox(height: 10),
                            Text(q.note,
                                textDirection: directionOf(q.note),
                                style: theme.textTheme.bodyMedium),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed:
                            _index > 0 ? () => _step(-1) : null,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(S.previousQuestion),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _index < qs.length - 1
                            ? () => _step(1)
                            : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(S.nextQuestion),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(d.note,
                    textDirection: directionOf(d.note),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
              ],
            );
          },
        ),
      ),
    );
  }
}
