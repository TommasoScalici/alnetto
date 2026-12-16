import 'package:alnetto/features/home_widget/domain/home_widget_snapshot.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomeWidgetSnapshot', () {
    final fixedNow = DateTime(2026, 10, 15, 10);
    final l10n = lookupAppLocalizations(const Locale('it'));

    test('creates snapshot under budget with active income and next expense', () {
      const income = MonthlyIncome(
        yearMonth: YearMonth.fromTrusted(2026, 10),
        baseIncome: Money.fromCents(200000), // 2.000,00 €
      );

      const totalMonthlyExpenses = Money.fromCents(76000); // 760,00 €
      final safeStatus = SafeToSpendStatus.calculate(
        totalExpenses: totalMonthlyExpenses,
        effectiveIncome: income.effectiveIncome,
      );

      final nextExpense = Expense(
        id: const ExpenseId.fromTrusted('e1'),
        title: 'Netflix',
        amount: const Money.fromCents(1799),
        recurrence: Monthly(16),
        categoryIds: const [CategoryId.fromTrusted('cat-entertainment')],
        startDate: DateTime(2026),
      );

      final snapshot = HomeWidgetSnapshot.fromDomain(
        totalMonthlyExpenses: totalMonthlyExpenses,
        hasExpenses: true,
        locale: 'it',
        l10n: l10n,
        now: fixedNow,
        monthlyIncome: income,
        safeToSpendStatus: safeStatus,
        nextExpense: nextExpense,
      );

      expect(snapshot.hasBudget, isTrue);
      expect(snapshot.hasExpenses, isTrue);
      expect(snapshot.spentRatio, closeTo(0.38, 0.01));
      expect(snapshot.spentPercentage, 38);
      expect(snapshot.budgetStatus, 'under_budget');
      expect(snapshot.budgetStatusLabel, 'Nel limite');
      expect(snapshot.hasNextUpcomingExpense, isTrue);
      expect(snapshot.nextExpenseTitle, 'Netflix');
      expect(snapshot.nextExpenseDueDateFormatted, 'Domani');
      expect(snapshot.nextExpenseId, 'e1');
      expect(snapshot.currencySymbol, '€');

      final data = snapshot.toWidgetData();
      expect(data['has_budget'], isTrue);
      expect(data['has_expenses'], isTrue);
      expect(data['spent_percentage'], 38);
      expect(data['budget_status'], 'under_budget');
      expect(data['next_expense_title'], 'Netflix');
      expect(data['next_expense_due_date'], 'Domani');
      expect(data['next_expense_id'], 'e1');
    });

    test('creates snapshot near limit (>= 85%)', () {
      const income = MonthlyIncome(
        yearMonth: YearMonth.fromTrusted(2026, 10),
        baseIncome: Money.fromCents(100000),
      );

      const totalMonthlyExpenses = Money.fromCents(90000); // 90%
      final safeStatus = SafeToSpendStatus.calculate(
        totalExpenses: totalMonthlyExpenses,
        effectiveIncome: income.effectiveIncome,
      );

      final snapshot = HomeWidgetSnapshot.fromDomain(
        totalMonthlyExpenses: totalMonthlyExpenses,
        hasExpenses: true,
        locale: 'it',
        l10n: l10n,
        now: fixedNow,
        monthlyIncome: income,
        safeToSpendStatus: safeStatus,
      );

      expect(snapshot.budgetStatus, 'near_limit');
      expect(snapshot.budgetStatusLabel, 'Vicino al limite');
      expect(snapshot.spentPercentage, 90);
      expect(snapshot.spentRatio, 0.9);
      expect(snapshot.hasNextUpcomingExpense, isFalse);
      expect(snapshot.nextExpenseTitle, isNull);
    });

    test('creates snapshot over budget (> 100%)', () {
      const income = MonthlyIncome(
        yearMonth: YearMonth.fromTrusted(2026, 10),
        baseIncome: Money.fromCents(100000),
      );

      const totalMonthlyExpenses = Money.fromCents(125000); // 125%
      final safeStatus = SafeToSpendStatus.calculate(
        totalExpenses: totalMonthlyExpenses,
        effectiveIncome: income.effectiveIncome,
      );

      final snapshot = HomeWidgetSnapshot.fromDomain(
        totalMonthlyExpenses: totalMonthlyExpenses,
        hasExpenses: true,
        locale: 'it',
        l10n: l10n,
        now: fixedNow,
        monthlyIncome: income,
        safeToSpendStatus: safeStatus,
      );

      expect(snapshot.budgetStatus, 'over_budget');
      expect(snapshot.budgetStatusLabel, 'In disavanzo');
      expect(snapshot.spentPercentage, 125);
      expect(snapshot.spentRatio, 1.0); // clamped to 1.0
    });

    test('creates snapshot without budget configured', () {
      const totalMonthlyExpenses = Money.fromCents(50000);

      final snapshot = HomeWidgetSnapshot.fromDomain(
        totalMonthlyExpenses: totalMonthlyExpenses,
        hasExpenses: true,
        locale: 'it',
        l10n: l10n,
        now: fixedNow,
      );

      expect(snapshot.hasBudget, isFalse);
      expect(snapshot.budgetLimitFormatted, '—');
      expect(snapshot.spentRatio, 0.0);
      expect(snapshot.spentPercentage, 0);
      expect(snapshot.budgetStatus, 'no_budget');
      expect(snapshot.budgetStatusLabel, 'Nessuna entrata');

      final data = snapshot.toWidgetData();
      expect(data['has_budget'], isFalse);
      expect(data['budget_limit'], '—');
    });

    test('supports value equality and hashCode', () {
      const s1 = HomeWidgetSnapshot(
        hasBudget: true,
        hasExpenses: true,
        remainingAmountFormatted: '1.000,00 €',
        remainingLabel: 'Al Netto',
        totalMonthlyExpensesFormatted: '500,00 €',
        totalMonthlyExpensesLabel: 'Spese mensili',
        budgetLimitFormatted: '1.500,00 €',
        budgetLimitLabel: 'Budget mensile',
        spentRatio: 0.33,
        spentPercentage: 33,
        budgetStatus: 'under_budget',
        budgetStatusLabel: 'Sotto controllo',
        hasNextUpcomingExpense: false,
        currencySymbol: '€',
        emptyExpensesLabel: 'Nessuna spesa',
        emptyBudgetLabel: 'Nessun budget',
        addExpenseLabel: 'Aggiungi spesa',
        updatedAtMillis: 1000,
        expensesPrefixLabel: 'Spese',
        nextDueLabel: 'Prossima scadenza',
        noUpcomingExpenseLabel: 'Nessuna spesa imminente',
        accrualModeLabel: 'Spalmato',
        accrualModeShortLabel: 'Spalmato',
        cashFlowModeLabel: 'Cassa mese',
        cashFlowModeShortLabel: 'Cassa',
      );

      const s2 = HomeWidgetSnapshot(
        hasBudget: true,
        hasExpenses: true,
        remainingAmountFormatted: '1.000,00 €',
        remainingLabel: 'Al Netto',
        totalMonthlyExpensesFormatted: '500,00 €',
        totalMonthlyExpensesLabel: 'Spese mensili',
        budgetLimitFormatted: '1.500,00 €',
        budgetLimitLabel: 'Budget mensile',
        spentRatio: 0.33,
        spentPercentage: 33,
        budgetStatus: 'under_budget',
        budgetStatusLabel: 'Sotto controllo',
        hasNextUpcomingExpense: false,
        currencySymbol: '€',
        emptyExpensesLabel: 'Nessuna spesa',
        emptyBudgetLabel: 'Nessun budget',
        addExpenseLabel: 'Aggiungi spesa',
        updatedAtMillis: 1000,
        expensesPrefixLabel: 'Spese',
        nextDueLabel: 'Prossima scadenza',
        noUpcomingExpenseLabel: 'Nessuna spesa imminente',
        accrualModeLabel: 'Spalmato',
        accrualModeShortLabel: 'Spalmato',
        cashFlowModeLabel: 'Cassa mese',
        cashFlowModeShortLabel: 'Cassa',
      );

      expect(s1, equals(s2));
      expect(s1.hashCode, equals(s2.hashCode));
    });

    test('serializes dual accrual and cashFlow metrics and localized mode labels', () {
      const income = MonthlyIncome(
        yearMonth: YearMonth.fromTrusted(2026, 10),
        baseIncome: Money.fromCents(200000),
      );
      const accrualTotal = Money.fromCents(5000); // 50.00 EUR
      const cashFlowTotal = Money.fromCents(60000); // 600.00 EUR

      final accrualStatus = SafeToSpendStatus.calculate(
        totalExpenses: accrualTotal,
        effectiveIncome: income.effectiveIncome,
      );
      final cashFlowStatus = SafeToSpendStatus.calculate(
        totalExpenses: cashFlowTotal,
        effectiveIncome: income.effectiveIncome,
      );

      final itSnapshot = HomeWidgetSnapshot.fromDomain(
        totalMonthlyExpenses: accrualTotal,
        hasExpenses: true,
        locale: 'it',
        l10n: lookupAppLocalizations(const Locale('it')),
        now: fixedNow,
        monthlyIncome: income,
        safeToSpendStatus: accrualStatus,
        cashFlowTotalExpenses: cashFlowTotal,
        cashFlowSafeToSpendStatus: cashFlowStatus,
      );

      final itData = itSnapshot.toWidgetData();
      expect(itData['spent_percentage'], 3);
      expect(itData['cash_flow_spent_percentage'], 30);
      expect(itData['cash_flow_spent_ratio'], closeTo(0.3, 0.001));
      expect(itData['cash_flow_budget_status'], 'under_budget');
      expect(itData['mode_accrual_label'], 'Spalmato');
      expect(itData['mode_accrual_short_label'], 'Spalmato');
      expect(itData['mode_cash_flow_label'], 'Cassa mese');
      expect(itData['mode_cash_flow_short_label'], 'Cassa');
      expect(itData['expenses_prefix'], 'Spese');
      expect(itData['next_due_label'], 'Prossima scadenza');
      expect(itData['no_upcoming_expense_label'], 'Nessuna spesa imminente');

      final enSnapshot = HomeWidgetSnapshot.fromDomain(
        totalMonthlyExpenses: accrualTotal,
        hasExpenses: true,
        locale: 'en',
        l10n: lookupAppLocalizations(const Locale('en')),
        now: fixedNow,
        monthlyIncome: income,
        safeToSpendStatus: accrualStatus,
        cashFlowTotalExpenses: cashFlowTotal,
        cashFlowSafeToSpendStatus: cashFlowStatus,
      );

      final enData = enSnapshot.toWidgetData();
      expect(enData['mode_accrual_label'], 'Amortized');
      expect(enData['mode_accrual_short_label'], 'Avg');
      expect(enData['mode_cash_flow_label'], 'Monthly cash');
      expect(enData['mode_cash_flow_short_label'], 'Cash');
      expect(enData['expenses_prefix'], 'Expenses');
      expect(enData['next_due_label'], 'Next due');
      expect(enData['no_upcoming_expense_label'], 'No upcoming expense');
    });
  });
}
