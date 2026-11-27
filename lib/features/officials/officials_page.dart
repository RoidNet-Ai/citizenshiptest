import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/store/app_store.dart';

/// Honest handling of answers that change: show the federal officials from
/// the USCIS update page with its date, the user's state capital, and links
/// to the official sources for everything that varies by state or election.
class OfficialsPage extends ConsumerWidget {
  const OfficialsPage({super.key});

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final statesAsync = ref.watch(statesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(S.officialsTitle)),
      body: SafeArea(
        child: statesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (states) {
            UsState? mine;
            for (final s in states) {
              if (s.code == app.stateCode) mine = s;
            }
            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
              children: [
                Text(S.officialsIntro, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 16),
                Text(
                  S.federalNow,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Card(
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(S.president),
                        trailing: Text(
                          'Donald J. Trump',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        title: Text(S.vicePresident),
                        trailing: Text(
                          'JD Vance',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        title: Text(S.speaker),
                        trailing: Text(
                          'Mike Johnson',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        title: Text(S.chiefJustice),
                        trailing: Text(
                          'John Roberts',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  S.inYourState,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                if (mine == null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        S.chooseStateFirst,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else ...[
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          title: Text(mine.name),
                          subtitle: mine.territory
                              ? Text(
                                  mine.code == 'DC'
                                      ? S.dcNote
                                      : S.territoryNote,
                                )
                              : null,
                        ),
                        if (!mine.territory) ...[
                          const Divider(height: 1, indent: 16, endIndent: 16),
                          ListTile(
                            title: const Text(S.stateCapital),
                            trailing: Text(
                              mine.capital,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!mine.territory) ...[
                    _linkCard(
                      theme,
                      S.yourSenators,
                      'senate.gov',
                      () => _open(AppConfig.senateUrl),
                    ),
                    _linkCard(
                      theme,
                      S.yourRepresentative,
                      'house.gov',
                      () => _open(AppConfig.houseUrl),
                    ),
                    _linkCard(
                      theme,
                      S.yourGovernor,
                      'usa.gov',
                      () => _open(AppConfig.governorsUrl),
                    ),
                  ] else ...[
                    _linkCard(
                      theme,
                      S.yourRepresentative,
                      'house.gov',
                      () => _open(AppConfig.houseUrl),
                    ),
                    _linkCard(
                      theme,
                      S.yourGovernor,
                      'usa.gov',
                      () => _open(AppConfig.governorsUrl),
                    ),
                  ],
                ],
                const SizedBox(height: 20),
                _linkCard(
                  theme,
                  S.officialUpdates,
                  'uscis.gov',
                  () => _open(AppConfig.uscisTestUpdatesUrl),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _linkCard(
    ThemeData theme,
    String title,
    String host,
    VoidCallback onTap,
  ) {
    return Card(
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('${S.checkAt} $host'),
        trailing: const Icon(Icons.open_in_new, size: 20),
        onTap: onTap,
      ),
    );
  }
}
