import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto/features/dashboard/presentation/previews/dashboard_preview_helpers.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

// ============================================================================
// MANDATORY PREVIEWS FOR DASHBOARD SCREEN
// ============================================================================

DashboardState _buildDashboardState({
  required List<Expense> activeExpenses,
  required List<Expense> allExpenses,
  required int incomeCents,
  DashboardDisplayMode mode = DashboardDisplayMode.accrual,
}) {
  final monthlyIncome = MonthlyIncome(
    yearMonth: YearMonth(kFixtureReferenceDate.year, kFixtureReferenceDate.month),
    baseIncome: Money.fromCents(incomeCents),
  );
  final summary = MonthlyFinancialSummary.compute(
    expenses: activeExpenses,
    mode: mode,
    evalDate: kFixtureReferenceDate,
    income: monthlyIncome,
  );
  final upcoming = sortExpensesByNextDueDate(activeExpenses, kFixtureReferenceDate);
  final categories = {for (final c in kFixtureCategories) c.id: c};

  if (mode == DashboardDisplayMode.cashFlow) {
    return DashboardState(
      referenceDate: kFixtureReferenceDate,
      displayMode: mode,
      monthlyIncome: monthlyIncome,
      cashFlowTotalExpenses: summary.totalExpenses,
      cashFlowDebitedThisMonth: summary.debitedExpenses,
      cashFlowRemainingThisMonth: summary.remainingExpenses,
      cashFlowSafeToSpendStatus: summary.safeToSpendStatus,
      upcomingExpenses: upcoming,
      allExpenses: allExpenses,
      categoriesById: categories,
    );
  }

  return DashboardState(
    referenceDate: kFixtureReferenceDate,
    displayMode: mode,
    monthlyIncome: monthlyIncome,
    safeToSpendStatus: summary.safeToSpendStatus,
    totalMonthlyExpenses: summary.totalExpenses,
    debitedThisMonth: summary.debitedExpenses,
    remainingThisMonth: summary.remainingExpenses,
    upcomingExpenses: upcoming,
    allExpenses: allExpenses,
    categoriesById: categories,
  );
}

/// 1. Empty state: no active budget and zero recurring expenses.
@AlNettoPreview(name: 'Dashboard — Empty State', group: 'Dashboard')
Widget previewDashboardEmpty(BuildContext context, PreviewVariant variant) {
  final state = DashboardState(
    referenceDate: kFixtureReferenceDate,
    totalMonthlyExpenses: const Money.fromCents(0),
    debitedThisMonth: const Money.fromCents(0),
    remainingThisMonth: const Money.fromCents(0),
    upcomingExpenses: const [],
    allExpenses: const [],
    categoriesById: {for (final c in kFixtureCategories) c.id: c},
  );

  return DashboardPreviewHost(variant: variant, stateStream: Stream.value(state));
}

/// 2. Comfortable margin state: standard expenses comfortably below generous income.
@AlNettoPreview(name: 'Dashboard — Comfortable Margin', group: 'Dashboard')
Widget previewDashboardComfortableMargin(BuildContext context, PreviewVariant variant) {
  final isIt = (Localizations.maybeLocaleOf(context)?.languageCode ?? 'it') == 'it';
  final active = buildRealisticExpenses(isIt: isIt);
  final state = _buildDashboardState(
    activeExpenses: active,
    allExpenses: active,
    incomeCents: 240000,
  );

  return DashboardPreviewHost(variant: variant, stateStream: Stream.value(state));
}

/// 3. Constrained margin state: expenses exceed 85% warning threshold.
@AlNettoPreview(name: 'Dashboard — Constrained Margin', group: 'Dashboard')
Widget previewDashboardConstrainedMargin(BuildContext context, PreviewVariant variant) {
  final isIt = (Localizations.maybeLocaleOf(context)?.languageCode ?? 'it') == 'it';
  final active = localizeExpenses(kFixtureActiveExpenses, isIt: isIt);
  final all = localizeExpenses(kFixtureAllExpenses, isIt: isIt);
  final state = _buildDashboardState(activeExpenses: active, allExpenses: all, incomeCents: 210000);

  return DashboardPreviewHost(variant: variant, stateStream: Stream.value(state));
}

/// 4. Deficit state: expenses exceed income.
@AlNettoPreview(name: 'Dashboard — Deficit', group: 'Dashboard')
Widget previewDashboardDeficit(BuildContext context, PreviewVariant variant) {
  final isIt = (Localizations.maybeLocaleOf(context)?.languageCode ?? 'it') == 'it';
  final active = localizeExpenses(kFixtureActiveExpenses, isIt: isIt);
  final all = localizeExpenses(kFixtureAllExpenses, isIt: isIt);
  final state = _buildDashboardState(activeExpenses: active, allExpenses: all, incomeCents: 100000);

  return DashboardPreviewHost(variant: variant, stateStream: Stream.value(state));
}

/// 5. Cash Flow perspective: real monthly cash outflows rather than normalized accrual.
@AlNettoPreview(name: 'Dashboard — Cash Flow Mode', group: 'Dashboard')
Widget previewDashboardCashFlow(BuildContext context, PreviewVariant variant) {
  final isIt = (Localizations.maybeLocaleOf(context)?.languageCode ?? 'it') == 'it';
  final active = buildRealisticExpenses(isIt: isIt);
  final state = _buildDashboardState(
    activeExpenses: active,
    allExpenses: active,
    incomeCents: 240000,
    mode: DashboardDisplayMode.cashFlow,
  );

  return DashboardPreviewHost(variant: variant, stateStream: Stream.value(state));
}

/// 6. Error state: controller emits an asynchronous error.
@AlNettoPreview(name: 'Dashboard — Error Failure', group: 'Dashboard')
Widget previewDashboardError(BuildContext context, PreviewVariant variant) {
  return DashboardPreviewHost(
    variant: variant,
    stateStream: Stream.error(
      const StorageFailure(operation: 'watchExpenses', reason: 'Database lock'),
    ),
  );
}
