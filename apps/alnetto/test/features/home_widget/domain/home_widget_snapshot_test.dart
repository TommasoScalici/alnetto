import 'package:alnetto/features/home_widget/domain/home_widget_snapshot.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomeWidgetSnapshot', () {
    final fixedNow = DateTime(2026, 10, 15, 10);
    final l10n = lookupAppLocalizations(const Locale('it'));

    test('creates snapshot under budget with active budget and next expense', () {
      final budget = Budget(
        id: const BudgetId.fromTrusted('b1'),
        monthlyLimit: const Money.fromCents(200000), // 2.000,00 €
        effectiveFrom: DateTime(2026, 10),
      );

      const totalMonthlyExpenses = Money.fromCents(76000); // 760,00 €
      final budgetStatus = BudgetStatus.calculate(
        totalExpenses: totalMonthlyExpenses,
        budgetLimit: budget.monthlyLimit,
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
        activeBudget: budget,
        budgetStatus: budgetStatus,
        nextExpense: nextExpense,
      );

      expect(snapshot.hasBudget, isTrue);
      expect(snapshot.hasExpenses, isTrue);
      expect(snapshot.spentRatio, closeTo(0.38, 0.01));
      expect(snapshot.spentPercentage, 38);
      expect(snapshot.budgetStatus, 'under_budget');
      expect(snapshot.budgetStatusLabel, 'Sotto controllo');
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
      final budget = Budget(
        id: const BudgetId.fromTrusted('b1'),
        monthlyLimit: const Money.fromCents(100000),
        effectiveFrom: DateTime(2026, 10),
      );

      const totalMonthlyExpenses = Money.fromCents(90000); // 90%
      final budgetStatus = BudgetStatus.calculate(
        totalExpenses: totalMonthlyExpenses,
        budgetLimit: budget.monthlyLimit,
      );

      final snapshot = HomeWidgetSnapshot.fromDomain(
        totalMonthlyExpenses: totalMonthlyExpenses,
        hasExpenses: true,
        locale: 'it',
        l10n: l10n,
        now: fixedNow,
        activeBudget: budget,
        budgetStatus: budgetStatus,
      );

      expect(snapshot.budgetStatus, 'near_limit');
      expect(snapshot.budgetStatusLabel, 'Vicino al limite');
      expect(snapshot.spentPercentage, 90);
      expect(snapshot.spentRatio, 0.9);
      expect(snapshot.hasNextUpcomingExpense, isFalse);
      expect(snapshot.nextExpenseTitle, isNull);
    });

    test('creates snapshot over budget (> 100%)', () {
      final budget = Budget(
        id: const BudgetId.fromTrusted('b1'),
        monthlyLimit: const Money.fromCents(100000),
        effectiveFrom: DateTime(2026, 10),
      );

      const totalMonthlyExpenses = Money.fromCents(125000); // 125%
      final budgetStatus = BudgetStatus.calculate(
        totalExpenses: totalMonthlyExpenses,
        budgetLimit: budget.monthlyLimit,
      );

      final snapshot = HomeWidgetSnapshot.fromDomain(
        totalMonthlyExpenses: totalMonthlyExpenses,
        hasExpenses: true,
        locale: 'it',
        l10n: l10n,
        now: fixedNow,
        activeBudget: budget,
        budgetStatus: budgetStatus,
      );

      expect(snapshot.budgetStatus, 'over_budget');
      expect(snapshot.budgetStatusLabel, 'Budget superato');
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
      expect(snapshot.budgetStatusLabel, 'Nessun budget');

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
      );

      expect(s1, equals(s2));
      expect(s1.hashCode, equals(s2.hashCode));
    });
  });
}
