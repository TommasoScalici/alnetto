import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/app/widgets/app_error_view.dart';
import 'package:alnetto/features/expenses/application/expense_detail_controller.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_cards.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_hero_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_installment_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_lifecycle_actions.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_reminder_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_variable_card.dart';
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
          return _ExpenseDetailBody(state: state, expenseId: expenseId);
        },
      ),
    );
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
            style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.error),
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

class _ExpenseDetailBody extends ConsumerWidget {
  const _ExpenseDetailBody({required this.state, required this.expenseId});

  final ExpenseDetailState state;
  final String expenseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toString();
    final l10n = context.l10n;
    final profileAsync = ref.watch(currentProfileProvider);
    final profile = profileAsync.value;
    final globallyEnabled = profile?.notificationsEnabled ?? false;
    final daysBefore = profile?.reminderDaysBefore ?? 1;
    final hour = profile?.reminderHour ?? 9;
    final minute = profile?.reminderMinute ?? 0;
    final timeFormatted = '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.isEnded) ...[
            ExpenseDetailEndedBanner(message: l10n.expenseDetailEndedBanner),
            const SizedBox(height: AppSpacing.md),
          ] else if (state.isPaused) ...[
            ExpenseDetailPausedBanner(message: l10n.expenseDetailPausedBanner),
            const SizedBox(height: AppSpacing.md),
          ],
          ExpenseDetailHeroCard(state: state),
          const SizedBox(height: AppSpacing.lg),
          ExpenseDetailCategoriesSection(state: state),
          const SizedBox(height: AppSpacing.lg),
          ExpenseDetailRecurrenceCard(state: state, locale: locale, l10n: l10n),
          if (state.expense.isVariableAmount) ...[
            const SizedBox(height: AppSpacing.lg),
            ExpenseDetailVariableCard(
              state: state,
              onBillUpdated: ({required amount, required date}) async {
                try {
                  await ref
                      .read(expenseDetailControllerProvider(expenseId).notifier)
                      .updateLastBill(amount: amount, date: date);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l10n.quickUpdateBillSavedToast)));
                  }
                } on AppFailureException catch (e) {
                  if (context.mounted) {
                    showAppErrorSnackBar(context, context.localizeFailure(e.failure));
                  }
                } on Object {
                  if (context.mounted) {
                    showAppErrorSnackBar(context, l10n.commonActionFailedSnackbar);
                  }
                }
              },
            ),
          ],
          if (!state.isEnded) ...[
            const SizedBox(height: AppSpacing.lg),
            ExpenseDetailReminderCard(
              reminderEnabled: state.expense.reminderEnabled,
              isGloballyEnabled: globallyEnabled,
              reminderDaysBefore: daysBefore,
              reminderTimeFormatted: timeFormatted,
              onReminderToggled: (_) async {
                final wasEnabled = state.expense.reminderEnabled;
                try {
                  await ref
                      .read(expenseDetailControllerProvider(expenseId).notifier)
                      .toggleReminder();
                  if (context.mounted) {
                    final toast = wasEnabled
                        ? l10n.expenseDetailReminderToggledDisabledToast
                        : l10n.expenseDetailReminderToggledActiveToast;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(toast)));
                  }
                } on AppFailureException catch (e) {
                  if (context.mounted) {
                    showAppErrorSnackBar(context, context.localizeFailure(e.failure));
                  }
                } on Object {
                  if (context.mounted) {
                    showAppErrorSnackBar(context, l10n.commonActionFailedSnackbar);
                  }
                }
              },
            ),
          ],
          if (state.isInstallment) ...[
            const SizedBox(height: AppSpacing.lg),
            ExpenseDetailInstallmentCard(state: state),
          ],
          if (state.notes != null) ...[
            const SizedBox(height: AppSpacing.lg),
            ExpenseDetailNotesCard(notes: state.notes!),
          ],
          if (!state.isEnded) ...[
            const SizedBox(height: AppSpacing.xl),
            ExpenseDetailLifecycleActions(state: state, expenseId: expenseId),
          ],
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}
