import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/features/expenses/application/expenses_list_controller.dart';
import 'package:alnetto/features/expenses/application/expenses_list_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_filter_bar.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expenses_summary_header.dart';
import 'package:alnetto/features/profile/presentation/widgets/alnetto_top_app_bar_actions.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Screen listing recurring expenses with instant search, multi-category tags, and lifecycle filters.
class ExpensesScreen extends ConsumerWidget {
  /// Creates an [ExpensesScreen].
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(expensesListControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navExpenses),
        actions: const [AlNettoTopAppBarActions()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => const NewExpenseRoute().go(context),
        icon: const Icon(Icons.add),
        label: Text(context.l10n.expensesNewAction),
      ),
      body: stateAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            _ExpensesErrorView(onRetry: () => ref.invalidate(expensesListControllerProvider)),
        data: (state) => _ExpensesContent(state: state),
      ),
    );
  }
}

class _ExpensesContent extends ConsumerWidget {
  const _ExpensesContent({required this.state});

  final ExpensesListState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(expensesListControllerProvider.notifier);

    return Column(
      children: [
        ExpenseFilterBar(
          filter: state.filter,
          categories: state.categoriesById.values.toList(growable: false),
          onSearchChanged: notifier.setSearchQuery,
          onLifecycleFilterChanged: notifier.setLifecycleFilter,
          onCategorySelected: notifier.setSelectedCategory,
          onReset: notifier.resetFilters,
        ),
        const SizedBox(height: AppSpacing.sm),
        ExpensesSummaryHeader(
          totalMonthlyEquivalent: state.totalFilteredMonthlyEquivalent,
          count: state.filteredCount,
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(child: _buildListOrEmptyState(context, notifier)),
      ],
    );
  }

  Widget _buildListOrEmptyState(BuildContext context, ExpensesListController notifier) {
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
            onActionPressed: notifier.resetFilters,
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

        return _buildExpenseTile(
          context: context,
          expense: expense,
          primaryCat: primaryCat,
          secondaryCats: secondaryCats,
          locale: locale,
          l10n: l10n,
        );
      },
    );
  }

  Widget _buildExpenseTile({
    required BuildContext context,
    required Expense expense,
    required Category? primaryCat,
    required List<Category> secondaryCats,
    required String locale,
    required AppLocalizations l10n,
  }) {
    final nextDueDate = expense.nextDueDate(from: state.now, includeToday: true);
    final dueText = _formatDueDate(nextDueDate, state.now, locale, l10n);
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

    final isEnded = expense.isEndedAt(state.now);
    String? installmentStatusText;
    double? installmentProgress;
    final total = expense.totalInstallments;
    if (!isEnded && total != null) {
      final completed = expense.completedInstallmentsAt(state.now);
      installmentStatusText = l10n.expensesInstallmentProgress(completed, total);
      installmentProgress = expense.installmentProgressAt(state.now);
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
      isPaused: expense.isPausedAt(state.now),
      endedBadgeLabel: l10n.expenseTileEndedBadge,
      periodSuffix: periodSuffix,
      installmentStatusText: installmentStatusText,
      installmentProgress: installmentProgress,
      onTap: () => ExpenseDetailRoute(id: expense.id.value).go(context),
    );
  }

  String _formatDueDate(DateTime? dueDate, DateTime now, String locale, AppLocalizations l10n) {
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
}

class _ExpensesErrorView extends StatelessWidget {
  const _ExpensesErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: AppSpacing.iconHero, color: colorScheme.error),
            const SizedBox(height: AppSpacing.md),
            Text(
              context.l10n.expensesErrorTitle,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.tonal(
              onPressed: onRetry,
              child: Text(context.l10n.dashboardErrorRetryAction),
            ),
          ],
        ),
      ),
    );
  }
}
