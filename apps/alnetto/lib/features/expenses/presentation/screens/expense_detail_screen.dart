import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/app/widgets/app_error_view.dart';
import 'package:alnetto/features/expenses/application/expense_detail_controller.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_body.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Screen displaying complete recurrence breakdown, tags, and lifecycle actions for an expense.
class ExpenseDetailScreen extends ConsumerWidget {
  /// Creates an [ExpenseDetailScreen].
  const ExpenseDetailScreen({required this.expenseId, super.key});

  /// The unique identifier of the expense to display.
  final String expenseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(expenseDetailControllerProvider(expenseId));
    final profile = ref.watch(currentProfileProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.expenseDetailTitle),
        actions: [
          stateAsync.whenOrNull(
                data: (state) => state == null
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            tooltip: context.l10n.expenseDetailEditAction,
                            onPressed: () => EditExpenseRoute(id: expenseId).go(context),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.delete_outline,
                              color: Theme.of(context).colorScheme.error,
                            ),
                            tooltip: context.l10n.expenseDetailDeleteAction,
                            onPressed: () => _confirmDelete(context, ref),
                          ),
                        ],
                      ),
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: stateAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            AppErrorView(onRetry: () => ref.invalidate(expenseDetailControllerProvider(expenseId))),
        data: (state) {
          if (state == null) {
            return Center(
              child: AnEmptyState(
                icon: Icons.search_off_rounded,
                title: context.l10n.expenseDetailNotFound,
                description: context.l10n.expenseDetailNotFoundDesc,
                actionLabel: context.l10n.expenseDetailBackAction,
                onActionPressed: () => const ExpensesRoute().go(context),
              ),
            );
          }
          final notifier = ref.read(expenseDetailControllerProvider(expenseId).notifier);
          return ExpenseDetailBody(
            state: state,
            profile: profile,
            onUpdateLastBill: ({required amount, required date}) =>
                _handleUpdateLastBill(context, notifier, amount: amount, date: date),
            onToggleReminder: () =>
                _handleToggleReminder(context, notifier, state.expense.reminderEnabled),
            onPause: notifier.pauseExpense,
            onResume: notifier.resumeExpense,
            onTerminate: notifier.terminateContract,
            onRestore: notifier.restoreExpense,
          );
        },
      ),
    );
  }

  Future<void> _handleUpdateLastBill(
    BuildContext context,
    ExpenseDetailController notifier, {
    required Money amount,
    required DateTime date,
  }) async {
    final l10n = context.l10n;
    try {
      await notifier.updateLastBill(amount: amount, date: date);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.quickUpdateBillSavedToast)));
      }
    } on AppFailureException catch (e) {
      if (context.mounted) showAppErrorSnackBar(context, context.localizeFailure(e.failure));
      rethrow;
    } on Object {
      if (context.mounted) showAppErrorSnackBar(context, l10n.commonActionFailedSnackbar);
      rethrow;
    }
  }

  Future<void> _handleToggleReminder(
    BuildContext context,
    ExpenseDetailController notifier,
    bool wasEnabled,
  ) async {
    final l10n = context.l10n;
    try {
      await notifier.toggleReminder();
      if (context.mounted) {
        final toast = wasEnabled
            ? l10n.expenseDetailReminderToggledDisabledToast
            : l10n.expenseDetailReminderToggledActiveToast;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(toast)));
      }
    } on AppFailureException catch (e) {
      if (context.mounted) showAppErrorSnackBar(context, context.localizeFailure(e.failure));
    } on Object {
      if (context.mounted) showAppErrorSnackBar(context, l10n.commonActionFailedSnackbar);
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.expenseDetailDeleteWarningTitle),
        content: Text(l10n.expenseDetailDeleteWarningMessage),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.expenseDetailDeletePermanentConfirm),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(expenseDetailControllerProvider(expenseId).notifier).deleteExpense();
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.expenseDetailDeletedToast)));
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else if (GoRouter.maybeOf(context) != null) {
            const ExpensesRoute().go(context);
          }
        }
      } on AppFailureException catch (e) {
        if (context.mounted) showAppErrorSnackBar(context, context.localizeFailure(e.failure));
      } on Object {
        if (context.mounted) showAppErrorSnackBar(context, l10n.commonActionFailedSnackbar);
      }
    }
  }
}
