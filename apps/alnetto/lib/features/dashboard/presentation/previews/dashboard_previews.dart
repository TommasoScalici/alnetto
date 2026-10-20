import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ============================================================================
// PREVIEW HOST WIDGET
// ============================================================================

/// Host wrapper rendering the real [DashboardScreen] with an overridden controller.
class DashboardPreviewHost extends StatelessWidget {
  /// Creates a [DashboardPreviewHost].
  const DashboardPreviewHost({required this.variant, required this.stateStream, super.key});

  /// The active preview variant (Light, Dark, 200% text scale).
  final PreviewVariant variant;

  /// The mock/fixture stream emitted by the preview controller.
  final Stream<DashboardState> stateStream;

  @override
  Widget build(BuildContext context) {
    final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;

    final container = ProviderContainer(
      overrides: [
        dashboardControllerProvider.overrideWith(() => _StaticDashboardController(stateStream)),
      ],
    );

    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: variant.textScaler, platformBrightness: variant.brightness),
          child: const DashboardScreen(),
        ),
      ),
    );
  }
}

class _StaticDashboardController extends DashboardController {
  _StaticDashboardController(this._stream);
  final Stream<DashboardState> _stream;

  @override
  Stream<DashboardState> build() => _stream;
}

// ============================================================================
// 5 MANDATORY PREVIEWS FOR DASHBOARD SCREEN
// ============================================================================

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

/// 2. Under budget state: standard expenses comfortably below generous budget.
@AlNettoPreview(name: 'Dashboard — Under Budget', group: 'Dashboard')
Widget previewDashboardUnderBudget(BuildContext context, PreviewVariant variant) {
  final totalMonthly = kFixtureActiveExpenses.totalMonthlyEquivalent();
  final debited = kFixtureActiveExpenses.debitedThisMonthAt(kFixtureReferenceDate);
  final remaining = kFixtureActiveExpenses.remainingThisMonthAt(kFixtureReferenceDate);
  final budget = kFixtureBudgetGenerous;
  final status = BudgetStatus.calculate(
    totalExpenses: totalMonthly,
    budgetLimit: budget.monthlyLimit,
  );

  final state = DashboardState(
    referenceDate: kFixtureReferenceDate,
    activeBudget: budget,
    totalMonthlyExpenses: totalMonthly,
    debitedThisMonth: debited,
    remainingThisMonth: remaining,
    budgetStatus: status,
    upcomingExpenses: kFixtureActiveExpenses,
    allExpenses: kFixtureAllExpenses,
    categoriesById: {for (final c in kFixtureCategories) c.id: c},
  );

  return DashboardPreviewHost(variant: variant, stateStream: Stream.value(state));
}

/// 3. Near limit state: expenses exceed 85% warning threshold.
@AlNettoPreview(name: 'Dashboard — Near Limit Warning', group: 'Dashboard')
Widget previewDashboardNearLimit(BuildContext context, PreviewVariant variant) {
  final totalMonthly = kFixtureActiveExpenses.totalMonthlyEquivalent();
  final debited = kFixtureActiveExpenses.debitedThisMonthAt(kFixtureReferenceDate);
  final remaining = kFixtureActiveExpenses.remainingThisMonthAt(kFixtureReferenceDate);

  // Set budget of 2100 EUR -> 1824.66 / 2100 ~= 86.9% (NearLimit)
  final budget = Budget(
    id: const BudgetId.fromTrusted('bgt-near'),
    monthlyLimit: const Money.fromCents(210000),
    effectiveFrom: DateTime(2026),
  );
  final status = BudgetStatus.calculate(
    totalExpenses: totalMonthly,
    budgetLimit: budget.monthlyLimit,
  );

  final state = DashboardState(
    referenceDate: kFixtureReferenceDate,
    activeBudget: budget,
    totalMonthlyExpenses: totalMonthly,
    debitedThisMonth: debited,
    remainingThisMonth: remaining,
    budgetStatus: status,
    upcomingExpenses: kFixtureActiveExpenses,
    allExpenses: kFixtureAllExpenses,
    categoriesById: {for (final c in kFixtureCategories) c.id: c},
  );

  return DashboardPreviewHost(variant: variant, stateStream: Stream.value(state));
}

/// 4. Over budget state: expenses exceed tight budget.
@AlNettoPreview(name: 'Dashboard — Over Budget', group: 'Dashboard')
Widget previewDashboardOverBudget(BuildContext context, PreviewVariant variant) {
  final totalMonthly = kFixtureActiveExpenses.totalMonthlyEquivalent();
  final debited = kFixtureActiveExpenses.debitedThisMonthAt(kFixtureReferenceDate);
  final remaining = kFixtureActiveExpenses.remainingThisMonthAt(kFixtureReferenceDate);
  final budget = kFixtureBudgetTight;
  final status = BudgetStatus.calculate(
    totalExpenses: totalMonthly,
    budgetLimit: budget.monthlyLimit,
  );

  final state = DashboardState(
    referenceDate: kFixtureReferenceDate,
    activeBudget: budget,
    totalMonthlyExpenses: totalMonthly,
    debitedThisMonth: debited,
    remainingThisMonth: remaining,
    budgetStatus: status,
    upcomingExpenses: kFixtureActiveExpenses,
    allExpenses: kFixtureAllExpenses,
    categoriesById: {for (final c in kFixtureCategories) c.id: c},
  );

  return DashboardPreviewHost(variant: variant, stateStream: Stream.value(state));
}

/// 5. Error state: controller emits an asynchronous error.
@AlNettoPreview(name: 'Dashboard — Error Failure', group: 'Dashboard')
Widget previewDashboardError(BuildContext context, PreviewVariant variant) {
  return DashboardPreviewHost(
    variant: variant,
    stateStream: Stream.error(
      const StorageFailure(operation: 'watchExpenses', reason: 'Database lock'),
    ),
  );
}
