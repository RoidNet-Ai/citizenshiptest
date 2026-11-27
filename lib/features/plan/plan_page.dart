import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings.dart';
import '../../core/services/reminder_service.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';

/// Daily study plan: a questions-per-day goal plus one local reminder
/// notification. Reminders are entirely on-device; the OS permission is
/// requested only here, in context, when the user turns the reminder on.
class PlanPage extends ConsumerWidget {
  const PlanPage({super.key});

  static const _goals = [10, 20, 30];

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
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text(S.reminderDenied)));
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
      initialTime:
          TimeOfDay(hour: app.reminderMinutes ~/ 60, minute: app.reminderMinutes % 60),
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
    final time = TimeOfDay(
      hour: app.reminderMinutes ~/ 60,
      minute: app.reminderMinutes % 60,
    );
    return Scaffold(
      appBar: AppBar(title: const Text(S.studyPlan)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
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
                    Row(
                      children: [
                        for (final g in _goals) ...[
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
                                    .scheduleDaily(
                                        app.reminderMinutes, g);
                              }
                            },
                          ),
                          if (g != _goals.last) const SizedBox(width: 8),
                        ],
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
                    title: const Text(S.dailyReminder),
                    subtitle: const Text(S.reminderSubtitle),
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
}
