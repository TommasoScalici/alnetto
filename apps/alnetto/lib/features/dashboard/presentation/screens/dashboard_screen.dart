import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/app/widgets/app_error_view.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_display_mode_toggle.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_insight_banner.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_month_capsule.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_card.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_upcoming_list.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/monthly_income_override_sheet.dart';
import 'package:alnetto/features/expenses/presentation/expense_quick_action_handler.dart';
import 'package:alnetto/features/profile/presentation/widgets/alnetto_top_app_bar_actions.dart';
import 'package:alnetto/features/settings/presentation/widgets/income_editor_dialog.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Main dashboard and monthly financial health overview screen.
class DashboardScreen extends ConsumerWidget {
  /// Creates a [DashboardScreen].
  const DashboardScreen({super.key});

  Future<void> _handleEditIncome(BuildContext context, WidgetRef ref, DashboardState state) async {
    final baseIncome = state.monthlyIncome?.baseIncome;
    final isOverridden = state.monthlyIncome?.isOverridden ?? false;

    if (baseIncome == null && !isOverridden) {
      await IncomeEditorDialog.show(
        context,
        currency: Currency.eur,
        onSave: (income) => ref.read(dashboardControllerProvider.notifier).setBaseIncome(income),
      );
      return;
    }

    await MonthlyIncomeOverrideSheet.show(
      context: context,
      yearMonth: YearMonth(state.referenceDate.year, state.referenceDate.month),
      baseIncome: baseIncome,
      currentOverride: state.monthlyIncome?.incomeOverride,
      onSave: (amount, notes) =>
          ref.read(dashboardControllerProvider.notifier).setIncomeOverride(amount, notes: notes),
      onResetToBase: () => ref.read(dashboardControllerProvider.notifier).deleteIncomeOverride(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dashboardAsync = ref.watch(dashboardControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navDashboard), actions: const [AlNettoTopAppBarActions()]),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'dashboard_new_expense_fab',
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
              ),
              const SizedBox(height: AppSpacing.sm),
              DashboardDisplayModeToggle(
                mode: state.displayMode,
                onModeChanged: (mode) =>
                    ref.read(dashboardControllerProvider.notifier).setDisplayMode(mode),
              ),
              const SizedBox(height: AppSpacing.md),
              DashboardSummaryCard(
                totalMonthlyExpenses: state.totalMonthlyExpenses,
                debitedThisMonth: state.debitedThisMonth,
                remainingThisMonth: state.remainingThisMonth,
                displayMode: state.displayMode,
                monthlyIncome: state.monthlyIncome,
                safeToSpendStatus: state.safeToSpendStatus,
                onEditIncomePressed: () => _handleEditIncome(context, ref, state),
              ),
              const SizedBox(height: AppSpacing.md),
              DashboardInsightBanner(
                upcomingExpenses: state.upcomingExpenses,
                referenceDate: state.referenceDate,
                hasExpenses: state.hasExpenses,
                nextScheduledExpense: state.nextScheduledExpense,
                nextScheduledDueDate: state.nextScheduledDueDate,
              ),
              const SizedBox(height: AppSpacing.lg),
              DashboardUpcomingList(
                upcomingExpenses: state.upcomingExpenses,
                categoriesById: state.categoriesById,
                referenceDate: state.referenceDate,
                hasExpenses: state.hasExpenses,
                upcomingWindowDays: state.upcomingWindowDays,
                upcomingTotalAmount: state.upcomingTotalAmount,
                isCurrentMonth: state.isCurrentMonth,
                nextScheduledExpense: state.nextScheduledExpense,
                nextScheduledDueDate: state.nextScheduledDueDate,
                onWindowChanged: (days) =>
                    ref.read(dashboardControllerProvider.notifier).setUpcomingWindowDays(days),
                onExpenseTap: (expense) => ExpenseDetailRoute(id: expense.id.value).go(context),
                onExpenseLongPress: (expense) {
                  final notifier = ref.read(dashboardControllerProvider.notifier);
                  unawaited(
                    handleExpenseQuickAction(
                      context,
                      expense: expense,
                      primaryCategory: state.categoriesById[expense.primaryCategory],
                      referenceDate: state.referenceDate,
                      onPause: ({until}) => notifier.pauseExpense(expense, until: until),
                      onResume: () => notifier.resumeExpense(expense),
                      onRestore: notifier.restoreExpense,
                      onUpdateLastBill: ({required amount, required date}) =>
                          notifier.updateLastBill(expense, amount: amount, date: date),
                    ),
                  );
                },
                onViewAllPressed: () => const ExpensesRoute().go(context),
                onAddExpensePressed: () => const NewExpenseRoute().go(context),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => AppErrorView(
          title: l10n.dashboardErrorTitle,
          retryLabel: l10n.dashboardErrorRetryAction,
          onRetry: () => ref.invalidate(dashboardControllerProvider),
        ),
      ),
    );
  }
}
