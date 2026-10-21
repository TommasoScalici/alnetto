import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_budget_dialog.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_insight_banner.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_month_capsule.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_card.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_upcoming_list.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Main dashboard and monthly financial health overview screen.
class DashboardScreen extends ConsumerWidget {
  /// Creates a [DashboardScreen].
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dashboardAsync = ref.watch(dashboardControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navDashboard)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => const NewExpenseRoute().go(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.dashboardNewExpenseFab),
      ),
      body: dashboardAsync.when(
        data: (state) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxxl + AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DashboardMonthCapsule(
                referenceDate: state.referenceDate,
                isCurrentMonth: state.isCurrentMonth,
                onPreviousMonth: () =>
                    ref.read(dashboardControllerProvider.notifier).previousMonth(),
                onNextMonth: () => ref.read(dashboardControllerProvider.notifier).nextMonth(),
                onResetToCurrentMonth: () =>
                    ref.read(dashboardControllerProvider.notifier).resetToCurrentMonth(),
                onFilterPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.dashboardFilterTooltip),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              DashboardSummaryCard(
                totalMonthlyExpenses: state.totalMonthlyExpenses,
                debitedThisMonth: state.debitedThisMonth,
                remainingThisMonth: state.remainingThisMonth,
                activeBudget: state.activeBudget,
                budgetStatus: state.budgetStatus,
                onSetBudgetPressed: () => DashboardBudgetDialog.show(
                  context,
                  currentBudget: state.activeBudget?.monthlyLimit,
                  currency:
                      state.activeBudget?.monthlyLimit.currency ??
                      state.totalMonthlyExpenses.currency,
                  onSave: (limit) =>
                      ref.read(dashboardControllerProvider.notifier).setBudget(limit),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DashboardInsightBanner(
                upcomingExpenses: state.upcomingExpenses,
                referenceDate: state.referenceDate,
                hasExpenses: state.hasExpenses,
              ),
              const SizedBox(height: AppSpacing.lg),
              DashboardUpcomingList(
                upcomingExpenses: state.upcomingExpenses,
                categoriesById: state.categoriesById,
                referenceDate: state.referenceDate,
                onExpenseTap: (expense) => ExpenseDetailRoute(id: expense.id.value).go(context),
                onViewAllPressed: () => const ExpensesRoute().go(context),
                onAddExpensePressed: () => const NewExpenseRoute().go(context),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: AppSpacing.insetsXl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: AppSpacing.iconHero,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.dashboardErrorTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton.tonal(
                  onPressed: () => ref.invalidate(dashboardControllerProvider),
                  child: Text(l10n.dashboardErrorRetryAction),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
