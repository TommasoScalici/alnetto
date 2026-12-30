import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Returns the localized label for an [ExpenseLifecycleFilter].
String expenseLifecycleFilterLabel(AppLocalizations l10n, ExpenseLifecycleFilter filter) {
  return switch (filter) {
    ExpenseLifecycleFilter.all => l10n.expensesFilterAll,
    ExpenseLifecycleFilter.active => l10n.expensesFilterActive,
    ExpenseLifecycleFilter.paused => l10n.expensesFilterPaused,
    ExpenseLifecycleFilter.ended => l10n.expensesFilterEnded,
  };
}

/// Returns the localized label for an [ExpenseSortOrder].
String expenseSortOrderLabel(AppLocalizations l10n, ExpenseSortOrder order) {
  return switch (order) {
    ExpenseSortOrder.nextDueDate => l10n.expensesSortNextDueDate,
    ExpenseSortOrder.amountDesc => l10n.expensesSortAmountDesc,
    ExpenseSortOrder.amountAsc => l10n.expensesSortAmountAsc,
    ExpenseSortOrder.titleAsc => l10n.expensesSortTitleAsc,
  };
}

/// Lifecycle status selection section for `ExpenseFilterBottomSheet`.
class ExpenseFilterLifecycleSection extends StatelessWidget {
  /// Creates an [ExpenseFilterLifecycleSection].
  const ExpenseFilterLifecycleSection({
    required this.selectedFilter,
    required this.onSelected,
    super.key,
  });

  /// Currently selected lifecycle filter.
  final ExpenseLifecycleFilter selectedFilter;

  /// Callback invoked when the user chooses a lifecycle filter.
  final ValueChanged<ExpenseLifecycleFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.expensesFilterStatusSectionTitle,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final filter in ExpenseLifecycleFilter.values)
              ChoiceChip(
                label: Text(expenseLifecycleFilterLabel(l10n, filter)),
                selected: selectedFilter == filter,
                onSelected: (selected) {
                  if (selected) onSelected(filter);
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// Sort order selection section for `ExpenseFilterBottomSheet`.
class ExpenseFilterSortSection extends StatelessWidget {
  /// Creates an [ExpenseFilterSortSection].
  const ExpenseFilterSortSection({
    required this.selectedOrder,
    required this.onSelected,
    super.key,
  });

  /// Currently active sort order.
  final ExpenseSortOrder selectedOrder;

  /// Callback invoked when the user chooses a sort order.
  final ValueChanged<ExpenseSortOrder> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.expensesSortSectionTitle,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final order in ExpenseSortOrder.values)
              ChoiceChip(
                key: Key('expense_sort_chip_${order.name}'),
                label: Text(expenseSortOrderLabel(l10n, order)),
                selected: selectedOrder == order,
                onSelected: (selected) {
                  if (selected) onSelected(order);
                },
              ),
          ],
        ),
      ],
    );
  }
}
