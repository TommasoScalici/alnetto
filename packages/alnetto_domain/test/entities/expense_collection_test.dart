import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('ExpenseCollectionX', () {
    const categoryHousing = CategoryId.fromTrusted('cat-housing');
    const categoryUtilities = CategoryId.fromTrusted('cat-utilities');

    final rent = Expense(
      id: const ExpenseId.fromTrusted('exp-rent'),
      title: 'Rent',
      amount: const Money.fromCents(85000), // 850.00 EUR
      recurrence: Monthly(1),
      categoryIds: const [categoryHousing],
      startDate: DateTime(2026),
    );

    final electricity = Expense(
      id: const ExpenseId.fromTrusted('exp-electricity'),
      title: 'Electricity',
      amount: const Money.fromCents(12000), // 120.00 EUR every 2 months = 60.00 EUR / month
      recurrence: EveryNMonths(intervalMonths: 2, dayOfMonth: 10),
      categoryIds: const [categoryUtilities],
      startDate: DateTime(2026),
    );

    final oldGym = Expense(
      id: const ExpenseId.fromTrusted('exp-gym'),
      title: 'Gym',
      amount: const Money.fromCents(4000), // 40.00 EUR
      recurrence: Monthly(15),
      categoryIds: const [categoryUtilities],
      startDate: DateTime(2026),
      endDate: DateTime(2026, 3, 31),
    );

    final pausedMusic = Expense(
      id: const ExpenseId.fromTrusted('exp-music'),
      title: 'Music Streaming',
      amount: const Money.fromCents(1000),
      recurrence: Monthly(1),
      categoryIds: const [categoryUtilities],
      startDate: DateTime(2026),
      isPaused: true,
    );

    group('totalMonthlyEquivalent', () {
      test('returns zero for empty expense collection', () {
        final expenses = <Expense>[];
        expect(expenses.totalMonthlyEquivalent(), equals(const Money.zero()));
        expect(
          expenses.totalMonthlyEquivalent(currency: Currency.usd),
          equals(const Money.zero(Currency.usd)),
        );
      });

      test('calculates accurate aggregate monthly cost across multiple expenses', () {
        final expenses = [rent, electricity];
        // 85000 + 6000 = 91000 minor units EUR (910.00 EUR)
        expect(expenses.totalMonthlyEquivalent(), equals(const Money.fromCents(91000)));
      });

      test('throws CurrencyMismatchException if an expense has different currency', () {
        final usdExpense = Expense(
          id: const ExpenseId.fromTrusted('exp-usd'),
          title: 'Cloud VPS',
          amount: const Money.fromCents(2000, Currency.usd),
          recurrence: Monthly(1),
          categoryIds: const [categoryUtilities],
          startDate: DateTime(2026),
        );

        expect(
          () => [rent, usdExpense].totalMonthlyEquivalent(),
          throwsA(isA<CurrencyMismatchException>()),
        );
      });
    });

    group('totalYearlyEquivalent', () {
      test('aggregates exact yearly cost across recurrences without monthly rounding drift', () {
        final primeAnnual = Expense(
          id: const ExpenseId.fromTrusted('exp-prime'),
          title: 'Amazon Prime',
          amount: const Money.fromCents(4990),
          recurrence: Yearly(month: 1, dayOfMonth: 15),
          categoryIds: const [categoryHousing],
          startDate: DateTime(2026),
        );
        expect(primeAnnual.yearlyEquivalent, equals(const Money.fromCents(4990)));
        expect(<Expense>[].totalYearlyEquivalent(), equals(const Money.zero()));
        // 850.00*12 (10200.00) + 120.00*6 (720.00) + 49.90 = 10969.90 EUR
        expect(
          [rent, electricity, primeAnnual].totalYearlyEquivalent(),
          equals(const Money.fromCents(1096990)),
        );
      });
    });

    group('activeAt', () {
      test('filters active expenses at given date, excluding paused, expired and future', () {
        final futureInsurance = Expense(
          id: const ExpenseId.fromTrusted('exp-ins'),
          title: 'Home Insurance',
          amount: const Money.fromCents(24000),
          recurrence: Yearly(month: 6, dayOfMonth: 1),
          categoryIds: const [categoryHousing],
          startDate: DateTime(2026, 6),
        );

        final all = [rent, electricity, oldGym, pausedMusic, futureInsurance];

        final activeInMay = all.activeAt(DateTime(2026, 5)).toList();

        expect(activeInMay, containsAll([rent, electricity]));
        expect(activeInMay, isNot(contains(oldGym))); // ended in March
        expect(activeInMay, isNot(contains(pausedMusic))); // paused
        expect(activeInMay, isNot(contains(futureInsurance))); // starts in June
      });
    });

    group('accrualActiveAt', () {
      test('excludes mid-month paused, terminated, future, and zero-installment contracts', () {
        final evalDate = DateTime(2026, 5, 15);
        final pausedMidMonth = rent.pauseAt(
          evalDate,
          intervalId: ExpensePauseIntervalId('epi-mid'),
          createdAt: evalDate,
        );
        final terminatedMidMonth = electricity.terminateAt(evalDate);
        final futureService = Expense(
          id: const ExpenseId.fromTrusted('exp-future'),
          title: 'Future Service',
          amount: const Money.fromCents(2000),
          recurrence: const Monthly.fromTrusted(25),
          categoryIds: const [categoryUtilities],
          startDate: DateTime(2026, 5, 20),
        );
        final zeroInstallmentArchived = Expense(
          id: const ExpenseId.fromTrusted('exp-zero-inst'),
          title: 'Archived Zero Installments',
          amount: const Money.fromCents(3000),
          recurrence: const Monthly.fromTrusted(25),
          categoryIds: const [categoryUtilities],
          startDate: evalDate,
          endDate: evalDate,
        );

        final result = [
          rent,
          pausedMidMonth,
          terminatedMidMonth,
          futureService,
          zeroInstallmentArchived,
        ].accrualActiveAt(evalDate).toList();

        expect(result, equals([rent]));
      });
    });

    group('category filters and analytics', () {
      const categoryMortgage = CategoryId.fromTrusted('cat-mortgage');

      final mortgageExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-mortgage'),
        title: 'Mortgage Payment',
        amount: const Money.fromCents(65000), // 650.00 EUR
        recurrence: Monthly(5),
        // Multi-tagged: primary is Housing, secondary is Mortgage
        categoryIds: const [categoryHousing, categoryMortgage],
        startDate: DateTime(2026),
      );

      final bankFeeExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-bank-fee'),
        title: 'Mortgage Account Fee',
        amount: const Money.fromCents(500), // 5.00 EUR
        recurrence: Monthly(1),
        // Multi-tagged: primary is Mortgage, secondary is Utilities
        categoryIds: const [categoryMortgage, categoryUtilities],
        startDate: DateTime(2026),
      );

      final mixed = [rent, electricity, mortgageExpense, bankFeeExpense];

      test('whereCategory matches expenses tagged with category as primary or secondary', () {
        final housingMatches = mixed.whereCategory(categoryHousing).toList();
        expect(housingMatches, containsAll([rent, mortgageExpense]));
        expect(housingMatches, isNot(contains(electricity)));
        expect(housingMatches, isNot(contains(bankFeeExpense)));

        final mortgageMatches = mixed.whereCategory(categoryMortgage).toList();
        expect(mortgageMatches, containsAll([mortgageExpense, bankFeeExpense]));
      });

      test('wherePrimaryCategory matches only expenses where category is primary', () {
        final primaryHousing = mixed.wherePrimaryCategory(categoryHousing).toList();
        expect(primaryHousing, containsAll([rent, mortgageExpense]));
        expect(primaryHousing, isNot(contains(bankFeeExpense)));

        final primaryMortgage = mixed.wherePrimaryCategory(categoryMortgage).toList();
        expect(primaryMortgage, contains(bankFeeExpense));
        expect(primaryMortgage, isNot(contains(mortgageExpense)));
      });

      test('partitionByPrimaryCategory provides exact 100% macro partition', () {
        final partition = mixed.partitionByPrimaryCategory();

        // Housing primary: rent (850) + mortgage (650) = 1500.00 EUR (150000 cents)
        expect(partition[categoryHousing], equals(const Money.fromCents(150000)));

        // Utilities primary: electricity (60.00 EUR = 6000 cents)
        expect(partition[categoryUtilities], equals(const Money.fromCents(6000)));

        // Mortgage primary: bank fee (5.00 EUR = 500 cents)
        expect(partition[categoryMortgage], equals(const Money.fromCents(500)));

        // Sum of partition equals totalMonthlyEquivalent exactly
        final partitionSum = partition.values.fold(
          const Money.zero(),
          (total, amount) => total + amount,
        );
        expect(partitionSum, equals(mixed.totalMonthlyEquivalent()));
      });

      test('exposureByAllTags aggregates across all tags including overlaps', () {
        final exposure = mixed.exposureByAllTags();

        // Housing tag: rent (850) + mortgage (650) = 1500.00 EUR (150000 cents)
        expect(exposure[categoryHousing], equals(const Money.fromCents(150000)));

        // Mortgage tag: mortgageExpense (650) + bankFee (5) = 655.00 EUR (65500 cents)
        expect(exposure[categoryMortgage], equals(const Money.fromCents(65500)));

        // Utilities tag: electricity (60) + bankFee (5) = 65.00 EUR (6500 cents)
        expect(exposure[categoryUtilities], equals(const Money.fromCents(6500)));
      });
    });

    group('debitedThisMonthAt and remainingThisMonthAt', () {
      final monthlyEarly = Expense(
        id: const ExpenseId.fromTrusted('exp-early'),
        title: 'Rent',
        amount: const Money.fromCents(80000), // 800.00 EUR, day 1
        recurrence: Monthly(1),
        categoryIds: const [categoryHousing],
        startDate: DateTime(2026),
      );

      final monthlyLate = Expense(
        id: const ExpenseId.fromTrusted('exp-late'),
        title: 'Gym',
        amount: const Money.fromCents(5000), // 50.00 EUR, day 20
        recurrence: Monthly(20),
        categoryIds: const [categoryUtilities],
        startDate: DateTime(2026),
      );

      final paused = Expense(
        id: const ExpenseId.fromTrusted('exp-paused'),
        title: 'Streaming',
        amount: const Money.fromCents(1500), // 15.00 EUR, day 5 (paused)
        recurrence: Monthly(5),
        categoryIds: const [categoryUtilities],
        startDate: DateTime(2026),
        isPaused: true,
      );

      final expenses = [monthlyEarly, monthlyLate, paused];

      test('calculates debited and remaining amounts before any mid-month debit', () {
        final date = DateTime(2026, 5); // May 1st -> day 1 is debited, day 20 is not
        expect(expenses.debitedThisMonthAt(date), equals(const Money.fromCents(80000)));
        expect(expenses.remainingThisMonthAt(date), equals(const Money.fromCents(6500)));
      });

      test('calculates debited and remaining amounts after mid-month debit', () {
        final date = DateTime(2026, 5, 25); // May 25th -> day 1 and day 20 debited
        expect(expenses.debitedThisMonthAt(date), equals(const Money.fromCents(85000)));
        // remaining = total (865.00 EUR including paused in totalMonthlyEquivalent) - 850.00 = 15.00 EUR
        expect(expenses.remainingThisMonthAt(date), equals(const Money.fromCents(1500)));
      });

      test('handles empty collections gracefully', () {
        final empty = <Expense>[];
        expect(empty.debitedThisMonthAt(DateTime(2026, 5)), equals(const Money.zero()));
        expect(empty.remainingThisMonthAt(DateTime(2026, 5)), equals(const Money.zero()));
      });

      test('aggregates mixed Monthly, Weekly, EveryNMonths, and Yearly accrual debits', () {
        final weekly = Expense(
          id: const ExpenseId.fromTrusted('exp-weekly'),
          title: 'Cleaning',
          amount: const Money.fromCents(5000), // monthlyEquivalent: 21667 cents
          recurrence: const Weekly.fromTrusted(DateTime.friday),
          categoryIds: const [categoryHousing],
          startDate: DateTime(2026),
        );
        final yearly = Expense(
          id: const ExpenseId.fromTrusted('exp-yearly'),
          title: 'Car Insurance',
          amount: const Money.fromCents(60000), // monthlyEquivalent: 5000 cents
          recurrence: const Yearly.fromTrusted(month: 5, dayOfMonth: 20),
          categoryIds: const [categoryUtilities],
          startDate: DateTime(2026),
        );

        final portfolio = [rent, electricity, weekly, yearly];
        final total = portfolio.totalMonthlyEquivalent();
        // 85000 + 6000 + 21667 + 5000 = 117667 cents.
        expect(total, equals(const Money.fromCents(117667)));

        // Non-billing month mid-month (June 15, 2026):
        // - rent (day 1): 85000, electricity (virtual day 10): 6000
        // - weekly (2/4 Fridays in June: 5th & 12th): 10834
        // - yearly (virtual day 20 pending): 0
        final midMonth = DateTime(2026, 6, 15);
        final midDebited = portfolio.debitedThisMonthAt(midMonth);
        final midRemaining = portfolio.remainingThisMonthAt(midMonth);
        expect(midDebited, equals(const Money.fromCents(101834)));
        expect(midRemaining, equals(const Money.fromCents(15833)));
        expect(midDebited + midRemaining, equals(total));

        // Month-end reconciles to 100% debited and zero remaining.
        final monthEnd = DateTime(2026, 6, 30);
        expect(portfolio.debitedThisMonthAt(monthEnd), equals(total));
        expect(portfolio.remainingThisMonthAt(monthEnd), equals(const Money.zero()));
      });

      test('throws CurrencyMismatchException when mixed currencies are present', () {
        final usdExpense = Expense(
          id: const ExpenseId.fromTrusted('exp-usd-debit'),
          title: 'Cloud Storage',
          amount: const Money.fromCents(1000, Currency.usd),
          recurrence: const Monthly.fromTrusted(25),
          categoryIds: const [categoryUtilities],
          startDate: DateTime(2026),
        );

        expect(
          () => [rent, usdExpense].debitedThisMonthAt(DateTime(2026, 6, 10)),
          throwsA(isA<CurrencyMismatchException>()),
        );
      });
    });
  });
}
