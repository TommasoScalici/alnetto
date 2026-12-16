import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_reminder_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_reminder_card.dart';
import 'package:alnetto/previews/app_preview_host.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Expense form reminder toggle card in enabled state.
@AlNettoPreview(name: 'Expense Reminder Card — Enabled', group: 'Expenses')
Widget previewExpenseReminderCardEnabled(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.card(
    variant: variant,
    child: ExpenseReminderCard(
      reminderEnabled: true,
      isGloballyEnabled: true,
      onReminderToggled: (_) {},
    ),
  );
}

/// Expense form reminder toggle card when reminders are globally disabled.
@AlNettoPreview(name: 'Expense Reminder Card — Globally Disabled', group: 'Expenses')
Widget previewExpenseReminderCardGloballyDisabled(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.card(
    variant: variant,
    child: ExpenseReminderCard(
      reminderEnabled: true,
      isGloballyEnabled: false,
      onReminderToggled: (_) {},
    ),
  );
}

/// Expense detail reminder info and toggle card.
@AlNettoPreview(name: 'Expense Detail Reminder Card — Active', group: 'Expenses')
Widget previewExpenseDetailReminderCardActive(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.card(
    variant: variant,
    child: ExpenseDetailReminderCard(
      reminderEnabled: true,
      isGloballyEnabled: true,
      reminderDaysBefore: 1,
      reminderTimeFormatted: '09:00',
      onReminderToggled: (_) {},
    ),
  );
}
