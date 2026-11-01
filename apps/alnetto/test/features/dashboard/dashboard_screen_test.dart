import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_insight_banner.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_month_capsule.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_card.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_kpis.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_upcoming_list.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/monthly_income_override_sheet.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_alnetto.dart';

class _FakeDashboardController extends DashboardController {
  _FakeDashboardController(this._stream);
  final Stream<DashboardState> _stream;

  @override
  Stream<DashboardState> build() => _stream;
}

void main() {
  group('DashboardScreen Tests', () {
    testWidgets('renders empty state correctly with no budget and no expenses', (tester) async {
      final state = DashboardState(
        referenceDate: kFixtureReferenceDate,
        totalMonthlyExpenses: const Money.fromCents(0),
        debitedThisMonth: const Money.fromCents(0),
        remainingThisMonth: const Money.fromCents(0),
        upcomingExpenses: const [],
        allExpenses: const [],
        categoriesById: {for (final c in kFixtureCategories) c.id: c},
      );

      await tester.pumpAlNetto(
        child: const DashboardScreen(),
        overrides: [
          dashboardControllerProvider.overrideWith(
            () => _FakeDashboardController(Stream.value(state)),
          ),
        ],
      );

      // Verify Screen Elements
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.byType(DashboardMonthCapsule), findsOneWidget);
      expect(find.byType(DashboardSummaryCard), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Imposta stipendio'), findsOneWidget);

      expect(find.byType(DashboardInsightBanner), findsOneWidget);
      expect(find.byType(DashboardUpcomingList), findsOneWidget);
      expect(find.byType(AnEmptyState), findsOneWidget);
      expect(find.text('Nessuna spesa registrata'), findsOneWidget);
      expect(find.text('Aggiungi prima spesa'), findsOneWidget);

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.text('Nuova spesa'), findsOneWidget);
    });

    testWidgets('opens MonthlyIncomeOverrideSheet when tapping Imposta stipendio CTA', (
      tester,
    ) async {
      final state = DashboardState(
        referenceDate: kFixtureReferenceDate,
        totalMonthlyExpenses: const Money.fromCents(0),
        debitedThisMonth: const Money.fromCents(0),
        remainingThisMonth: const Money.fromCents(0),
        upcomingExpenses: const [],
        allExpenses: const [],
        categoriesById: {for (final c in kFixtureCategories) c.id: c},
      );

      await tester.pumpAlNetto(
        child: const DashboardScreen(),
        overrides: [
          dashboardControllerProvider.overrideWith(
            () => _FakeDashboardController(Stream.value(state)),
          ),
        ],
      );

      await tester.tap(find.widgetWithText(TextButton, 'Imposta stipendio'));
      await tester.pumpAndSettle();

      expect(find.byType(MonthlyIncomeOverrideSheet), findsOneWidget);
    });

    testWidgets('renders comfortable margin state with safe-to-spend and KPI tiles', (
      tester,
    ) async {
      final totalMonthly = kFixtureActiveExpenses.totalMonthlyEquivalent();
      final debited = kFixtureActiveExpenses.debitedThisMonthAt(kFixtureReferenceDate);
      final remaining = kFixtureActiveExpenses.remainingThisMonthAt(kFixtureReferenceDate);
      final budget = kFixtureBudgetGenerous;
      final status = BudgetStatus.calculate(
        totalExpenses: totalMonthly,
        budgetLimit: budget.monthlyLimit,
      );
      final ym = YearMonth(kFixtureReferenceDate.year, kFixtureReferenceDate.month);
      final income = MonthlyIncome(yearMonth: ym, baseIncome: budget.monthlyLimit);
      final safeStatus = SafeToSpendStatus.calculate(
        totalExpenses: totalMonthly,
        effectiveIncome: budget.monthlyLimit,
      );

      final state = DashboardState(
        referenceDate: kFixtureReferenceDate,
        activeBudget: budget,
        monthlyIncome: income,
        safeToSpendStatus: safeStatus,
        totalMonthlyExpenses: totalMonthly,
        debitedThisMonth: debited,
        remainingThisMonth: remaining,
        budgetStatus: status,
        upcomingExpenses: kFixtureActiveExpenses,
        allExpenses: kFixtureAllExpenses,
        categoriesById: {for (final c in kFixtureCategories) c.id: c},
      );

      await tester.pumpAlNetto(
        child: const DashboardScreen(),
        overrides: [
          dashboardControllerProvider.overrideWith(
            () => _FakeDashboardController(Stream.value(state)),
          ),
        ],
      );

      expect(find.byType(DashboardMonthCapsule), findsOneWidget);
      expect(find.byType(DashboardSummaryCard), findsOneWidget);
      expect(find.byType(IncomeKpiTile), findsOneWidget);
      expect(find.byType(FixedExpensesKpiTile), findsOneWidget);
      expect(find.byType(DebitsProgressBar), findsOneWidget);
      expect(find.text('AL NETTO PER TE'), findsOneWidget);
      expect(find.text('Nel limite'), findsOneWidget);

      expect(find.byType(DashboardInsightBanner), findsOneWidget);
      expect(find.byType(AnSectionHeader), findsOneWidget);
      expect(find.text('Prossime scadenze'), findsOneWidget);
      expect(find.byType(AnExpenseTile), findsWidgets);
    });

    testWidgets('renders deficit safe-to-spend status correctly', (tester) async {
      final totalMonthly = kFixtureActiveExpenses.totalMonthlyEquivalent();
      final debited = kFixtureActiveExpenses.debitedThisMonthAt(kFixtureReferenceDate);
      final remaining = kFixtureActiveExpenses.remainingThisMonthAt(kFixtureReferenceDate);
      final budget = kFixtureBudgetTight;
      final status = BudgetStatus.calculate(
        totalExpenses: totalMonthly,
        budgetLimit: budget.monthlyLimit,
      );
      final ym = YearMonth(kFixtureReferenceDate.year, kFixtureReferenceDate.month);
      final income = MonthlyIncome(yearMonth: ym, baseIncome: budget.monthlyLimit);

      final safeStatus = SafeToSpendStatus.calculate(
        totalExpenses: totalMonthly,
        effectiveIncome: budget.monthlyLimit,
      );

      final state = DashboardState(
        referenceDate: kFixtureReferenceDate,
        activeBudget: budget,
        monthlyIncome: income,
        safeToSpendStatus: safeStatus,
        totalMonthlyExpenses: totalMonthly,
        debitedThisMonth: debited,
        remainingThisMonth: remaining,
        budgetStatus: status,
        upcomingExpenses: kFixtureActiveExpenses,
        allExpenses: kFixtureAllExpenses,
        categoriesById: {for (final c in kFixtureCategories) c.id: c},
      );

      await tester.pumpAlNetto(
        child: const DashboardScreen(),
        overrides: [
          dashboardControllerProvider.overrideWith(
            () => _FakeDashboardController(Stream.value(state)),
          ),
        ],
      );

      expect(find.byType(IncomeKpiTile), findsOneWidget);
      expect(find.byType(FixedExpensesKpiTile), findsOneWidget);
      expect(find.text('Disavanzo'), findsOneWidget);
    });

    testWidgets('renders error view on stream failure and allows reload', (tester) async {
      await tester.pumpAlNetto(
        child: const DashboardScreen(),
        overrides: [
          dashboardControllerProvider.overrideWith(
            () => _FakeDashboardController(Stream.error(Exception('Database error'))),
          ),
        ],
      );

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('Impossibile caricare la dashboard'), findsOneWidget);
      expect(find.text('Ricarica'), findsOneWidget);
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      final totalMonthly = kFixtureActiveExpenses.totalMonthlyEquivalent();
      final debited = kFixtureActiveExpenses.debitedThisMonthAt(kFixtureReferenceDate);
      final remaining = kFixtureActiveExpenses.remainingThisMonthAt(kFixtureReferenceDate);
      final budget = kFixtureBudgetGenerous;
      final status = BudgetStatus.calculate(
        totalExpenses: totalMonthly,
        budgetLimit: budget.monthlyLimit,
      );
      final ym = YearMonth(kFixtureReferenceDate.year, kFixtureReferenceDate.month);
      final income = MonthlyIncome(yearMonth: ym, baseIncome: budget.monthlyLimit);

      final safeStatus = SafeToSpendStatus.calculate(
        totalExpenses: totalMonthly,
        effectiveIncome: budget.monthlyLimit,
      );

      final state = DashboardState(
        referenceDate: kFixtureReferenceDate,
        activeBudget: budget,
        monthlyIncome: income,
        safeToSpendStatus: safeStatus,
        totalMonthlyExpenses: totalMonthly,
        debitedThisMonth: debited,
        remainingThisMonth: remaining,
        budgetStatus: status,
        upcomingExpenses: kFixtureActiveExpenses,
        allExpenses: kFixtureAllExpenses,
        categoriesById: {for (final c in kFixtureCategories) c.id: c},
      );

      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpAlNetto(
        child: const DashboardScreen(),
        overrides: [
          dashboardControllerProvider.overrideWith(
            () => _FakeDashboardController(Stream.value(state)),
          ),
        ],
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(DashboardScreen), findsOneWidget);
    });
  });
}
