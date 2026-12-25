import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/services/ad_service.dart';
import '../../core/services/app_update_service.dart';
import '../../core/services/pro_service.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../paywall/paywall_page.dart';

import '../../core/widgets/roidnet_settings_section.dart';
import '../../core/clock.dart';
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final store = ref.read(appProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(S.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            _header(theme, S.proSection),
            Card(
              child: ValueListenableBuilder<bool>(
                valueListenable: ProService.proNotifier,
                builder: (context, isPro, _) {
                  if (isPro) {
                    return ListTile(
                      leading: Icon(
                        Icons.workspace_premium,
                        color: AppColors.seedOf(context),
                      ),
                      title: Text(S.proActive),
                      subtitle: _ProExpiryText(),
                    );
                  }
                  return Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.workspace_premium_outlined,
                          color: AppColors.seedOf(context),
                        ),
                        title: Text(S.upgradeToPro),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => PaywallPage.show(
                          context,
                          source: 'settings',
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.history),
                        title: Text(S.restorePurchases),
                        onTap: () async {
                          final ok = await ProService.restore();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok ? S.proActive : S.restoreNoneFound,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
            _header(theme, S.testSection),
            Card(
              child: Column(
                children: [
                  RadioGroup<String>(
                    groupValue: app.testVersion,
                    onChanged: (v) => store.setTestVersion(v!),
                    child: Column(
                      children: [
                        RadioListTile<String>(
                          title: Text(S.test2025),
                          subtitle: Text(S.n400FiledOnAfterSub),
                          value: '2025',
                        ),
                        RadioListTile<String>(
                          title: Text(S.test2008),
                          subtitle: Text(S.n400FiledBeforeSub),
                          value: '2008',
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  SwitchListTile(
                    title: Text(S.mode6520label),
                    subtitle: Text(S.mode6520sub),
                    value: app.mode6520,
                    onChanged: store.setMode6520,
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _stateTile(context, ref, app),
                ],
              ),
            ),
            _header(theme, S.displaySection),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.language_outlined),
                    title: Text(S.appLanguage),
                    trailing: Text(
                      S.languageNames[app.languageCode] ?? 'English',
                      style: TextStyle(
                        color: AppColors.accentOf(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () => _pickLanguage(context, store, app),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    title: Text(S.themeLabel),
                    trailing: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'system',
                          icon: Icon(Icons.brightness_auto, size: 18),
                        ),
                        ButtonSegment(
                          value: 'light',
                          icon: Icon(Icons.light_mode, size: 18),
                        ),
                        ButtonSegment(
                          value: 'dark',
                          icon: Icon(Icons.dark_mode, size: 18),
                        ),
                      ],
                      selected: {app.themeCode},
                      onSelectionChanged: (s) => store.setThemeCode(s.first),
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    title: Text(S.textSize),
                    // Full-width under the title: at 1.3x text scale the
                    // four labels no longer fit the trailing slot.
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: SegmentedButton<double>(
                        segments: const [
                          ButtonSegment(value: 0.9, label: Text('A-')),
                          ButtonSegment(value: 1.0, label: Text('A')),
                          ButtonSegment(value: 1.15, label: Text('A+')),
                          ButtonSegment(value: 1.3, label: Text('A++')),
                        ],
                        selected: {app.textScale},
                        onSelectionChanged: (s) => store.setTextScale(s.first),
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    title: Text(S.speechRate),
                    subtitle: Slider(
                      value: app.ttsRate,
                      min: 0.3,
                      max: 0.7,
                      divisions: 8,
                      onChanged: store.setTtsRate,
                    ),
                    trailing: Icon(Icons.record_voice_over_outlined),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    title: Text(S.voice),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: SegmentedButton<String>(
                        segments: [
                          ButtonSegment(
                              value: 'female',
                              icon: const Icon(Icons.female),
                              label: Text(S.voiceFemale)),
                          ButtonSegment(
                              value: 'male',
                              icon: const Icon(Icons.male),
                              label: Text(S.voiceMale)),
                        ],
                        selected: {app.voiceGender},
                        onSelectionChanged: (s) =>
                            store.setVoiceGender(s.first),
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.event_outlined),
                    title: Text(S.interviewDateTitle),
                    subtitle: Text(app.interviewDate.isEmpty
                        ? S.interviewDateEmpty
                        : app.interviewDate),
                    trailing: app.interviewDate.isEmpty
                        ? null
                        : IconButton(
                            tooltip: S.interviewClear,
                            icon: const Icon(Icons.clear),
                            onPressed: () => store.setInterviewDate(''),
                          ),
                    onTap: () async {
                      final now = AppClock.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: app.interviewDate.isEmpty
                            ? now
                            : (DateTime.tryParse(app.interviewDate) ?? now),
                        firstDate: now,
                        lastDate: DateTime(now.year + 3),
                      );
                      if (picked == null) return;
                      final iso =
                          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                      await store.setInterviewDate(iso);
                    },
                  ),
                ],
              ),
            ),
            _header(theme, S.dataSection),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: AppColors.accentOf(context),
                ),
                title: Text(S.resetProgress),
                onTap: () => _confirmReset(context, store),
              ),
            ),
            _header(theme, S.aboutSection),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.ios_share),
                    title: Text(S.shareApp),
                    // iPad: sharePositionOrigin anchors the popover,
                    // without it the share sheet crashes the app.
                    onTap: () {
                      final box = context.findRenderObject() as RenderBox?;
                      SharePlus.instance.share(
                        ShareParams(
                          text: '${S.shareText}${Platform.isIOS ? AppConfig.appStoreUrl : AppConfig.playStoreUrl}',
                          sharePositionOrigin: box != null
                              ? box.localToGlobal(Offset.zero) & box.size
                              : null,
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.star_outline_rounded),
                    title: Text(S.rateApp),
                    onTap: () =>
                        InAppReview.instance.openStoreListing(),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.mail_outline),
                    title: Text(S.feedback),
                    onTap: () => _open(
                      'mailto:${AppConfig.supportEmail}?subject=${Uri.encodeComponent(S.feedbackSubject)}',
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.system_update_alt),
                    title: Text(S.checkForUpdates),
                    onTap: () => AppUpdateService.instance
                        .checkForUpdates(context, isManualCheck: true),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(S.privacyPolicy),
                    onTap: () => _open(AppConfig.privacyPolicyUrl),
                  ),
                  // UMP consent revocation: visible only where the consent
                  // framework requires offering privacy options (EEA/UK).
                  if (AppConfig.adsEnabled)
                    FutureBuilder<bool>(
                      future: AdService.isConsentPrivacySettingsRequired,
                      builder: (context, snap) {
                        if (snap.data != true) {
                          return const SizedBox.shrink();
                        }
                        return Column(
                          children: [
                            const Divider(height: 1, indent: 16, endIndent: 16),
                            ListTile(
                              leading: const Icon(Icons.tune_outlined),
                              title: Text(S.adsPrivacyOptions),
                              onTap: () =>
                                  AdService.showConsentRevocationForm(context),
                            ),
                          ],
                        );
                      },
                    ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(S.termsOfUse),
                    onTap: () => _open(AppConfig.termsOfUseUrl),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.gavel_outlined),
                    title: Text(S.disclaimerEntry),
                    onTap: () => _showSources(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const _VersionFooter(),
          const SizedBox(height: 12),
          RoidnetSettingsSection(skip: {'feedback', 'privacy', 'rate', 'share', 'terms'}),
        ],
        ),
      ),
    );
  }

  Widget _header(ThemeData theme, String label) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 8),
    child: Text(
      label.toUpperCase(),
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _stateTile(BuildContext context, WidgetRef ref, AppState app) {
    final statesAsync = ref.watch(statesProvider);
    return statesAsync.when(
      loading: () => const ListTile(title: Text('...')),
      error: (e, _) => ListTile(title: Text('$e')),
      data: (states) {
        final current = app.stateCode.isEmpty
            ? null
            : states.where((s) => s.code == app.stateCode).firstOrNull;
        return ListTile(
          title: Text(S.stateOfResidence),
          // Full-width under the title: an unbounded DropdownMenu in the
          // trailing slot consumes the whole tile width and trips the
          // ListTile layout assertion at large text scales.
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: DropdownMenu<String>(
              width: double.infinity,
              initialSelection: current?.code,
              hintText: 'Select',
              onSelected: (v) =>
                  ref.read(appProvider.notifier).setStateCode(v ?? ''),
              dropdownMenuEntries: [
                for (final s in states)
                  DropdownMenuEntry(value: s.code, label: s.name),
              ],
            ),
          ),
        );
      },
    );
  }

  void _pickLanguage(BuildContext context, AppStore store, AppState app) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final code in S.supportedCodes)
              ListTile(
                title: Text(S.languageNames[code] ?? code),
                trailing: app.languageCode == code
                    ? Icon(
                        Icons.check_circle,
                        color: AppColors.accentOf(sheetContext),
                      )
                    : null,
                onTap: () {
                  store.setLanguageCode(code);
                  Navigator.of(sheetContext).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, AppStore store) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.resetProgress),
        content: Text(S.resetConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.reset),
          ),
        ],
      ),
    );
    if (ok == true) await store.resetProgress();
  }

  void _showSources(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.disclaimerEntry,
              style: Theme.of(ctx).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(S.sourcesBody),
            const SizedBox(height: 12),
            const Text(
              'Sources: uscis.gov (M-1778, 100q)',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// Version footer. Seven taps open the AdMob ad inspector (RoidNet standard).
class _VersionFooter extends StatefulWidget {
  const _VersionFooter();

  @override
  State<_VersionFooter> createState() => _VersionFooterState();
}

class _VersionFooterState extends State<_VersionFooter> {
  int _taps = 0;

  void _onTap() {
    if (!AppConfig.adsEnabled) return;
    _taps++;
    if (_taps >= 7) {
      _taps = 0;
      AdService.openAdInspector();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snap) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            '${S.version} ${snap.data?.version ?? ''} · ${AppConfig.developerName}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows the active pass expiry ("Pro until DATE") under the Pro status
/// tile. Lifetime/yearly Pro has no pass expiry: renders nothing then.
class _ProExpiryText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DateTime?>(
      future: ProService.activePassExpiry(),
      builder: (context, snap) {
        final expiry = snap.data;
        if (expiry == null) return const SizedBox.shrink();
        final d =
            '${expiry.year.toString().padLeft(4, '0')}-${expiry.month.toString().padLeft(2, '0')}-${expiry.day.toString().padLeft(2, '0')}';
        return Text(S.proPassUntil(d));
      },
    );
  }
}
