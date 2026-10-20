import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/features/expenses/application/expense_detail_controller.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_cards.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_hero_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_installment_card.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
        error: (err, _) => Center(child: Text(err.toString())),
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.expenseDetailDeleteConfirmTitle),
        content: Text(context.l10n.expenseDetailDeleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.expenseDetailDeleteConfirmAction),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(expenseDetailControllerProvider(expenseId).notifier).deleteExpense();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.expenseDetailDeletedToast)));
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        } else {
          try {
            const ExpensesRoute().go(context);
          } on Exception catch (_) {
            // Handles test environments where GoRouter is omitted.
          }
        }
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.isPaused) ...[
            ExpenseDetailPausedBanner(message: l10n.expenseDetailPausedBanner),
            const SizedBox(height: AppSpacing.md),
          ],
          ExpenseDetailHeroCard(state: state),
          const SizedBox(height: AppSpacing.lg),
          ExpenseDetailCategoriesSection(state: state),
          const SizedBox(height: AppSpacing.lg),
          ExpenseDetailRecurrenceCard(state: state, locale: locale, l10n: l10n),
          if (state.isInstallment) ...[
            const SizedBox(height: AppSpacing.lg),
            ExpenseDetailInstallmentCard(state: state),
          ],
          if (state.notes != null) ...[
            const SizedBox(height: AppSpacing.lg),
            ExpenseDetailNotesCard(notes: state.notes!),
          ],
          const SizedBox(height: AppSpacing.xl),
          FilledButton.tonalIcon(
            onPressed: () async {
              await ref.read(expenseDetailControllerProvider(expenseId).notifier).togglePause();
              if (context.mounted) {
                final msg = state.isPaused
                    ? l10n.expenseDetailResumedToast
                    : l10n.expenseDetailPausedToast;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
              }
            },
            icon: Icon(state.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded),
            label: Text(
              state.isPaused ? l10n.expenseDetailResumeAction : l10n.expenseDetailPauseAction,
            ),
          ),
        ],
      ),
    );
  }
}
