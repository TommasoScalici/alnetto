import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto/features/dashboard/presentation/previews/dashboard_preview_helpers.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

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

/// 2. Comfortable margin state: standard expenses comfortably below generous income.
@AlNettoPreview(name: 'Dashboard — Comfortable Margin', group: 'Dashboard')
Widget previewDashboardComfortableMargin(BuildContext context, PreviewVariant variant) {
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');
  final isIt = effectiveLocale.languageCode == 'it';
  final active = buildRealisticExpenses(isIt: isIt);

  final totalMonthly = active.totalMonthlyEquivalent();
  final debited = active.debitedThisMonthAt(kFixtureReferenceDate);
  final remaining = active.remainingThisMonthAt(kFixtureReferenceDate);
  final monthlyIncome = MonthlyIncome(
    yearMonth: YearMonth(2026, 11),
    baseIncome: const Money.fromCents(240000),
  );
  final safeStatus = SafeToSpendStatus.calculate(
    totalExpenses: totalMonthly,
    effectiveIncome: monthlyIncome.effectiveIncome,
  );

  final state = DashboardState(
    referenceDate: kFixtureReferenceDate,
    monthlyIncome: monthlyIncome,
    safeToSpendStatus: safeStatus,
    totalMonthlyExpenses: totalMonthly,
    debitedThisMonth: debited,
    remainingThisMonth: remaining,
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

/// 3. Constrained margin state: expenses exceed 85% warning threshold.
@AlNettoPreview(name: 'Dashboard — Constrained Margin', group: 'Dashboard')
Widget previewDashboardConstrainedMargin(BuildContext context, PreviewVariant variant) {
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');
  final isIt = effectiveLocale.languageCode == 'it';
  final active = localizeExpenses(kFixtureActiveExpenses, isIt: isIt);
  final all = localizeExpenses(kFixtureAllExpenses, isIt: isIt);

  final totalMonthly = active.totalMonthlyEquivalent();
  final debited = active.debitedThisMonthAt(kFixtureReferenceDate);
  final remaining = active.remainingThisMonthAt(kFixtureReferenceDate);
  final monthlyIncome = MonthlyIncome(
    yearMonth: YearMonth(2026, 11),
    baseIncome: const Money.fromCents(210000),
  );
  final safeStatus = SafeToSpendStatus.calculate(
    totalExpenses: totalMonthly,
    effectiveIncome: monthlyIncome.effectiveIncome,
  );

  final state = DashboardState(
    referenceDate: kFixtureReferenceDate,
    monthlyIncome: monthlyIncome,
    safeToSpendStatus: safeStatus,
    totalMonthlyExpenses: totalMonthly,
    debitedThisMonth: debited,
    remainingThisMonth: remaining,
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

/// 4. Deficit state: expenses exceed income.
@AlNettoPreview(name: 'Dashboard — Deficit', group: 'Dashboard')
Widget previewDashboardDeficit(BuildContext context, PreviewVariant variant) {
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');
  final isIt = effectiveLocale.languageCode == 'it';
  final active = localizeExpenses(kFixtureActiveExpenses, isIt: isIt);
  final all = localizeExpenses(kFixtureAllExpenses, isIt: isIt);

  final totalMonthly = active.totalMonthlyEquivalent();
  final debited = active.debitedThisMonthAt(kFixtureReferenceDate);
  final remaining = active.remainingThisMonthAt(kFixtureReferenceDate);
  final monthlyIncome = MonthlyIncome(
    yearMonth: YearMonth(2026, 11),
    baseIncome: const Money.fromCents(100000),
  );
  final safeStatus = SafeToSpendStatus.calculate(
    totalExpenses: totalMonthly,
    effectiveIncome: monthlyIncome.effectiveIncome,
  );

  final state = DashboardState(
    referenceDate: kFixtureReferenceDate,
    monthlyIncome: monthlyIncome,
    safeToSpendStatus: safeStatus,
    totalMonthlyExpenses: totalMonthly,
    debitedThisMonth: debited,
    remainingThisMonth: remaining,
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
