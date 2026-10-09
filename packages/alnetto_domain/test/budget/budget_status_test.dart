import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('BudgetStatus', () {
    const eurLimit1000 = Money.fromCents(100000); // 1000.00 EUR

    group('validation', () {
      test('throws CurrencyMismatchException when currencies differ', () {
        const usdExpenses = Money.fromCents(50000, Currency.usd);
        expect(
          () => BudgetStatus.calculate(totalExpenses: usdExpenses, budgetLimit: eurLimit1000),
          throwsA(isA<CurrencyMismatchException>()),
        );
      });

      test('throws ArgumentError on negative warningThreshold', () {
        expect(
          () => BudgetStatus.calculate(
            totalExpenses: const Money.fromCents(50000),
            budgetLimit: eurLimit1000,
            warningThreshold: -0.1,
          ),
          throwsArgumentError,
        );
      });

      test('throws ArgumentError on warningThreshold greater than 1.0', () {
        expect(
          () => BudgetStatus.calculate(
            totalExpenses: const Money.fromCents(50000),
            budgetLimit: eurLimit1000,
            warningThreshold: 1.05,
          ),
          throwsArgumentError,
        );
      });

      test('throws ArgumentError on negative budgetLimit', () {
        expect(
          () => BudgetStatus.calculate(
            totalExpenses: const Money.fromCents(50000),
            budgetLimit: const Money.fromCents(-1000),
          ),
          throwsArgumentError,
        );
      });

      test('throws ArgumentError on negative totalExpenses', () {
        expect(
          () => BudgetStatus.calculate(
            totalExpenses: const Money.fromCents(-5000),
            budgetLimit: eurLimit1000,
          ),
          throwsArgumentError,
        );
      });
    });

    group('UnderBudget', () {
      test('evaluates expenses below warning threshold as UnderBudget', () {
        const expenses = Money.fromCents(50000); // 500.00 EUR (50%)
        final status = BudgetStatus.calculate(totalExpenses: expenses, budgetLimit: eurLimit1000);

        expect(status, isA<UnderBudget>());
        expect(status.isUnderBudget, isTrue);
        expect(status.isNearLimit, isFalse);
        expect(status.isOverBudget, isFalse);
        expect(status.currency, equals(Currency.eur));

        final under = status as UnderBudget;
        expect(under.totalExpenses, equals(expenses));
        expect(under.budgetLimit, equals(eurLimit1000));
        expect(under.remainingMargin, equals(const Money.fromCents(50000)));
        expect(
          under.toString(),
          equals(
            'UnderBudget(expenses: Money(50000 minor units EUR), limit: Money(100000 minor units EUR), remaining: Money(50000 minor units EUR))',
          ),
        );
      });

      test('supports equality and hashCode', () {
        const state1 = UnderBudget(
          totalExpenses: Money.fromCents(30000),
          budgetLimit: eurLimit1000,
          remainingMargin: Money.fromCents(70000),
        );
        const state2 = UnderBudget(
          totalExpenses: Money.fromCents(30000),
          budgetLimit: eurLimit1000,
          remainingMargin: Money.fromCents(70000),
        );
        const state3 = UnderBudget(
          totalExpenses: Money.fromCents(40000),
          budgetLimit: eurLimit1000,
          remainingMargin: Money.fromCents(60000),
        );

        expect(state1, equals(state2));
        expect(state1.hashCode, equals(state2.hashCode));
        expect(state1, isNot(equals(state3)));
      });

      test('evaluates zero expenses and zero limit as UnderBudget', () {
        final status = BudgetStatus.calculate(
          totalExpenses: const Money.zero(),
          budgetLimit: const Money.zero(),
        );

        expect(status, isA<UnderBudget>());
        expect((status as UnderBudget).remainingMargin, equals(const Money.zero()));
      });
    });

    group('NearLimit', () {
      test('evaluates expenses at default 85% threshold as NearLimit', () {
        const expenses = Money.fromCents(85000); // 850.00 EUR (85%)
        final status = BudgetStatus.calculate(totalExpenses: expenses, budgetLimit: eurLimit1000);

        expect(status, isA<NearLimit>());
        expect(status.isNearLimit, isTrue);
        expect(status.isUnderBudget, isFalse);
        expect(status.isOverBudget, isFalse);

        final near = status as NearLimit;
        expect(near.totalExpenses, equals(expenses));
        expect(near.budgetLimit, equals(eurLimit1000));
        expect(near.remainingMargin, equals(const Money.fromCents(15000)));
        expect(near.committedRatio, closeTo(0.85, 0.0001));
        expect(
          near.toString(),
          equals(
            'NearLimit(expenses: Money(85000 minor units EUR), limit: Money(100000 minor units EUR), remaining: Money(15000 minor units EUR), ratio: 0.85)',
          ),
        );
      });

      test('evaluates expenses with custom warningThreshold', () {
        const expenses = Money.fromCents(70000); // 70%
        final status = BudgetStatus.calculate(
          totalExpenses: expenses,
          budgetLimit: eurLimit1000,
          warningThreshold: 0.70,
        );

        expect(status, isA<NearLimit>());
        expect((status as NearLimit).committedRatio, closeTo(0.70, 0.0001));
      });

      test('evaluates expenses exactly equal to budgetLimit as NearLimit with zero margin', () {
        final status = BudgetStatus.calculate(
          totalExpenses: eurLimit1000,
          budgetLimit: eurLimit1000,
        );

        expect(status, isA<NearLimit>());
        final near = status as NearLimit;
        expect(near.remainingMargin, equals(const Money.zero()));
        expect(near.committedRatio, closeTo(1.0, 0.0001));
      });

      test('supports equality and hashCode', () {
        const state1 = NearLimit(
          totalExpenses: Money.fromCents(85000),
          budgetLimit: eurLimit1000,
          remainingMargin: Money.fromCents(15000),
          committedRatio: 0.85,
        );
        const state2 = NearLimit(
          totalExpenses: Money.fromCents(85000),
          budgetLimit: eurLimit1000,
          remainingMargin: Money.fromCents(15000),
          committedRatio: 0.85,
        );

        expect(state1, equals(state2));
        expect(state1.hashCode, equals(state2.hashCode));
      });
    });

    group('OverBudget', () {
      test('evaluates expenses exceeding budgetLimit as OverBudget', () {
        const expenses = Money.fromCents(120000); // 1200.00 EUR
        final status = BudgetStatus.calculate(totalExpenses: expenses, budgetLimit: eurLimit1000);

        expect(status, isA<OverBudget>());
        expect(status.isOverBudget, isTrue);
        expect(status.isUnderBudget, isFalse);
        expect(status.isNearLimit, isFalse);

        final over = status as OverBudget;
        expect(over.totalExpenses, equals(expenses));
        expect(over.budgetLimit, equals(eurLimit1000));
        expect(over.excess, equals(const Money.fromCents(20000)));
        expect(
          over.toString(),
          equals(
            'OverBudget(expenses: Money(120000 minor units EUR), limit: Money(100000 minor units EUR), excess: Money(20000 minor units EUR))',
          ),
        );
      });

      test('evaluates positive expenses with zero limit as OverBudget', () {
        const expenses = Money.fromCents(100);
        final status = BudgetStatus.calculate(
          totalExpenses: expenses,
          budgetLimit: const Money.zero(),
        );

        expect(status, isA<OverBudget>());
        expect((status as OverBudget).excess, equals(expenses));
      });

      test('supports equality and hashCode', () {
        const state1 = OverBudget(
          totalExpenses: Money.fromCents(120000),
          budgetLimit: eurLimit1000,
          excess: Money.fromCents(20000),
        );
        const state2 = OverBudget(
          totalExpenses: Money.fromCents(120000),
          budgetLimit: eurLimit1000,
          excess: Money.fromCents(20000),
        );

        expect(state1, equals(state2));
        expect(state1.hashCode, equals(state2.hashCode));
      });
    });
  });
}
