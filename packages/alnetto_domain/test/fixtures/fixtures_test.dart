import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Domain Test Fixtures', () {
    group('Reference Dates and Clocks', () {
      test('frozen clocks emit exact reference timestamps', () {
        expect(kFixtureClockNormal.now(), equals(kFixtureReferenceDate));
        expect(kFixtureClockLeapYear.now(), equals(kFixtureLeapDay));
        expect(kFixtureClockMonthEnd.now(), equals(kFixtureMonthEnd));
        expect(kFixtureClockDst.now(), equals(kFixtureDstSpring));

        expect(kFixtureReferenceDate, equals(DateTime(2026, 6, 15)));
        expect(kFixtureLeapDay, equals(DateTime(2024, 2, 29)));
        expect(kFixtureMonthEnd, equals(DateTime(2026, 3, 31)));
        expect(kFixtureDstSpring, equals(DateTime(2026, 3, 29)));
      });
    });

    group('Category Fixtures', () {
      test('pre-configured categories contain valid semantic keys and unique IDs', () {
        expect(kFixtureCategoryHousing.id.value, equals('cat-housing'));
        expect(kFixtureCategoryHousing.name, equals('Housing'));
        expect(kFixtureCategoryHousing.iconKey, equals('home'));
        expect(kFixtureCategoryHousing.colorKey, equals('emerald'));

        expect(kFixtureCategorySubscriptions.id.value, equals('cat-subscriptions'));
        expect(kFixtureCategorySubscriptions.iconKey, equals('subscriptions'));

        expect(kFixtureCategoryTransport.id.value, equals('cat-transport'));
        expect(kFixtureCategoryTransport.iconKey, equals('directions_car'));

        expect(kFixtureCategoryUtilities.id.value, equals('cat-utilities'));
        expect(kFixtureCategoryUtilities.iconKey, equals('bolt'));

        expect(kFixtureCategoryMortgage.id.value, equals('cat-mortgage'));
        expect(kFixtureCategoryMortgage.iconKey, equals('account_balance'));

        expect(kFixtureCategoryFitness.id.value, equals('cat-fitness'));
        expect(kFixtureCategoryFitness.iconKey, equals('fitness_center'));
      });

      test('kFixtureSystemCategories list contains all 8 unique pillars in alphabetical order', () {
        expect(kFixtureSystemCategories.length, equals(8));
        final ids = kFixtureSystemCategories.map((c) => c.id).toSet();
        expect(ids.length, equals(8));

        for (var i = 0; i < kFixtureSystemCategories.length - 1; i++) {
          final a = kFixtureSystemCategories[i].name.toLowerCase();
          final b = kFixtureSystemCategories[i + 1].name.toLowerCase();
          expect(a.compareTo(b) <= 0, isTrue);
        }
      });

      test('kFixtureCategories list contains all unique categories', () {
        expect(kFixtureCategories.length, equals(12));
        final ids = kFixtureCategories.map((c) => c.id).toSet();
        expect(ids.length, equals(12));
      });
    });

    group('Expense Fixtures', () {
      test('kFixtureExpenseRent is valid and active in 2026', () {
        expect(kFixtureExpenseRent.id.value, equals('exp-rent'));
        expect(kFixtureExpenseRent.amount, equals(const Money.fromCents(85000)));
        expect(kFixtureExpenseRent.primaryCategory, equals(kFixtureCategoryHousing.id));
        expect(kFixtureExpenseRent.isActiveAt(kFixtureReferenceDate), isTrue);
      });

      test('kFixtureExpenseMortgage is multi-tagged with Housing and Mortgage', () {
        expect(kFixtureExpenseMortgage.primaryCategory, equals(kFixtureCategoryHousing.id));
        expect(kFixtureExpenseMortgage.secondaryCategories, equals([kFixtureCategoryMortgage.id]));
        expect(kFixtureExpenseMortgage.hasCategory(kFixtureCategoryHousing.id), isTrue);
        expect(kFixtureExpenseMortgage.hasCategory(kFixtureCategoryMortgage.id), isTrue);
        expect(kFixtureExpenseMortgage.hasCategory(kFixtureCategoryTransport.id), isFalse);
      });

      test('kFixtureExpenseNetflix and kFixtureExpenseCarInsurance have accurate cadences', () {
        expect(kFixtureExpenseNetflix.recurrence, isA<Monthly>());
        expect(kFixtureExpenseNetflix.monthlyEquivalent, equals(const Money.fromCents(1799)));

        expect(kFixtureExpenseCarInsurance.recurrence, isA<Yearly>());
        // 600.00 EUR / 12 = 50.00 EUR
        expect(kFixtureExpenseCarInsurance.monthlyEquivalent, equals(const Money.fromCents(5000)));
      });

      test('kFixtureExpenseGymQuarterly and kFixtureExpenseWeeklyCleaning normalize properly', () {
        expect(kFixtureExpenseGymQuarterly.recurrence, isA<EveryNMonths>());
        // 120.00 EUR / 3 = 40.00 EUR
        expect(kFixtureExpenseGymQuarterly.monthlyEquivalent, equals(const Money.fromCents(4000)));

        expect(kFixtureExpenseWeeklyCleaning.recurrence, isA<Weekly>());
        // (5000 * 52) / 12 = 21667 cents (216.67 EUR)
        expect(
          kFixtureExpenseWeeklyCleaning.monthlyEquivalent,
          equals(const Money.fromCents(21667)),
        );
      });

      test('paused and expired expense fixtures reflect temporal statuses', () {
        expect(kFixtureExpensePausedSpotify.isPaused, isTrue);
        expect(kFixtureExpensePausedSpotify.isActiveAt(kFixtureReferenceDate), isFalse);

        expect(kFixtureExpenseExpiredService.isEndedAt(kFixtureReferenceDate), isTrue);
        expect(kFixtureExpenseExpiredService.isActiveAt(kFixtureReferenceDate), isFalse);
      });

      test('kFixtureExpenseElectricityVariable reflects floating bill properties', () {
        expect(kFixtureExpenseElectricityVariable.isVariableAmount, isTrue);
        expect(
          kFixtureExpenseElectricityVariable.lastBilledAmount,
          equals(const Money.fromCents(11250)),
        );
        expect(kFixtureExpenseElectricityVariable.hasBillForMonth(2026, 11), isTrue);
        expect(
          kFixtureExpenseElectricityVariable.cashOutflowInMonth(2026, 11),
          equals(const Money.fromCents(11250)),
        );
        // Non-billed month falls back to estimated amount (85.00 EUR)
        expect(
          kFixtureExpenseElectricityVariable.cashOutflowInMonth(2026, 12),
          equals(const Money.fromCents(8500)),
        );
      });

      test('kFixtureActiveExpenses and kFixtureAllExpenses are unmodifiable', () {
        expect(kFixtureActiveExpenses.length, equals(6));
        expect(kFixtureAllExpenses.length, equals(9));

        expect(
          () => kFixtureActiveExpenses.add(kFixtureExpensePausedSpotify),
          throwsUnsupportedError,
        );
        expect(() => kFixtureAllExpenses.add(kFixtureExpenseRent), throwsUnsupportedError);
      });

      test('aggregate calculations on active fixtures execute deterministically', () {
        final totalMonthly = kFixtureActiveExpenses.totalMonthlyEquivalent();
        // Rent (850) + Mortgage (650) + Netflix (17.99) + CarIns (50) + Gym (40) + Cleaning (216.67)
        // 85000 + 65000 + 1799 + 5000 + 4000 + 21667 = 182466 cents
        expect(totalMonthly, equals(const Money.fromCents(182466)));
      });
    });

    group('Budget Fixtures', () {
      test('budget fixtures represent realistic test limits', () {
        expect(kFixtureBudgetNormal.monthlyLimit, equals(const Money.fromCents(200000)));
        expect(kFixtureBudgetTight.monthlyLimit, equals(const Money.fromCents(100000)));
        expect(kFixtureBudgetGenerous.monthlyLimit, equals(const Money.fromCents(350000)));

        expect(kFixtureBudgets.length, equals(3));
        expect(() => kFixtureBudgets.add(kFixtureBudgetNormal), throwsUnsupportedError);
      });
    });

    group('Factory Creation Helpers', () {
      test('createFixtureCategory generates customized valid entity', () {
        final cat = createFixtureCategory(name: 'Custom', colorKey: 'custom-color');
        expect(cat.name, equals('Custom'));
        expect(cat.colorKey, equals('custom-color'));
        expect(cat.iconKey, equals('category'));
      });

      test('createFixtureExpense generates customized valid expense', () {
        final exp = createFixtureExpense(
          title: 'Custom Exp',
          amount: const Money.fromCents(4500),
          isPaused: true,
        );
        expect(exp.title, equals('Custom Exp'));
        expect(exp.amount, equals(const Money.fromCents(4500)));
        expect(exp.isPaused, isTrue);
      });

      test('createFixtureBudget generates customized valid budget', () {
        final bgt = createFixtureBudget(
          monthlyLimit: const Money.fromCents(50000),
          effectiveTo: DateTime(2027),
        );
        expect(bgt.monthlyLimit, equals(const Money.fromCents(50000)));
        expect(bgt.effectiveTo, equals(DateTime(2027)));
      });

      test('createFixture repositories initialize pre-seeded instances', () async {
        final expRepo = createFixtureExpenseRepository();
        expect((await expRepo.getExpenses()).length, equals(kFixtureActiveExpenses.length));
        expRepo.dispose();

        final catRepo = createFixtureCategoryRepository();
        expect((await catRepo.getCategories()).length, equals(kFixtureCategories.length));
        catRepo.dispose();

        final bgtRepo = createFixtureBudgetRepository();
        expect(await bgtRepo.getCurrentBudget(), equals(kFixtureBudgetNormal));
        bgtRepo.dispose();
      });

      test(
        'user profile fixtures expose valid properties and default notification configuration',
        () {
          expect(kFixtureUserProfileGuest.isGuest, isTrue);
          expect(kFixtureUserProfileGuest.notificationsEnabled, isTrue);
          expect(kFixtureUserProfileGuest.reminderDaysBefore, 1);
          expect(kFixtureUserProfileGuest.reminderHour, 9);
          expect(kFixtureUserProfileGuest.reminderMinute, 0);

          expect(kFixtureUserProfilePro.isGuest, isFalse);
          expect(kFixtureUserProfilePro.tier, SubscriptionTier.pro);
          expect(kFixtureUserProfilePro.reminderDaysBefore, 3);
          expect(kFixtureUserProfilePro.reminderHour, 10);
          expect(kFixtureUserProfilePro.reminderMinute, 30);
        },
      );
    });
  });
}
