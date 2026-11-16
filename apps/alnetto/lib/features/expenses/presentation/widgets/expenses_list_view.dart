import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/features/expenses/application/expenses_list_state.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Presentation widget rendering the scrollable list of filtered expenses or contextual empty states.
class ExpensesListView extends StatelessWidget {
  /// Creates an [ExpensesListView].
  const ExpensesListView({required this.state, required this.onResetFilters, super.key});

  /// The active expenses list state.
  final ExpensesListState state;

  /// Callback to reset active filters when an empty search result occurs.
  final VoidCallback onResetFilters;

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

    final locale = Localizations.localeOf(context).toString();
    final l10n = context.l10n;

    return ListView.separated(
      padding: const EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.xs,
        bottom: AppSpacing.xxxl + AppSpacing.xxxl,
      ),
      itemCount: state.filteredExpenses.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final expense = state.filteredExpenses[index];
        final primaryCat = state.primaryCategoryOf(expense);
        final secondaryCats = state.secondaryCategoriesOf(expense);

        return _ExpenseItemTile(
          expense: expense,
          primaryCat: primaryCat,
          secondaryCats: secondaryCats,
          now: state.now,
          locale: locale,
          l10n: l10n,
        );
      },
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
  });

  final Expense expense;
  final Category? primaryCat;
  final List<Category> secondaryCats;
  final DateTime now;
  final String locale;
  final AppLocalizations l10n;

  static String _formatDueDate(
    DateTime? dueDate,
    DateTime now,
    String locale,
    AppLocalizations l10n,
  ) {
    if (dueDate == null) return '';
    if (DateUtils.isSameDay(dueDate, now)) {
      return l10n.dashboardDueDateToday;
    }
    if (DateUtils.isSameDay(dueDate, now.add(const Duration(days: 1)))) {
      return l10n.dashboardDueDateTomorrow;
    }
    final formattedDate = DateFormat.MMMd(locale).format(dueDate);
    return l10n.dashboardDueDateFormatted(formattedDate);
  }

  @override
  Widget build(BuildContext context) {
    final nextDueDate = expense.nextDueDate(from: now, includeToday: true);
    final dueText = _formatDueDate(nextDueDate, now, locale, l10n);
    final catName = primaryCat?.localizedName(l10n) ?? '';
    final subtitle = catName.isNotEmpty && dueText.isNotEmpty
        ? '$catName • $dueText'
        : (catName.isNotEmpty ? catName : dueText);

    final periodSuffix = switch (expense.recurrence) {
      Weekly() => l10n.dashboardPeriodSuffixWeekly,
      Monthly() => l10n.dashboardPeriodSuffixMonthly,
      EveryNMonths(:final intervalMonths) => l10n.dashboardPeriodSuffixEveryNMonths(intervalMonths),
      Yearly() => l10n.dashboardPeriodSuffixYearly,
    };

    final isEnded = expense.isEndedAt(now);
    String? installmentStatusText;
    double? installmentProgress;
    final total = expense.totalInstallments;
    if (!isEnded && total != null) {
      final completed = expense.completedInstallmentsAt(now);
      installmentStatusText = l10n.expensesInstallmentProgress(completed, total);
      installmentProgress = expense.installmentProgressAt(now);
    }

    return AnExpenseTile(
      expense: expense,
      subtitleText: subtitle,
      categoryIconKey: primaryCat?.iconKey,
      categoryColorKey: primaryCat?.colorKey,
      secondaryCategoryLabels: secondaryCats
          .map((c) => c.localizedName(l10n))
          .toList(growable: false),
      variableAmountLabel: expense.isVariableAmount ? l10n.expenseTileVariableBadge : null,
      lastBilledLabel: expense.isVariableAmount && expense.lastBilledAmount != null
          ? l10n.expenseTileLastBilledBadge(CurrencyFormatter.format(expense.lastBilledAmount!))
          : null,
      isEnded: isEnded,
      isPaused: expense.isPausedAt(now),
      pausedSemanticsLabel: l10n.expenseTilePausedBadge,
      endedBadgeLabel: l10n.expenseTileEndedBadge,
      periodSuffix: periodSuffix,
      installmentStatusText: installmentStatusText,
      installmentProgress: installmentProgress,
      onTap: () => ExpenseDetailRoute(id: expense.id.value).go(context),
    );
  }
}
