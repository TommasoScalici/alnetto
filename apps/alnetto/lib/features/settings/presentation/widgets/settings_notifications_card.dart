import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Card for configuring upcoming payment reminder notifications in Settings.
class SettingsNotificationsCard extends StatelessWidget {
  /// Creates a [SettingsNotificationsCard].
  const SettingsNotificationsCard({
    required this.notificationsEnabled,
    required this.reminderDaysBefore,
    required this.reminderHour,
    required this.reminderMinute,
    required this.onToggleNotifications,
    required this.onDaysBeforeChanged,
    required this.onTimeChanged,
    super.key,
  });

  /// Whether reminders are enabled globally.
  final bool notificationsEnabled;

  /// Lead days for notifications (0..30).
  final int reminderDaysBefore;

  /// Hour of day (0..23).
  final int reminderHour;

  /// Minute of the hour (0..59).
  final int reminderMinute;

  /// Callback when master notification toggle changes.
  final ValueChanged<bool> onToggleNotifications;

  /// Callback when lead days preference changes.
  final ValueChanged<int> onDaysBeforeChanged;

  /// Callback when reminder time changes.
  final ValueChanged<TimeOfDay> onTimeChanged;

  String _formatTime(BuildContext context) {
    final tod = TimeOfDay(hour: reminderHour, minute: reminderMinute);
    return tod.format(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final formattedTime = _formatTime(context);

    return AnSurfaceCard(
      variant: AnSurfaceCardVariant.tonal,
      padding: AppSpacing.insetsLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppSpacing.badgeLg,
                height: AppSpacing.badgeLg,
                decoration: BoxDecoration(
                  color: notificationsEnabled
                      ? colorScheme.primaryContainer
                      : colorScheme.surfaceContainerHighest,
                  borderRadius: AppRadii.brSm,
                ),
                child: Icon(
                  notificationsEnabled
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_off_outlined,
                  color: notificationsEnabled
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurfaceVariant,
                  size: AppSpacing.iconLg,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.settingsNotificationsTitle,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      l10n.settingsNotificationsSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                label: l10n.settingsNotificationsTitle,
                child: Switch(
                  key: const Key('settings_notifications_master_switch'),
                  value: notificationsEnabled,
                  onChanged: onToggleNotifications,
                ),
              ),
            ],
          ),
          if (notificationsEnabled) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(height: AppSpacing.borderThin),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.settingsNotificationsLeadTimeLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<int>(
                segments: [
                  ButtonSegment<int>(value: 0, label: Text(l10n.settingsNotificationsDays0)),
                  ButtonSegment<int>(value: 1, label: Text(l10n.settingsNotificationsDays1)),
                  ButtonSegment<int>(value: 2, label: Text(l10n.settingsNotificationsDays2)),
                  ButtonSegment<int>(value: 3, label: Text(l10n.settingsNotificationsDays3)),
                  ButtonSegment<int>(value: 7, label: Text(l10n.settingsNotificationsDays7)),
                ],
                selected: {reminderDaysBefore},
                onSelectionChanged: (selected) {
                  if (selected.isNotEmpty) {
                    onDaysBeforeChanged(selected.first);
                  }
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              button: true,
              label: l10n.settingsNotificationsTimeLabel,
              value: formattedTime,
              child: InkWell(
                key: const Key('settings_notifications_time_button'),
                borderRadius: AppRadii.brSm,
                onTap: () async {
                  final initial = TimeOfDay(hour: reminderHour, minute: reminderMinute);
                  final picked = await showTimePicker(context: context, initialTime: initial);
                  if (picked != null && context.mounted) {
                    onTimeChanged(picked);
                  }
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: ExcludeSemantics(
                      child: Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: AppSpacing.iconMd,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              l10n.settingsNotificationsTimeLabel,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest,
                              borderRadius: AppRadii.brSm,
                            ),
                            child: Text(
                              formattedTime,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
