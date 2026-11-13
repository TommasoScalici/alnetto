import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_insight_banner.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_month_capsule.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_card.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_kpis.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_upcoming_list.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/monthly_income_override_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/income_editor_dialog.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

class _FakeDashboardController extends DashboardController {
  _FakeDashboardController(this._stream);
  final Stream<DashboardState> _stream;
  Money? savedBaseIncome;

  @override
  Stream<DashboardState> build() => _stream;

  @override
  Future<void> setBaseIncome(Money? income) async {
    savedBaseIncome = income;
  }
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

    testWidgets(
      'opens IncomeEditorDialog and sets base income when tapping Imposta stipendio CTA',
      (tester) async {
        final state = DashboardState(
          referenceDate: kFixtureReferenceDate,
          totalMonthlyExpenses: const Money.fromCents(0),
          debitedThisMonth: const Money.fromCents(0),
          remainingThisMonth: const Money.fromCents(0),
          upcomingExpenses: const [],
          allExpenses: const [],
          categoriesById: {for (final c in kFixtureCategories) c.id: c},
        );
        final controller = _FakeDashboardController(Stream.value(state));

        await tester.pumpAlNetto(
          child: const DashboardScreen(),
          overrides: [dashboardControllerProvider.overrideWith(() => controller)],
        );

        await tester.tap(find.widgetWithText(TextButton, 'Imposta stipendio'));
        await tester.pumpAndSettle();

        expect(find.byType(IncomeEditorDialog), findsOneWidget);
        expect(find.byType(MonthlyIncomeOverrideSheet), findsNothing);

        await tester.enterText(find.byType(TextField), '2000');
        await tester.tap(find.widgetWithText(FilledButton, 'Salva'));
        await tester.pumpAndSettle();

        expect(find.byType(IncomeEditorDialog), findsNothing);
        expect(controller.savedBaseIncome, equals(const Money.fromCents(200000)));
      },
    );

    testWidgets('opens MonthlyIncomeOverrideSheet when tapping IncomeKpiTile with base income', (
      tester,
    ) async {
      final ym = YearMonth(kFixtureReferenceDate.year, kFixtureReferenceDate.month);
      final state = DashboardState(
        referenceDate: kFixtureReferenceDate,
        monthlyIncome: MonthlyIncome(yearMonth: ym, baseIncome: const Money.fromCents(250000)),
        safeToSpendStatus: SafeToSpendStatus.calculate(
          totalExpenses: const Money.zero(),
          effectiveIncome: const Money.fromCents(250000),
        ),
        totalMonthlyExpenses: const Money.zero(),
        debitedThisMonth: const Money.zero(),
        remainingThisMonth: const Money.zero(),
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

      await tester.tap(find.byType(IncomeKpiTile));
      await tester.pumpAndSettle();

      expect(find.byType(MonthlyIncomeOverrideSheet), findsOneWidget);
      expect(find.byType(IncomeEditorDialog), findsNothing);
    });

    testWidgets(
      'opens MonthlyIncomeOverrideSheet when tapping IncomeKpiTile with override and no base income',
      (tester) async {
        final ym = YearMonth(kFixtureReferenceDate.year, kFixtureReferenceDate.month);
        final state = DashboardState(
          referenceDate: kFixtureReferenceDate,
          monthlyIncome: MonthlyIncome(
            yearMonth: ym,
            incomeOverride: MonthlyIncomeOverride(
              id: IncomeOverrideId('ovr-1'),
              yearMonth: ym,
              amount: const Money.fromCents(180000),
              createdAt: kFixtureReferenceDate,
              updatedAt: kFixtureReferenceDate,
            ),
          ),
          safeToSpendStatus: SafeToSpendStatus.calculate(
            totalExpenses: const Money.zero(),
            effectiveIncome: const Money.fromCents(180000),
          ),
          totalMonthlyExpenses: const Money.zero(),
          debitedThisMonth: const Money.zero(),
          remainingThisMonth: const Money.zero(),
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

        await tester.tap(find.byType(IncomeKpiTile));
        await tester.pumpAndSettle();

        expect(find.byType(MonthlyIncomeOverrideSheet), findsOneWidget);
        expect(find.byType(IncomeEditorDialog), findsNothing);
      },
    );

    testWidgets('persists base income from Dashboard CTA and reactively updates Safe to Spend', (
      tester,
    ) async {
      final fakeClock = FakeClock(DateTime(2026, 11, 15));
      final store = await tester.pumpAlNetto(child: const DashboardScreen(), clock: fakeClock);

      expect(find.widgetWithText(TextButton, 'Imposta stipendio'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Imposta stipendio'));
      await tester.pumpAndSettle();

      expect(find.byType(IncomeEditorDialog), findsOneWidget);

      await tester.enterText(find.byType(TextField), '2500');
      await tester.tap(find.widgetWithText(FilledButton, 'Salva'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextButton, 'Imposta stipendio'), findsNothing);
      expect(find.text('Nel limite'), findsOneWidget);
      expect(await store.incomes.getBaseIncome(), equals(const Money.fromCents(250000)));
    });

    testWidgets('renders comfortable margin state with safe-to-spend and KPI tiles', (
      tester,
    ) async {
      final totalMonthly = kFixtureActiveExpenses.totalMonthlyEquivalent();
      final debited = kFixtureActiveExpenses.debitedThisMonthAt(kFixtureReferenceDate);
      final remaining = kFixtureActiveExpenses.remainingThisMonthAt(kFixtureReferenceDate);
      const baseIncome = Money.fromCents(250000);
      final ym = YearMonth(kFixtureReferenceDate.year, kFixtureReferenceDate.month);
      final income = MonthlyIncome(yearMonth: ym, baseIncome: baseIncome);
      final safeStatus = SafeToSpendStatus.calculate(
        totalExpenses: totalMonthly,
        effectiveIncome: baseIncome,
      );

      final state = DashboardState(
        referenceDate: kFixtureReferenceDate,
        monthlyIncome: income,
        safeToSpendStatus: safeStatus,
        totalMonthlyExpenses: totalMonthly,
        debitedThisMonth: debited,
        remainingThisMonth: remaining,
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
      const baseIncome = Money.fromCents(100000);
      final ym = YearMonth(kFixtureReferenceDate.year, kFixtureReferenceDate.month);
      final income = MonthlyIncome(yearMonth: ym, baseIncome: baseIncome);

      final safeStatus = SafeToSpendStatus.calculate(
        totalExpenses: totalMonthly,
        effectiveIncome: baseIncome,
      );

      final state = DashboardState(
        referenceDate: kFixtureReferenceDate,
        monthlyIncome: income,
        safeToSpendStatus: safeStatus,
        totalMonthlyExpenses: totalMonthly,
        debitedThisMonth: debited,
        remainingThisMonth: remaining,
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
      const baseIncome = Money.fromCents(250000);
      final ym = YearMonth(kFixtureReferenceDate.year, kFixtureReferenceDate.month);
      final income = MonthlyIncome(yearMonth: ym, baseIncome: baseIncome);

      final safeStatus = SafeToSpendStatus.calculate(
        totalExpenses: totalMonthly,
        effectiveIncome: baseIncome,
      );

      final state = DashboardState(
        referenceDate: kFixtureReferenceDate,
        monthlyIncome: income,
        safeToSpendStatus: safeStatus,
        totalMonthlyExpenses: totalMonthly,
        debitedThisMonth: debited,
        remainingThisMonth: remaining,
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
