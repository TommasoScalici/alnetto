import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/app/widgets/app_error_view.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_pause_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_quick_actions_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/quick_update_bill_sheet.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Opens [ExpenseQuickActionsSheet] on tile long-press and executes the chosen action,
/// showing an Undo `SnackBar` for pause and resume transitions.
Future<void> handleExpenseQuickAction(
  BuildContext context, {
  required Expense expense,
  required Category? primaryCategory,
  required DateTime referenceDate,
  required Future<void> Function({DateTime? until}) onPause,
  required Future<void> Function() onResume,
  required Future<void> Function(Expense previousSnapshot) onRestore,
  required Future<void> Function({required Money amount, required DateTime date}) onUpdateLastBill,
}) async {
  unawaited(HapticFeedback.mediumImpact());
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final expenseIconKey = ExpenseIconDetector.resolveEffectiveIconKey(
    title: expense.title,
    explicitIconKey: expense.iconKey,
  );

  final action = await ExpenseQuickActionsSheet.show(
    context,
    expense: expense,
    referenceDate: referenceDate,
    expenseIconKey: expenseIconKey,
    categoryIconKey: primaryCategory?.iconKey,
    categoryColorKey: primaryCategory?.colorKey,
  );
  if (action == null || !context.mounted) return;

  try {
    switch (action) {
      case ExpenseQuickAction.updateLastBill:
        await QuickUpdateBillSheet.show(
          context,
          expense: expense,
          now: referenceDate,
          onSave: ({required amount, required date}) async {
            await onUpdateLastBill(amount: amount, date: date);
            if (context.mounted) {
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.quickUpdateBillSavedToast)));
            }
          },
        );
      case ExpenseQuickAction.pause:
        final choice = await ExpensePauseSheet.show(context, referenceDate: referenceDate);
        if (choice == null || !context.mounted) return;
        final previous = expense;
        await onPause(until: choice.untilDate);
        if (context.mounted) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(l10n.expenseDetailPausedToast),
                action: SnackBarAction(
                  label: l10n.commonUndo,
                  onPressed: () => unawaited(onRestore(previous)),
                ),
              ),
            );
        }
      case ExpenseQuickAction.resume:
        final previous = expense;
        await onResume();
        if (context.mounted) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(l10n.expenseDetailResumedToast),
                action: SnackBarAction(
                  label: l10n.commonUndo,
                  onPressed: () => unawaited(onRestore(previous)),
                ),
              ),
            );
        }
      case ExpenseQuickAction.edit:
        EditExpenseRoute(id: expense.id.value).go(context);
      case ExpenseQuickAction.viewDetails:
        ExpenseDetailRoute(id: expense.id.value).go(context);
    }
  } on AppFailureException catch (e) {
    if (context.mounted) showAppErrorSnackBar(context, context.localizeFailure(e.failure));
  } on Object {
    if (context.mounted) showAppErrorSnackBar(context, l10n.commonActionFailedSnackbar);
  }
}
