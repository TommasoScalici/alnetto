import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/features/expenses/application/expenses_list_state.dart';
import 'package:alnetto/features/expenses/presentation/mappers/expense_tile_presentation_mapper.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Presentation widget rendering the scrollable list of filtered expenses or contextual empty states.
class ExpensesListView extends StatelessWidget {
  /// Creates an [ExpensesListView].
  const ExpensesListView({
    required this.state,
    required this.onResetFilters,
    this.onExpenseLongPress,
    super.key,
  });

  /// The active expenses list state.
  final ExpensesListState state;

  /// Callback to reset active filters when an empty search result occurs.
  final VoidCallback onResetFilters;

  /// Optional callback invoked when an expense tile is long-pressed.
  final ValueChanged<Expense>? onExpenseLongPress;

  @override
  Widget build(BuildContext context) {
    if (!state.hasExpenses) {
      return Center(
        child: SingleChildScrollView(
          child: AnEmptyState(
            icon: Icons.receipt_long_outlined,
            title: context.l10n.expensesEmptyTitle,
            description: context.l10n.expensesEmptySubtitle,
            actionLabel: context.l10n.expensesEmptyAction,
            onActionPressed: () => const NewExpenseRoute().go(context),
          ),
        ),
      );
    }

    if (!state.hasFilteredResults) {
      return Center(
        child: SingleChildScrollView(
          child: AnEmptyState(
            icon: Icons.search_off_outlined,
            title: context.l10n.expensesNoResultsTitle,
            description: context.l10n.expensesNoResultsSubtitle,
            actionLabel: context.l10n.expensesFilterReset,
            onActionPressed: onResetFilters,
          ),
        ),
      );
    }

    return CustomScrollView(
      slivers: [ExpensesSliverList(state: state, onExpenseLongPress: onExpenseLongPress)],
    );
  }
}

/// Sliver variant of [ExpensesListView] for direct embedding inside a `CustomScrollView`.
class ExpensesSliverList extends StatelessWidget {
  /// Creates an [ExpensesSliverList].
  const ExpensesSliverList({required this.state, this.onExpenseLongPress, super.key});

  /// The active expenses list state.
  final ExpensesListState state;

  /// Optional callback invoked when an expense tile is long-pressed.
  final ValueChanged<Expense>? onExpenseLongPress;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final l10n = context.l10n;

    return SliverPadding(
      padding: const EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.xs,
        bottom: AppSpacing.xxxl + AppSpacing.xxxl,
      ),
      sliver: SliverList.separated(
        itemCount: state.filteredExpenses.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final expense = state.filteredExpenses[index];
          return _ExpenseItemTile(
            expense: expense,
            primaryCat: state.primaryCategoryOf(expense),
            secondaryCats: state.secondaryCategoriesOf(expense),
            now: state.now,
            locale: locale,
            l10n: l10n,
            onLongPress: onExpenseLongPress != null ? () => onExpenseLongPress!(expense) : null,
          );
        },
      ),
    );
  }
}

class _ExpenseItemTile extends StatelessWidget {
  const _ExpenseItemTile({
    required this.expense,
    required this.primaryCat,
    required this.secondaryCats,
    required this.now,
    required this.locale,
    required this.l10n,
    this.onLongPress,
  });

  final Expense expense;
  final Category? primaryCat;
  final List<Category> secondaryCats;
  final DateTime now;
  final String locale;
  final AppLocalizations l10n;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final mapped = ExpenseTilePresentationMapper.map(
      expense: expense,
      primaryCategory: primaryCat,
      secondaryCategories: secondaryCats,
      referenceDate: now,
      locale: locale,
      l10n: l10n,
    );

    return AnExpenseTile(
      expense: expense,
      subtitleText: mapped.subtitleText,
      dueDateText: mapped.dueDateText,
      expenseIconKey: mapped.expenseIconKey,
      primaryCategoryLabel: mapped.primaryCategoryLabel,
      categoryIconKey: mapped.categoryIconKey,
      categoryColorKey: mapped.categoryColorKey,
      secondaryCategoryBadges: mapped.secondaryCategoryBadges,
      secondaryCategoryLabels: mapped.secondaryCategoryLabels,
      variableAmountLabel: mapped.variableAmountLabel,
      lastBilledLabel: mapped.lastBilledLabel,
      isEnded: mapped.isEnded,
      isPaused: mapped.effectiveIsPaused,
      pausedSemanticsLabel: mapped.pausedSemanticsLabel,
      endedBadgeLabel: mapped.endedBadgeLabel,
      periodSuffix: mapped.periodSuffix,
      installmentStatusText: mapped.installmentStatusText,
      installmentTrailingText: mapped.installmentTrailingText,
      installmentProgress: mapped.installmentProgress,
      onTap: () => ExpenseDetailRoute(id: expense.id.value).go(context),
      onLongPress: onLongPress,
      longPressSemanticsHint: onLongPress != null ? l10n.expenseQuickActionsLongPressHint : null,
    );
  }
}
