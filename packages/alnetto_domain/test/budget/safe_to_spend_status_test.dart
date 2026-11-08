import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('SafeToSpendStatus', () {
    const income = Money.fromCents(240000); // 2.400,00 EUR

    test('calculates ComfortableMargin when expenses are well below warning threshold', () {
      const expenses = Money.fromCents(121600); // 1.216,00 EUR (~50.67%)
      final status = SafeToSpendStatus.calculate(totalExpenses: expenses, effectiveIncome: income);

      expect(status, isA<ComfortableMargin>());
      expect(status.isComfortable, isTrue);
      expect(status.isConstrained, isFalse);
      expect(status.isDeficit, isFalse);
      expect(status.safeToSpend, equals(const Money.fromCents(118400)));
      expect(status.totalExpenses, equals(expenses));
      expect(status.effectiveIncome, equals(income));
      expect(status.currency, equals(Currency.eur));

      final comfortable = status as ComfortableMargin;
      expect(comfortable.committedRatio, closeTo(0.50666, 0.001));
      expect(comfortable.toString(), contains('ComfortableMargin'));
    });

    test('calculates ConstrainedMargin when committed ratio exceeds warning threshold', () {
      // 85% of 2400 is 2040. Let's test 2100 EUR (~87.5%)
      const expenses = Money.fromCents(210000);
      final status = SafeToSpendStatus.calculate(totalExpenses: expenses, effectiveIncome: income);

      expect(status, isA<ConstrainedMargin>());
      expect(status.isComfortable, isFalse);
      expect(status.isConstrained, isTrue);
      expect(status.isDeficit, isFalse);
      expect(status.safeToSpend, equals(const Money.fromCents(30000)));

      final constrained = status as ConstrainedMargin;
      expect(constrained.committedRatio, equals(210000 / 240000));
      expect(constrained.toString(), contains('ConstrainedMargin'));
    });

    test('evaluates exact threshold boundary with integer precision', () {
      // 85% of 2000 EUR is 1700 EUR exactly
      const income2000 = Money.fromCents(200000);
      const expensesExact85 = Money.fromCents(170000);

      final status = SafeToSpendStatus.calculate(
        totalExpenses: expensesExact85,
        effectiveIncome: income2000,
      );

      expect(status, isA<ConstrainedMargin>());
      expect((status as ConstrainedMargin).committedRatio, equals(0.85));

      // Just 1 cent below threshold -> ComfortableMargin
      const expenses1CentBelow = Money.fromCents(169999);
      final statusBelow = SafeToSpendStatus.calculate(
        totalExpenses: expenses1CentBelow,
        effectiveIncome: income2000,
      );
      expect(statusBelow, isA<ComfortableMargin>());
    });

    test('calculates Deficit when expenses strictly exceed income', () {
      const expenses = Money.fromCents(260000); // 2.600,00 EUR > 2.400,00 EUR
      final status = SafeToSpendStatus.calculate(totalExpenses: expenses, effectiveIncome: income);

      expect(status, isA<Deficit>());
      expect(status.isComfortable, isFalse);
      expect(status.isConstrained, isFalse);
      expect(status.isDeficit, isTrue);

      final deficit = status as Deficit;
      expect(deficit.deficit, equals(const Money.fromCents(20000)));
      expect(deficit.safeToSpend, equals(const Money.fromCents(-20000)));
      expect(deficit.toString(), contains('Deficit'));
    });

    test('handles zero income and zero expenses gracefully', () {
      final statusZero = SafeToSpendStatus.calculate(
        totalExpenses: const Money.zero(),
        effectiveIncome: const Money.zero(),
      );
      expect(statusZero, isA<ComfortableMargin>());
      expect(statusZero.safeToSpend, equals(const Money.zero()));

      // Zero income with positive expenses -> Deficit
      final statusDeficit = SafeToSpendStatus.calculate(
        totalExpenses: const Money.fromCents(5000),
        effectiveIncome: const Money.zero(),
      );
      expect(statusDeficit, isA<Deficit>());
      expect((statusDeficit as Deficit).deficit, equals(const Money.fromCents(5000)));
    });

    test('validates warningThreshold bounds', () {
      expect(
        () => SafeToSpendStatus.calculate(
          totalExpenses: const Money.zero(),
          effectiveIncome: income,
          warningThreshold: -0.1,
        ),
        throwsArgumentError,
      );
      expect(
        () => SafeToSpendStatus.calculate(
          totalExpenses: const Money.zero(),
          effectiveIncome: income,
          warningThreshold: 1.1,
        ),
        throwsArgumentError,
      );
    });

    test('validates currency matching', () {
      expect(
        () => SafeToSpendStatus.calculate(
          totalExpenses: const Money.fromCents(1000, Currency.usd),
          effectiveIncome: const Money.fromCents(2000),
        ),
        throwsA(isA<CurrencyMismatchException>()),
      );
    });

    test('validates non-negative amounts', () {
      expect(
        () => SafeToSpendStatus.calculate(
          totalExpenses: const Money.fromCents(-500),
          effectiveIncome: income,
        ),
        throwsArgumentError,
      );
      expect(
        () => SafeToSpendStatus.calculate(
          totalExpenses: const Money.zero(),
          effectiveIncome: const Money.fromCents(-500),
        ),
        throwsArgumentError,
      );
    });

    test('equality and hashCode contracts', () {
      final s1 = SafeToSpendStatus.calculate(
        totalExpenses: const Money.fromCents(100000),
        effectiveIncome: income,
      );
      final s2 = SafeToSpendStatus.calculate(
        totalExpenses: const Money.fromCents(100000),
        effectiveIncome: income,
      );
      expect(s1, equals(s2));
      expect(s1.hashCode, equals(s2.hashCode));

      final c1 = SafeToSpendStatus.calculate(
        totalExpenses: const Money.fromCents(220000),
        effectiveIncome: income,
      );
      final c2 = SafeToSpendStatus.calculate(
        totalExpenses: const Money.fromCents(220000),
        effectiveIncome: income,
      );
      expect(c1, equals(c2));
      expect(c1.hashCode, equals(c2.hashCode));

      final d1 = SafeToSpendStatus.calculate(
        totalExpenses: const Money.fromCents(280000),
        effectiveIncome: income,
      );
      final d2 = SafeToSpendStatus.calculate(
        totalExpenses: const Money.fromCents(280000),
        effectiveIncome: income,
      );
      expect(d1, equals(d2));
      expect(d1.hashCode, equals(d2.hashCode));
    });
  });
}
