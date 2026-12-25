import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../paywall/paywall_page.dart';
import '../../core/clock.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int _step = 0;
  String _testVersion = '2025';
  bool _mode6520 = false;
  String _stateCode = '';
  int _dailyGoal = 20;
  String _interviewDate = ''; // yyyy-mm-dd, '' = not set

  void _next() => setState(() => _step++);
  void _back() => setState(() => _step--);

  Future<void> _finish() async {
    final store = ref.read(appProvider.notifier);
    await store.setDailyGoal(_dailyGoal);
    await store.setInterviewDate(_interviewDate);
    await store.completeOnboarding(
      testVersion: _testVersion,
      mode6520: _mode6520,
      stateCode: _stateCode,
    );
    if (!mounted) return;
    // Value onboarding ends with the full-screen paywall (closable via X).
    await PaywallPage.show(context, source: 'onboarding');
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final steps = [
      _welcome(),
      _filingDate(),
      _senior(),
      _statePicker(),
      _goal(),
      _disclaimer(),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (_step > 0)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _back,
                  icon: Icon(Icons.arrow_back),
                  label: Text(S.back),
                ),
              ),
            Expanded(
              child: _step == 0
                  ? steps[_step]
                  : SingleChildScrollView(child: steps[_step]),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  steps.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _step ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _step
                          ? AppColors.seedOf(context)
                          : Theme.of(context).colorScheme.outline
                                .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcome() {
    final theme = Theme.of(context);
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
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.navy, AppColors.seed],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Icon(
                    Icons.star_rounded,
                    color: Colors.white,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  S.welcomeTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  S.welcomeBody,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 36),
                FilledButton(
                  onPressed: _next,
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

  Widget _filingDate() {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.filingDateTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          _option(
            title: S.filedOnAfter,
            subtitle: S.whichTest2025,
            selected: _testVersion == '2025',
            onTap: () => setState(() => _testVersion = '2025'),
          ),
          const SizedBox(height: 12),
          _option(
            title: S.filedBefore,
            subtitle: S.whichTest2008,
            selected: _testVersion == '2008',
            onTap: () => setState(() => _testVersion = '2008'),
          ),
          const SizedBox(height: 12),
          Text(
            S.notSureNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _next,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(S.next),
          ),
        ],
      ),
    );
  }

  Widget _senior() {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.seniorTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            S.seniorNote,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          _option(
            title: 'Yes',
            subtitle: S.mode6520sub,
            selected: _mode6520,
            onTap: () => setState(() => _mode6520 = true),
          ),
          const SizedBox(height: 12),
          _option(
            title: 'No',
            subtitle: '',
            selected: !_mode6520,
            onTap: () => setState(() => _mode6520 = false),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _next,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(S.next),
          ),
        ],
      ),
    );
  }

  Widget _statePicker() {
    final theme = Theme.of(context);
    final statesAsync = ref.watch(statesProvider);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.stateTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            S.stateNote,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          statesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('$e'),
            data: (states) => DropdownMenu<String>(
              initialSelection: _stateCode.isEmpty ? null : _stateCode,
              hintText: 'Select',
              width: MediaQuery.of(context).size.width - 48,
              menuHeight: 420,
              onSelected: (v) => setState(() => _stateCode = v ?? ''),
              dropdownMenuEntries: [
                for (final s in states)
                  DropdownMenuEntry(value: s.code, label: s.name),
              ],
            ),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () {
              setState(() => _stateCode = '');
              _next();
            },
            child: Text(S.skip),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _next,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(S.next),
          ),
        ],
      ),
    );
  }

  Widget _goal() {
    final theme = Theme.of(context);
    String fmt(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.flag_outlined,
            size: 44,
            color: AppColors.seedOf(context),
          ),
          const SizedBox(height: 16),
          Text(
            S.goalTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(S.goalSubtitle, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          for (final g in const [10, 20, 30]) ...[
            _option(
              title: S.questionsPerDay(g),
              subtitle: '',
              selected: _dailyGoal == g,
              onTap: () => setState(() => _dailyGoal = g),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
          Text(
            S.interviewDateTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(S.interviewDateHint, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.event_outlined),
            label: Text(
              _interviewDate.isEmpty ? S.interviewDateTitle : _interviewDate,
            ),
            onPressed: () async {
              final now = AppClock.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: now.add(const Duration(days: 60)),
                firstDate: now,
                lastDate: now.add(const Duration(days: 730)),
              );
              if (picked != null) {
                setState(() => _interviewDate = fmt(picked));
              }
            },
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _next,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(S.next),
          ),
        ],
      ),
    );
  }

  Widget _disclaimer() {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: 44,
            color: AppColors.seedOf(context),
          ),
          const SizedBox(height: 16),
          Text(
            S.disclaimerTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(S.disclaimerBody, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _finish,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(S.agreeContinue),
          ),
        ],
      ),
    );
  }

  Widget _option({
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.seedOf(context) : scheme.outline,
            width: selected ? 2 : 1,
          ),
          color: selected
              ? AppColors.seedOf(context).withValues(alpha: 0.08)
              : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.seedOf(context) : scheme.onSurface,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
