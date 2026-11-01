import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto/features/dashboard/presentation/previews/dashboard_preview_helpers.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

// ============================================================================
// 5 MANDATORY PREVIEWS FOR DASHBOARD SCREEN
// ============================================================================

/// 1. Empty state: no active budget and zero recurring expenses.
@AlNettoPreview(name: 'Dashboard — Empty State', group: 'Dashboard')
Widget previewDashboardEmpty(BuildContext context, PreviewVariant variant) {
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');
  final state = DashboardState(
    referenceDate: kFixtureReferenceDate,
    totalMonthlyExpenses: const Money.fromCents(0),
    debitedThisMonth: const Money.fromCents(0),
    remainingThisMonth: const Money.fromCents(0),
    upcomingExpenses: const [],
    allExpenses: const [],
    categoriesById: {for (final c in kFixtureCategories) c.id: c},
  );

  return DashboardPreviewHost(
    variant: variant,
    stateStream: Stream.value(state),
    locale: effectiveLocale,
  );
}

/// 2. Under budget state: standard expenses comfortably below generous budget.
@AlNettoPreview(name: 'Dashboard — Under Budget', group: 'Dashboard')
Widget previewDashboardUnderBudget(BuildContext context, PreviewVariant variant) {
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');
  final isIt = effectiveLocale.languageCode == 'it';
  final active = buildRealisticExpenses(isIt: isIt);

  final totalMonthly = active.totalMonthlyEquivalent();
  final debited = active.debitedThisMonthAt(kFixtureReferenceDate);
  final remaining = active.remainingThisMonthAt(kFixtureReferenceDate);
  final budget = Budget.fromTrusted(
    id: const BudgetId.fromTrusted('bgt-store-realistic'),
    monthlyLimit: const Money.fromCents(240000),
    effectiveFrom: DateTime(2026),
  );
  final monthlyIncome = MonthlyIncome(
    yearMonth: YearMonth(2026, 11),
    baseIncome: const Money.fromCents(240000),
  );
  final safeStatus = SafeToSpendStatus.calculate(
    totalExpenses: totalMonthly,
    effectiveIncome: monthlyIncome.effectiveIncome,
  );
  final status = BudgetStatus.calculate(
    totalExpenses: totalMonthly,
    budgetLimit: budget.monthlyLimit,
  );

  final state = DashboardState(
    referenceDate: kFixtureReferenceDate,
    monthlyIncome: monthlyIncome,
    safeToSpendStatus: safeStatus,
    activeBudget: budget,
    totalMonthlyExpenses: totalMonthly,
    debitedThisMonth: debited,
    remainingThisMonth: remaining,
    budgetStatus: status,
    upcomingExpenses: active,
    allExpenses: active,
    categoriesById: {for (final c in kFixtureCategories) c.id: c},
  );

  return DashboardPreviewHost(
    variant: variant,
    stateStream: Stream.value(state),
    locale: effectiveLocale,
  );
}

/// 3. Near limit state: expenses exceed 85% warning threshold.
@AlNettoPreview(name: 'Dashboard — Near Limit Warning', group: 'Dashboard')
Widget previewDashboardNearLimit(BuildContext context, PreviewVariant variant) {
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');
  final isIt = effectiveLocale.languageCode == 'it';
  final active = localizeExpenses(kFixtureActiveExpenses, isIt: isIt);
  final all = localizeExpenses(kFixtureAllExpenses, isIt: isIt);

  final totalMonthly = active.totalMonthlyEquivalent();
  final debited = active.debitedThisMonthAt(kFixtureReferenceDate);
  final remaining = active.remainingThisMonthAt(kFixtureReferenceDate);
  final budget = Budget(
    id: const BudgetId.fromTrusted('bgt-near'),
    monthlyLimit: const Money.fromCents(210000),
    effectiveFrom: DateTime(2026),
  );
  final monthlyIncome = MonthlyIncome(
    yearMonth: YearMonth(2026, 11),
    baseIncome: const Money.fromCents(210000),
  );
  final safeStatus = SafeToSpendStatus.calculate(
    totalExpenses: totalMonthly,
    effectiveIncome: monthlyIncome.effectiveIncome,
  );
  final status = BudgetStatus.calculate(
    totalExpenses: totalMonthly,
    budgetLimit: budget.monthlyLimit,
  );

  final state = DashboardState(
    referenceDate: kFixtureReferenceDate,
    monthlyIncome: monthlyIncome,
    safeToSpendStatus: safeStatus,
    activeBudget: budget,
    totalMonthlyExpenses: totalMonthly,
    debitedThisMonth: debited,
    remainingThisMonth: remaining,
    budgetStatus: status,
    upcomingExpenses: active,
    allExpenses: all,
    categoriesById: {for (final c in kFixtureCategories) c.id: c},
  );

  return DashboardPreviewHost(
    variant: variant,
    stateStream: Stream.value(state),
    locale: effectiveLocale,
  );
}

/// 4. Over budget state: expenses exceed tight budget.
@AlNettoPreview(name: 'Dashboard — Over Budget', group: 'Dashboard')
Widget previewDashboardOverBudget(BuildContext context, PreviewVariant variant) {
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');
  final isIt = effectiveLocale.languageCode == 'it';
  final active = localizeExpenses(kFixtureActiveExpenses, isIt: isIt);
  final all = localizeExpenses(kFixtureAllExpenses, isIt: isIt);

  final totalMonthly = active.totalMonthlyEquivalent();
  final debited = active.debitedThisMonthAt(kFixtureReferenceDate);
  final remaining = active.remainingThisMonthAt(kFixtureReferenceDate);
  final budget = kFixtureBudgetTight;
  final monthlyIncome = MonthlyIncome(
    yearMonth: YearMonth(2026, 11),
    baseIncome: budget.monthlyLimit,
  );
  final safeStatus = SafeToSpendStatus.calculate(
    totalExpenses: totalMonthly,
    effectiveIncome: monthlyIncome.effectiveIncome,
  );
  final status = BudgetStatus.calculate(
    totalExpenses: totalMonthly,
    budgetLimit: budget.monthlyLimit,
  );

  final state = DashboardState(
    referenceDate: kFixtureReferenceDate,
    monthlyIncome: monthlyIncome,
    safeToSpendStatus: safeStatus,
    activeBudget: budget,
    totalMonthlyExpenses: totalMonthly,
    debitedThisMonth: debited,
    remainingThisMonth: remaining,
    budgetStatus: status,
    upcomingExpenses: active,
    allExpenses: all,
    categoriesById: {for (final c in kFixtureCategories) c.id: c},
  );

  return DashboardPreviewHost(
    variant: variant,
    stateStream: Stream.value(state),
    locale: effectiveLocale,
  );
}

/// 5. Error state: controller emits an asynchronous error.
@AlNettoPreview(name: 'Dashboard — Error Failure', group: 'Dashboard')
Widget previewDashboardError(BuildContext context, PreviewVariant variant) {
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');
  return DashboardPreviewHost(
    variant: variant,
    stateStream: Stream.error(
      const StorageFailure(operation: 'watchExpenses', reason: 'Database lock'),
    ),
    locale: effectiveLocale,
  );
}
