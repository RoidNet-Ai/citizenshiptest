import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/strings.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';

class GuideStep {
  const GuideStep({
    required this.n,
    required this.title,
    required this.body,
    required this.source,
  });

  final int n;
  final String title;
  final String body;
  final String source;
}

class Guide {
  const Guide({
    required this.title,
    required this.intro,
    required this.feesNote,
    required this.steps,
  });

  final String title;
  final String intro;
  final String feesNote;
  final List<GuideStep> steps;
}

/// The 10-step naturalization guide, summarized from official USCIS pages
/// (each step keeps its source URL). English and Arabic assets ship today;
/// other UI languages read the English asset until their translation lands.
/// Locales with a shipped guide translation; everything else reads English.
const guideLocales = {'ar', 'es', 'zh', 'zh-Hant', 'vi', 'tl', 'hi'};

final guideProvider = FutureProvider<Guide>((ref) async {
  final lang = ref.watch(appProvider).languageCode;
  final path = guideLocales.contains(lang)
      ? 'assets/data/guide_${lang.replaceAll('-', '_').toLowerCase()}.json'
      : 'assets/data/guide_en.json';
  final raw = jsonDecode(await rootBundle.loadString(path));
  return Guide(
    title: raw['title'] as String,
    intro: raw['intro'] as String,
    feesNote: raw['feesNote'] as String,
    steps: [
      for (final s in raw['steps'] as List)
        GuideStep(
          n: s['n'] as int,
          title: s['title'] as String,
          body: s['body'] as String,
          source: s['source'] as String,
        ),
    ],
  );
});

class GuidePage extends ConsumerWidget {
  const GuidePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final guide = ref.watch(guideProvider);
    return Scaffold(
      appBar: AppBar(title: Text(S.processGuide)),
      body: guide.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (g) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              g.title,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(g.intro, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            for (final s in g.steps) _stepCard(theme, s),
            Card(
              color: AppColors.seedOf(context).withValues(alpha: 0.08),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.payments_outlined,
                        color: AppColors.seedOf(context)),
                    const SizedBox(width: 10),
                    Expanded(
                      child:
                          Text(g.feesNote, style: theme.textTheme.bodySmall),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _stepCard(ThemeData theme, GuideStep s) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 14, child: Text('${s.n}')),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.title,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(s.body, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 6),
            InkWell(
              onTap: () => launchUrl(Uri.parse(s.source),
                  mode: LaunchMode.externalApplication),
              child: Text(
                'uscis.gov',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
