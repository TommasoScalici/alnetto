import 'package:alnetto/features/expenses/application/expense_cadence_synchronizer.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExpenseCadenceSynchronizer', () {
    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );

    ExpenseFormState createBaseState({
      required Recurrence recurrence,
      required DateTime startDate,
      DateTime? endDate,
    }) {
      return ExpenseFormState(
        expenseId: null,
        title: 'Internet Fibra',
        amountText: '29,99',
        recurrence: recurrence,
        primaryCategoryId: catCasa.id,
        secondaryCategoryIds: const {},
        startDate: startDate,
        endDate: endDate,
        availableCategories: [catCasa],
      );
    }

    test(
      'onRecurrenceChanged adjusts startDate and recalculates endDate when installments set',
      () {
        final initial = createBaseState(
          recurrence: Monthly(1),
          startDate: DateTime(2026, 3),
          endDate: DateTime(2027, 2, 28), // 12 installments
        );

        // Change to Yearly on August 15
        final updated = ExpenseCadenceSynchronizer.onRecurrenceChanged(
          initial,
          Yearly(month: 8, dayOfMonth: 15),
        );

        expect(updated.recurrence, equals(Yearly(month: 8, dayOfMonth: 15)));
        expect(updated.startDate, equals(DateTime(2026, 8, 15)));
        // 12 yearly installments from 2026-08-15 -> 2037-08-15
        expect(updated.endDate, equals(DateTime(2037, 8, 15)));
      },
    );

    test('onDebitDayChanged clamps days and preserves interval for EveryNMonths', () {
      final initial = createBaseState(
        recurrence: EveryNMonths(intervalMonths: 3, dayOfMonth: 10),
        startDate: DateTime(2026, 2, 10),
      );

      // Debit day changed to 31 (clamped in February 2026 to 28)
      final updated = ExpenseCadenceSynchronizer.onDebitDayChanged(initial, 31);

      expect(updated.recurrence, equals(EveryNMonths(intervalMonths: 3, dayOfMonth: 31)));
      expect(updated.startDate, equals(DateTime(2026, 2, 28)));

      // Out of bounds values are ignored
      final invalid = ExpenseCadenceSynchronizer.onDebitDayChanged(initial, 0);
      expect(invalid, equals(initial));
    });

    test('onWeeklyDayChanged updates target weekday and aligns startDate', () {
      // 2026-03-01 is Sunday (weekday 7)
      final initial = createBaseState(recurrence: Weekly(7), startDate: DateTime(2026, 3));

      // Change to Wednesday (weekday 3)
      final updated = ExpenseCadenceSynchronizer.onWeeklyDayChanged(initial, DateTime.wednesday);

      expect(updated.recurrence, equals(Weekly(3)));
      // Difference: 3 - 7 = -4 days -> 2026-02-25
      expect(updated.startDate, equals(DateTime(2026, 2, 25)));

      // Out of range weekday is ignored
      final invalid = ExpenseCadenceSynchronizer.onWeeklyDayChanged(initial, 8);
      expect(invalid, equals(initial));
    });

    test('onYearlyMonthAndDayChanged updates recurrence and start date with clamp', () {
      final initial = createBaseState(
        recurrence: Yearly(month: 1, dayOfMonth: 1),
        startDate: DateTime(2026),
      );

      // Leap year check: 2026 is non-leap, Feb 29 clamps to Feb 28
      final updated = ExpenseCadenceSynchronizer.onYearlyMonthAndDayChanged(
        initial,
        month: 2,
        dayOfMonth: 29,
      );

      expect(updated.recurrence, equals(Yearly(month: 2, dayOfMonth: 28)));
      expect(updated.startDate, equals(DateTime(2026, 2, 28)));

      // Invalid month or day is ignored
      final invalidMonth = ExpenseCadenceSynchronizer.onYearlyMonthAndDayChanged(
        initial,
        month: 13,
        dayOfMonth: 10,
      );
      expect(invalidMonth, equals(initial));
    });

    test('onStartDateChanged updates recurrence anchor to match date parts', () {
      final initialMonthly = createBaseState(recurrence: Monthly(1), startDate: DateTime(2026));

      final updatedMonthly = ExpenseCadenceSynchronizer.onStartDateChanged(
        initialMonthly,
        DateTime(2026, 5, 17),
      );

      expect(updatedMonthly.startDate, equals(DateTime(2026, 5, 17)));
      expect(updatedMonthly.recurrence, equals(Monthly(17)));

      final initialWeekly = createBaseState(
        recurrence: Weekly(1),
        startDate: DateTime(2026, 5, 18), // Monday
      );

      final updatedWeekly = ExpenseCadenceSynchronizer.onStartDateChanged(
        initialWeekly,
        DateTime(2026, 5, 22), // Friday (5)
      );

      expect(updatedWeekly.startDate, equals(DateTime(2026, 5, 22)));
      expect(updatedWeekly.recurrence, equals(Weekly(5)));
    });

    test('onInstallmentsChanged computes exact end date and ignores invalid counts', () {
      final initial = createBaseState(recurrence: Monthly(15), startDate: DateTime(2026, 1, 15));

      final with6 = ExpenseCadenceSynchronizer.onInstallmentsChanged(initial, 6);
      // 6 monthly installments starting Jan 15 ends June 15
      expect(with6.endDate, equals(DateTime(2026, 6, 15)));

      final invalid = ExpenseCadenceSynchronizer.onInstallmentsChanged(initial, 0);
      expect(invalid, equals(initial));
    });
  });
}
