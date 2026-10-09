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
      categoryId: categoryHousing,
      startDate: DateTime(2026),
    );

    final electricity = Expense(
      id: const ExpenseId.fromTrusted('exp-electricity'),
      title: 'Electricity',
      amount: const Money.fromCents(12000), // 120.00 EUR every 2 months = 60.00 EUR / month
      recurrence: EveryNMonths(intervalMonths: 2, dayOfMonth: 10),
      categoryId: categoryUtilities,
      startDate: DateTime(2026),
    );

    final oldGym = Expense(
      id: const ExpenseId.fromTrusted('exp-gym'),
      title: 'Gym',
      amount: const Money.fromCents(4000), // 40.00 EUR
      recurrence: Monthly(15),
      categoryId: categoryUtilities,
      startDate: DateTime(2026),
      endDate: DateTime(2026, 3, 31),
    );

    final pausedMusic = Expense(
      id: const ExpenseId.fromTrusted('exp-music'),
      title: 'Music Streaming',
      amount: const Money.fromCents(1000),
      recurrence: Monthly(1),
      categoryId: categoryUtilities,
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
          categoryId: categoryUtilities,
          startDate: DateTime(2026),
        );

        expect(
          () => [rent, usdExpense].totalMonthlyEquivalent(),
          throwsA(isA<CurrencyMismatchException>()),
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
          categoryId: categoryHousing,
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
  });
}
