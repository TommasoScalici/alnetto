import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_card.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Card displaying the upcoming deadline reminder toggle in the expense form.
class ExpenseReminderCard extends StatelessWidget {
  /// Creates an [ExpenseReminderCard].
  const ExpenseReminderCard({
    required this.reminderEnabled,
    required this.isGloballyEnabled,
    required this.onReminderToggled,
    super.key,
  });

  /// Whether reminders are enabled for this specific expense.
  final bool reminderEnabled;

  /// Whether reminders are globally active in user settings.
  final bool isGloballyEnabled;

  /// Callback when the toggle value changes.
  final ValueChanged<bool> onReminderToggled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ExpenseFormCard(
      child: Row(
        children: [
          Container(
            width: AppSpacing.badgeMd,
            height: AppSpacing.badgeMd,
            decoration: BoxDecoration(
              color: reminderEnabled
                  ? colorScheme.primaryContainer
                  : colorScheme.surfaceContainerHighest,
              borderRadius: AppRadii.brSm,
            ),
            child: Icon(
              reminderEnabled
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_outlined,
              size: AppSpacing.iconSm,
              color: reminderEnabled
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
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
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  isGloballyEnabled
                      ? l10n.expenseFormReminderSubtitle
                      : l10n.expenseFormReminderGloballyDisabled,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isGloballyEnabled ? colorScheme.onSurfaceVariant : colorScheme.error,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            key: const Key('expense_form_reminder_switch'),
            value: reminderEnabled,
            onChanged: onReminderToggled,
          ),
        ],
      ),
    );
  }
}
