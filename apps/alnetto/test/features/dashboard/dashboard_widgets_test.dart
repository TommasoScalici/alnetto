import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_insight_banner.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_month_capsule.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_card.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_kpis.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_upcoming_list.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  final catCasa = Category(
    id: const CategoryId.fromTrusted('cat-casa'),
    name: 'Casa',
    iconKey: 'home',
    colorKey: 'primary',
  );

  final catUtenze = Category(
    id: const CategoryId.fromTrusted('cat-utenze'),
    name: 'Utenze',
    iconKey: 'bolt',
    colorKey: 'tertiary',
  );

  group('DashboardSummaryCard', () {
    testWidgets('renders monthly total and debited/remaining breakdown', (tester) async {
      await tester.pumpAlNetto(
        child: DashboardSummaryCard(
          totalMonthlyExpenses: const Money.fromCents(65000),
          debitedThisMonth: const Money.fromCents(20000),
          remainingThisMonth: const Money.fromCents(45000),
          onEditIncomePressed: () {},
        ),
      );

      expect(find.text('AL NETTO PER TE'), findsOneWidget);
      expect(find.byType(IncomeKpiTile), findsOneWidget);
      expect(find.byType(FixedExpensesKpiTile), findsOneWidget);
      expect(find.byType(DebitsProgressBar), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Imposta stipendio'), findsOneWidget);
    });

    testWidgets('triggers onEditIncomePressed when no-income CTA is tapped', (tester) async {
      var tapped = false;

      await tester.pumpAlNetto(
        child: DashboardSummaryCard(
          totalMonthlyExpenses: const Money.fromCents(65000),
          debitedThisMonth: const Money.fromCents(20000),
          remainingThisMonth: const Money.fromCents(45000),
          onEditIncomePressed: () => tapped = true,
        ),
      );

      await tester.tap(find.widgetWithText(TextButton, 'Imposta stipendio'));
      expect(tapped, isTrue);
    });

    testWidgets(
      'renders KPIs, safe-to-spend amount, and badge when income and status are provided',
      (tester) async {
        const totalMonthly = Money.fromCents(65000);
        const baseIncome = Money.fromCents(200000);
        const ym = YearMonth.fromTrusted(2026, 10);
        const income = MonthlyIncome(yearMonth: ym, baseIncome: baseIncome);
        final status = SafeToSpendStatus.calculate(
          totalExpenses: totalMonthly,
          effectiveIncome: baseIncome,
        );

        await tester.pumpAlNetto(
          child: DashboardSummaryCard(
            totalMonthlyExpenses: totalMonthly,
            debitedThisMonth: const Money.fromCents(20000),
            remainingThisMonth: const Money.fromCents(45000),
            monthlyIncome: income,
            safeToSpendStatus: status,
          ),
        );

        expect(find.text('AL NETTO PER TE'), findsOneWidget);
        expect(find.byType(IncomeKpiTile), findsOneWidget);
        expect(find.byType(FixedExpensesKpiTile), findsOneWidget);
        expect(find.byType(DebitsProgressBar), findsOneWidget);
        expect(find.text('Nel limite'), findsOneWidget);
      },
    );

    testWidgets('renders Variata badge below monthly income amount when income is overridden', (
      tester,
    ) async {
      const ym = YearMonth.fromTrusted(2026, 10);
      final override = MonthlyIncomeOverride(
        id: const IncomeOverrideId.fromTrusted('ovr-test'),
        yearMonth: ym,
        amount: const Money.fromCents(250000),
        notes: 'Bonus',
        createdAt: DateTime(2026, 10),
        updatedAt: DateTime(2026, 10),
      );
      final income = MonthlyIncome(
        yearMonth: ym,
        baseIncome: const Money.fromCents(200000),
        incomeOverride: override,
      );

      await tester.pumpAlNetto(
        child: DashboardSummaryCard(
          totalMonthlyExpenses: const Money.fromCents(65000),
          debitedThisMonth: const Money.fromCents(20000),
          remainingThisMonth: const Money.fromCents(45000),
          monthlyIncome: income,
          safeToSpendStatus: SafeToSpendStatus.calculate(
            totalExpenses: const Money.fromCents(65000),
            effectiveIncome: const Money.fromCents(250000),
          ),
        ),
      );

      expect(find.text('Entrata Mese'), findsOneWidget);
      expect(find.text('Variata'), findsOneWidget);

      final amountCenter = tester.getCenter(
        find.descendant(of: find.byType(IncomeKpiTile), matching: find.textContaining('2.500,00')),
      );
      final badgeCenter = tester.getCenter(find.text('Variata'));
      expect(badgeCenter.dy, greaterThan(amountCenter.dy));
    });

    testWidgets(
      'aligns AnSafeToSpendBadge and AnSafeToSpendBar colors at 0.85 and 1.00 boundaries',
      (tester) async {
        const ym = YearMonth.fromTrusted(2026, 10);
        const income = MonthlyIncome(yearMonth: ym, baseIncome: Money.fromCents(100000));

        for (final cents in [85000, 100000]) {
          final expenses = Money.fromCents(cents);
          final status = SafeToSpendStatus.calculate(
            totalExpenses: expenses,
            effectiveIncome: const Money.fromCents(100000),
          );

          await tester.pumpAlNetto(
            child: DashboardSummaryCard(
              totalMonthlyExpenses: expenses,
              debitedThisMonth: const Money.zero(),
              remainingThisMonth: expenses,
              monthlyIncome: income,
              safeToSpendStatus: status,
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(AnSafeToSpendBadge), findsOneWidget);
          expect(find.byType(AnSafeToSpendBar), findsOneWidget);
          expect(find.text('Margine ridotto'), findsOneWidget);

          final fractionBox = tester.widget<FractionallySizedBox>(
            find.descendant(
              of: find.byType(AnSafeToSpendBar),
              matching: find.byType(FractionallySizedBox),
            ),
          );
          final fill = (fractionBox.child! as Container).decoration! as BoxDecoration;
          expect(fill.color, equals(AppSemanticColors.light.budgetWarning));
          expect(fractionBox.widthFactor, closeTo(cents == 85000 ? 0.15 : 0.0, 0.001));
        }
      },
    );
  });

  group('DashboardMonthCapsule', () {
    testWidgets('renders month and triggers navigation callbacks', (tester) async {
      var prevTapped = false;
      var nextTapped = false;
      var resetTapped = false;

      await tester.pumpAlNetto(
        child: DashboardMonthCapsule(
          referenceDate: DateTime(2026, 10, 15),
          isCurrentMonth: false,
          onPreviousMonth: () => prevTapped = true,
          onNextMonth: () => nextTapped = true,
          onResetToCurrentMonth: () => resetTapped = true,
        ),
      );

      expect(find.textContaining('Ottobre 2026'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      expect(prevTapped, isTrue);

      await tester.tap(find.byIcon(Icons.arrow_forward_ios_rounded));
      expect(nextTapped, isTrue);

      await tester.tap(find.byIcon(Icons.restart_alt_rounded));
      expect(resetTapped, isTrue);
    });
  });

  group('DashboardInsightBanner', () {
    testWidgets('renders empty notice when no expenses exist', (tester) async {
      await tester.pumpAlNetto(
        child: DashboardInsightBanner(
          upcomingExpenses: const [],
          referenceDate: DateTime(2026, 10, 15),
          hasExpenses: false,
        ),
      );

      expect(find.text('Nessuna spesa fissa attiva al momento'), findsOneWidget);
      expect(find.text('Aggiungi la tua prima spesa per monitorare le scadenze.'), findsOneWidget);
    });

    testWidgets('picks earliest upcoming expense even when list is unsorted', (tester) async {
      final refDate = DateTime(2026, 6, 15);
      final dueIn10Days = Expense(
        id: const ExpenseId.fromTrusted('exp-late'),
        title: 'Club Later',
        amount: const Money.fromCents(2000),
        recurrence: Monthly(25),
        categoryIds: [catCasa.id],
        startDate: DateTime(2026),
      );
      final dueTomorrow = Expense(
        id: const ExpenseId.fromTrusted('exp-tomorrow'),
        title: 'Fiber Soon',
        amount: const Money.fromCents(3500),
        recurrence: Monthly(16),
        categoryIds: [catUtenze.id],
        startDate: DateTime(2026),
      );
      final dueIn5Days = Expense(
        id: const ExpenseId.fromTrusted('exp-mid'),
        title: 'Gym Mid',
        amount: const Money.fromCents(5000),
        recurrence: Monthly(20),
        categoryIds: [catCasa.id],
        startDate: DateTime(2026),
      );

      await tester.pumpAlNetto(
        child: DashboardInsightBanner(
          upcomingExpenses: [dueIn10Days, dueTomorrow, dueIn5Days],
          referenceDate: refDate,
          hasExpenses: true,
        ),
      );

      expect(find.text('1 spesa in scadenza domani'), findsOneWidget);
      expect(find.textContaining('Fiber Soon'), findsOneWidget);
    });

    testWidgets('skips null nextDueDate entries and selects valid upcoming expense', (
      tester,
    ) async {
      final refDate = DateTime(2026, 6, 15);
      final endedExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-ended'),
        title: 'Old Contract',
        amount: const Money.fromCents(1500),
        recurrence: Monthly(10),
        categoryIds: [catCasa.id],
        startDate: DateTime(2025),
        endDate: DateTime(2026, 5, 10),
      );
      final activeUpcoming = Expense(
        id: const ExpenseId.fromTrusted('exp-active'),
        title: 'Active Utility',
        amount: const Money.fromCents(4500),
        recurrence: Monthly(15),
        categoryIds: [catUtenze.id],
        startDate: DateTime(2026),
      );

      await tester.pumpAlNetto(
        child: DashboardInsightBanner(
          upcomingExpenses: [endedExpense, activeUpcoming],
          referenceDate: refDate,
          hasExpenses: true,
        ),
      );

      expect(find.text('1 spesa in scadenza oggi'), findsOneWidget);
      expect(find.textContaining('Active Utility'), findsOneWidget);
    });
  });

  group('DashboardUpcomingList', () {
    final now = DateTime(2026, 6, 10);

    testWidgets('renders AnEmptyState when upcomingExpenses is empty', (tester) async {
      var addTapped = false;

      await tester.pumpAlNetto(
        child: DashboardUpcomingList(
          upcomingExpenses: const [],
          categoriesById: {catCasa.id: catCasa},
          referenceDate: now,
          onAddExpensePressed: () => addTapped = true,
        ),
      );

      expect(find.byType(AnEmptyState), findsOneWidget);
      expect(find.text('Nessuna spesa registrata'), findsOneWidget);
      expect(find.text('Aggiungi prima spesa'), findsOneWidget);

      await tester.tap(find.text('Aggiungi prima spesa'));
      expect(addTapped, isTrue);
    });

    testWidgets('renders header with count and AnExpenseTiles when items exist', (tester) async {
      final exp1 = Expense(
        id: const ExpenseId.fromTrusted('exp-1'),
        title: 'Affitto',
        amount: const Money.fromCents(65000),
        recurrence: Monthly(15),
        categoryIds: [catCasa.id],
        startDate: DateTime(2026),
      );
      final exp2 = Expense(
        id: const ExpenseId.fromTrusted('exp-2'),
        title: 'Luce',
        amount: const Money.fromCents(4500),
        recurrence: Monthly(12),
        categoryIds: [catUtenze.id],
        startDate: DateTime(2026),
      );

      var viewAllTapped = false;
      Expense? tappedExpense;

      await tester.pumpAlNetto(
        child: DashboardUpcomingList(
          upcomingExpenses: [exp1, exp2],
          categoriesById: {catCasa.id: catCasa, catUtenze.id: catUtenze},
          referenceDate: now,
          onViewAllPressed: () => viewAllTapped = true,
          onExpenseTap: (exp) => tappedExpense = exp,
        ),
      );

      expect(find.byType(AnSectionHeader), findsOneWidget);
      expect(find.text('Prossime scadenze'), findsOneWidget);
      expect(find.text('2 spese'), findsOneWidget);
      expect(find.text('Vedi tutte'), findsOneWidget);

      expect(find.byType(AnExpenseTile), findsNWidgets(2));
      expect(find.text('Affitto'), findsOneWidget);
      expect(find.text('Luce'), findsOneWidget);

      await tester.tap(find.text('Vedi tutte'));
      expect(viewAllTapped, isTrue);

      await tester.tap(find.text('Affitto'));
      expect(tappedExpense?.id, equals(exp1.id));
    });

    testWidgets('renders installment progress info for loans/installments', (tester) async {
      final loan = Expense(
        id: const ExpenseId.fromTrusted('exp-loan'),
        title: 'Rata Auto',
        amount: const Money.fromCents(25000),
        recurrence: Monthly(15),
        categoryIds: [catCasa.id],
        startDate: DateTime(2026),
        endDate: DateTime(2027, 12, 31), // 24 monthly installments
      );

      await tester.pumpAlNetto(
        child: DashboardUpcomingList(
          upcomingExpenses: [loan],
          categoriesById: {catCasa.id: catCasa},
          referenceDate: now,
        ),
      );

      expect(find.text('Rata Auto'), findsOneWidget);
      expect(find.text('Rata 5 di 24'), findsOneWidget);
    });
  });
}
