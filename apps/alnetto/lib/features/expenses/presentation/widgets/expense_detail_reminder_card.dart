import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Card in expense details displaying reminder status and allowing per-expense toggle.
class ExpenseDetailReminderCard extends StatelessWidget {
  /// Creates an [ExpenseDetailReminderCard].
  const ExpenseDetailReminderCard({
    required this.reminderEnabled,
    required this.isGloballyEnabled,
    required this.reminderDaysBefore,
    required this.reminderTimeFormatted,
    required this.onReminderToggled,
    super.key,
  });

  /// Whether reminder is active for this expense.
  final bool reminderEnabled;

  /// Whether notifications are enabled globally in settings.
  final bool isGloballyEnabled;

  /// Configured advance days before renewal from user profile.
  final int reminderDaysBefore;

  /// Configured notification time formatted (e.g. "09:00").
  final String reminderTimeFormatted;

  /// Callback when user toggles the reminder switch.
  final ValueChanged<bool> onReminderToggled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isActive = reminderEnabled && isGloballyEnabled;
    final statusText = !reminderEnabled
        ? l10n.expenseDetailReminderDisabled
        : !isGloballyEnabled
        ? l10n.expenseFormReminderGloballyDisabled
        : l10n.expenseDetailReminderActive(reminderDaysBefore, reminderTimeFormatted);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: AppSpacing.badgeMd,
            height: AppSpacing.badgeMd,
            decoration: BoxDecoration(
              color: isActive ? colorScheme.primaryContainer : colorScheme.surfaceContainerHighest,
              borderRadius: AppRadii.brSm,
            ),
            child: Icon(
              isActive ? Icons.notifications_active_rounded : Icons.notifications_off_outlined,
              size: AppSpacing.iconSm,
              color: isActive ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.expenseFormReminderLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  statusText,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: !isGloballyEnabled && reminderEnabled
                        ? colorScheme.error
                        : colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            key: const Key('expense_detail_reminder_switch'),
            value: reminderEnabled,
            onChanged: onReminderToggled,
          ),
        ],
      ),
    );
  }
}
