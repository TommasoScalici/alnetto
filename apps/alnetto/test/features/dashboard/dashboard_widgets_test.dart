import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_budget_dialog.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_insight_banner.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_month_capsule.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_card.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_kpis.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_upcoming_list.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
          onSetBudgetPressed: () {},
        ),
      );

      expect(find.text('USCITE FISSE PROGRAMMATE'), findsOneWidget);
      expect(find.byType(DashboardNetMarginKpi), findsOneWidget);
      expect(find.byType(DashboardBudgetStatusKpi), findsOneWidget);
      expect(find.text('Margine netto'), findsOneWidget);
      expect(find.textContaining('da addebitare'), findsOneWidget);
      expect(find.text('Completamento addebiti questo mese'), findsOneWidget);
      expect(find.text('Imposta budget'), findsOneWidget);
    });

    testWidgets('triggers onSetBudgetPressed when no-budget CTA is tapped', (tester) async {
      var tapped = false;

      await tester.pumpAlNetto(
        child: DashboardSummaryCard(
          totalMonthlyExpenses: const Money.fromCents(65000),
          debitedThisMonth: const Money.fromCents(20000),
          remainingThisMonth: const Money.fromCents(45000),
          onSetBudgetPressed: () => tapped = true,
        ),
      );

      await tester.tap(find.text('Imposta budget'));
      expect(tapped, isTrue);
    });

    testWidgets('renders KPIs and progress when budget and budgetStatus are provided', (
      tester,
    ) async {
      final budget = Budget(
        id: const BudgetId.fromTrusted('bgt-test'),
        monthlyLimit: const Money.fromCents(100000),
        effectiveFrom: DateTime(2026),
      );
      final status = BudgetStatus.calculate(
        totalExpenses: const Money.fromCents(65000),
        budgetLimit: budget.monthlyLimit,
      );

      await tester.pumpAlNetto(
        child: DashboardSummaryCard(
          totalMonthlyExpenses: const Money.fromCents(65000),
          debitedThisMonth: const Money.fromCents(20000),
          remainingThisMonth: const Money.fromCents(45000),
          activeBudget: budget,
          budgetStatus: status,
        ),
      );

      expect(find.byType(DashboardNetMarginKpi), findsOneWidget);
      expect(find.byType(DashboardBudgetStatusKpi), findsOneWidget);
      expect(find.text('Budget mensile'), findsOneWidget);
      expect(find.text('Sotto controllo (65%)'), findsOneWidget);
      expect(find.textContaining('disponibili'), findsOneWidget);
    });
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

  group('DashboardBudgetDialog', () {
    testWidgets('validates input and triggers onSave with Money cents', (tester) async {
      Money? savedMoney;

      await tester.pumpAlNetto(
        child: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => DashboardBudgetDialog.show(
              context,
              currentBudget: const Money.fromCents(120000),
              onSave: (money) => savedMoney = money,
            ),
            child: const Text('Apri Dialog'),
          ),
        ),
      );

      // Open dialog
      await tester.tap(find.text('Apri Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Imposta budget mensile'), findsOneWidget);
      expect(find.text('1200.00'), findsOneWidget);

      // Test invalid input
      await tester.enterText(find.byType(TextField), '-50');
      await tester.tap(find.text('Salva budget'));
      await tester.pumpAndSettle();

      expect(find.text('Inserisci un importo valido maggiore di zero.'), findsOneWidget);
      expect(savedMoney, isNull);

      // Test valid input: 1500,50
      await tester.enterText(find.byType(TextField), '1500,50');
      await tester.tap(find.text('Salva budget'));
      await tester.pumpAndSettle();

      expect(savedMoney, equals(const Money.fromCents(150050)));
      expect(find.byType(DashboardBudgetDialog), findsNothing);
    });
  });
}
