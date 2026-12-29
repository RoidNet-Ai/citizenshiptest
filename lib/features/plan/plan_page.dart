import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../core/l10n/strings.dart';
import '../../core/services/reminder_service.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/dates.dart';

/// Personal study plan built from the real interview date.
///
/// Pick the date and the app does the math: how many new questions a day
/// finish the bank on time, how many weak questions to review, reading
/// and writing every day, and when to take a spoken mock interview
/// (weekly, then daily in the last 3 days). The date is editable and
/// deletable with clear text buttons; progress is never touched.
class PlanPage extends ConsumerWidget {
  const PlanPage({super.key});

  static const _goals = [10, 20, 30];

  Future<void> _pickDate(BuildContext context, WidgetRef ref) async {
    final app = ref.read(appProvider);
    final now = AppClock.now();
    final current = DateTime.tryParse(app.interviewDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: (current != null && current.isAfter(now))
          ? current
          : now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked == null) return;
    final iso =
        '${picked.year.toString().padLeft(4, '0')}-'
        '${picked.month.toString().padLeft(2, '0')}-'
        '${picked.day.toString().padLeft(2, '0')}';
    await ref.read(appProvider.notifier).setInterviewDate(iso);
  }

  Future<void> _deleteDate(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(S.planDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.planDeleteDate),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(appProvider.notifier).setInterviewDate('');
    }
  }

  Future<void> _onReminderToggle(
    BuildContext context,
    WidgetRef ref,
    bool enable,
  ) async {
    final app = ref.read(appProvider);
    final service = ref.read(reminderServiceProvider);
    if (enable) {
      final granted = await service.requestPermission();
      if (!granted) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(S.reminderDenied)));
        }
        return;
      }
      await ref
          .read(appProvider.notifier)
          .setReminder(true, app.reminderMinutes);
      await service.scheduleDaily(app.reminderMinutes, app.dailyGoal);
    } else {
      await ref
          .read(appProvider.notifier)
          .setReminder(false, app.reminderMinutes);
      await service.cancel();
    }
  }

  Future<void> _pickTime(BuildContext context, WidgetRef ref) async {
    final app = ref.read(appProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: app.reminderMinutes ~/ 60,
        minute: app.reminderMinutes % 60,
      ),
    );
    if (picked == null) return;
    final minutes = picked.hour * 60 + picked.minute;
    await ref.read(appProvider.notifier).setReminder(true, minutes);
    if (app.reminderEnabled) {
      await ref
          .read(reminderServiceProvider)
          .scheduleDaily(minutes, app.dailyGoal);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final banks = ref.watch(banksProvider).asData?.value;
    final time = TimeOfDay(
      hour: app.reminderMinutes ~/ 60,
      minute: app.reminderMinutes % 60,
    );
    final days = daysUntil(app.interviewDate, AppClock.now());

    // Plan math from real progress: unmastered questions spread over the
    // days left (today counts), weak questions reviewed daily.
    var remaining = 0;
    var weak = 0;
    if (banks != null) {
      final bank = banks[app.testVersion]!;
      final pool = app.mode6520 ? bank.starred : bank.questions;
      remaining = pool.length - app.masteredCount(app.testVersion, pool);
      weak = pool.where((q) {
        final k = app.key(app.testVersion, q.n);
        return (app.wrongCounts[k] ?? 0) > (app.correctCounts[k] ?? 0);
      }).length;
    }
    final studyDays = days == null ? null : math.max(1, days);
    final perDay = (studyDays == null || remaining == 0)
        ? 0
        : math.max(1, (remaining / studyDays).ceil());
    final reviewToday = math.min(weak, 10);
    // Mock interview: today in the last 3 days, otherwise weekly cadence
    // counting back from the interview date.
    final mockIn = days == null ? null : (days <= 3 ? 0 : days % 7);

    return Scaffold(
      appBar: AppBar(title: Text(S.studyPlan)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            Card(
              color: AppColors.star.withValues(alpha: 0.14),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.route_outlined,
                      color: AppColors.accentOf(context),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        S.planIntro,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.interviewDateTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (days == null)
                      Text(
                        S.interviewDateEmpty,
                        style: theme.textTheme.bodyLarge,
                      )
                    else ...[
                      Text(
                        app.interviewDate,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.seedOf(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        S.planDaysLeft(math.max(0, days)),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentOf(context),
                        ),
                      ),
                      if (remaining == 0 && banks != null) ...[
                        const SizedBox(height: 6),
                        Text(S.planAllMastered),
                      ] else if (perDay > 0) ...[
                        const SizedBox(height: 6),
                        Text(S.planPerDay(perDay)),
                      ],
                    ],
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _pickDate(context, ref),
                          icon: const Icon(Icons.calendar_month_outlined),
                          label: Text(
                            days == null ? S.planPickDate : S.planChangeDate,
                          ),
                        ),
                        if (days != null)
                          OutlinedButton.icon(
                            onPressed: () => _deleteDate(context, ref),
                            icon: const Icon(Icons.delete_outline),
                            label: Text(S.planDeleteDate),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (days != null) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.planToday,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _task(
                        context,
                        Icons.lightbulb_outline,
                        S.planLearnNew(perDay),
                        '/study',
                        go: true,
                      ),
                      _task(
                        context,
                        Icons.refresh,
                        S.planReviewWeak(reviewToday),
                        '/mistakes',
                      ),
                      _task(
                        context,
                        Icons.edit_note_outlined,
                        S.planReadWrite,
                        '/reading',
                      ),
                      _task(
                        context,
                        Icons.mic_outlined,
                        mockIn == 0
                            ? S.planMockToday
                            : S.planMockIn(mockIn ?? 0),
                        '/interview',
                        last: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.dailyGoalLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      S.questionsPerDay(app.dailyGoal),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final g in _goals)
                          ChoiceChip(
                            label: Text('$g'),
                            selected: app.dailyGoal == g,
                            onSelected: (_) async {
                              await ref
                                  .read(appProvider.notifier)
                                  .setDailyGoal(g);
                              if (app.reminderEnabled) {
                                await ref
                                    .read(reminderServiceProvider)
                                    .scheduleDaily(app.reminderMinutes, g);
                              }
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(S.dailyReminder),
                    subtitle: Text(S.reminderSubtitle),
                    value: app.reminderEnabled,
                    onChanged: (v) => _onReminderToggle(context, ref, v),
                  ),
                  if (app.reminderEnabled)
                    ListTile(
                      leading: Icon(
                        Icons.schedule_outlined,
                        color: AppColors.seedOf(context),
                      ),
                      title: Text(time.format(context)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickTime(context, ref),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _task(
    BuildContext context,
    IconData icon,
    String label,
    String route, {
    bool go = false,
    bool last = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => go ? context.go(route) : context.push(route),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.star.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.accentOf(context)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
