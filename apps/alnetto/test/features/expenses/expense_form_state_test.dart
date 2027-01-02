import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExpenseFormState Unit Tests', () {
    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );
    final catSvago = Category(
      id: const CategoryId.fromTrusted('cat-svago'),
      name: 'Svago',
      iconKey: 'movie',
      colorKey: 'sky',
    );

    test('validates title, amount, category, and date boundaries', () {
      final state = ExpenseFormState(
        expenseId: null,
        title: '',
        amountText: '',
        recurrence: Monthly(1),
        primaryCategoryId: null,
        secondaryCategoryIds: const {},
        startDate: DateTime(2026),
        availableCategories: [catCasa, catSvago],
      );

      expect(state.isTitleValid, isFalse);
      expect(state.isAmountValid, isFalse);
      expect(state.isCategoryValid, isFalse);
      expect(state.isEndDateValid, isTrue);
      expect(state.isValid, isFalse);
      expect(state.hasUserManuallySelectedPrimaryCategory, isFalse);

      final validState = state.copyWith(
        title: 'Affitto',
        amountText: '600,00',
        primaryCategoryId: catCasa.id,
      );

      expect(validState.isTitleValid, isTrue);
      expect(validState.isAmountValid, isTrue);
      expect(validState.isCategoryValid, isTrue);
      expect(validState.isValid, isTrue);
      expect(validState.parsedAmount, equals(const Money.fromCents(60000)));
      expect(validState.monthlyEquivalent, equals(const Money.fromCents(60000)));
      expect(validState.totalInstallments, isNull);
      expect(validState.totalContractAmount, isNull);
      expect(validState.selectedPrimaryCategory, equals(catCasa));
      expect(validState.selectedSecondaryCategories, isEmpty);
    });

    test('calculates installment counts and commitments when end date is specified', () {
      final state = ExpenseFormState(
        expenseId: null,
        title: 'Finanziamento',
        amountText: '100,00',
        recurrence: Monthly(1),
        primaryCategoryId: catCasa.id,
        secondaryCategoryIds: {catSvago.id},
        startDate: DateTime(2026),
        endDate: DateTime(2026, 12, 31),
        availableCategories: [catCasa, catSvago],
      );

      expect(state.isValid, isTrue);
      expect(state.totalInstallments, equals(12));
      expect(state.totalContractAmount, equals(const Money.fromCents(120000)));
      expect(state.selectedSecondaryCategories, equals([catSvago]));
    });

    test('flags invalid end date when earlier than start date', () {
      final state = ExpenseFormState(
        expenseId: null,
        title: 'Palestra',
        amountText: '50,00',
        recurrence: Monthly(1),
        primaryCategoryId: catSvago.id,
        secondaryCategoryIds: const {},
        startDate: DateTime(2026, 6),
        endDate: DateTime(2026, 5),
        availableCategories: [catCasa, catSvago],
      );

      expect(state.isEndDateValid, isFalse);
      expect(state.isValid, isFalse);
      expect(state.totalInstallments, isNull);
    });

    test('enforces max expense amount limit (€999,999.99) and flags isAmountTooHigh', () {
      final baseState = ExpenseFormState(
        expenseId: null,
        title: 'Mutuo',
        amountText: '1000000',
        recurrence: Monthly(1),
        primaryCategoryId: catCasa.id,
        secondaryCategoryIds: const {},
        startDate: DateTime(2026),
        availableCategories: [catCasa],
      );

      expect(baseState.isAmountTooHigh, isTrue);
      expect(baseState.isAmountValid, isFalse);
      expect(baseState.isValid, isFalse);

      final maxPermittedState = baseState.copyWith(amountText: '999999,99');
      expect(maxPermittedState.isAmountTooHigh, isFalse);
      expect(maxPermittedState.isAmountValid, isTrue);
      expect(maxPermittedState.isValid, isTrue);
      expect(
        maxPermittedState.parsedAmount?.minorUnits,
        equals(ExpenseFormState.maxExpenseMinorUnits),
      );
    });

    test('preserves and toggles hasUserManuallySelectedPrimaryCategory via copyWith', () {
      final state = ExpenseFormState(
        expenseId: null,
        title: 'Netflix',
        amountText: '12,99',
        recurrence: Monthly(1),
        primaryCategoryId: catSvago.id,
        secondaryCategoryIds: const {},
        startDate: DateTime(2026),
        availableCategories: [catCasa, catSvago],
      );

      expect(state.hasUserManuallySelectedPrimaryCategory, isFalse);

      final manualState = state.copyWith(hasUserManuallySelectedPrimaryCategory: true);
      expect(manualState.hasUserManuallySelectedPrimaryCategory, isTrue);
    });

    test('tracks hasUnsavedChanges accurately in create and edit modes', () {
      final initial = ExpenseFormState.initial(
        today: DateTime(2026, 6, 15),
        currency: Currency.eur,
        categories: [catCasa, catSvago],
      );
      expect(initial.hasUnsavedChanges, isFalse);
      expect(initial.copyWith(title: 'Fibra').hasUnsavedChanges, isTrue);

      final original = Expense(
        id: const ExpenseId.fromTrusted('exp-1'),
        title: 'Affitto',
        amount: const Money.fromCents(60000),
        recurrence: Monthly(1),
        categoryIds: [catCasa.id],
        startDate: DateTime(2026),
      );
      final editClean = ExpenseFormState.fromExpense(
        expense: original,
        categories: [catCasa, catSvago],
      );
      expect(editClean.hasUnsavedChanges, isFalse);
      expect(editClean.copyWith(amountText: '650,00').hasUnsavedChanges, isTrue);
    });

    test('fromExpense and parsedAmount respect active English locale without 1000x corruption', () {
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-en'),
        title: 'Rent',
        amount: const Money.fromCents(150000),
        recurrence: Monthly(1),
        categoryIds: [catCasa.id],
        startDate: DateTime(2026),
      );

      final formState = ExpenseFormState.fromExpense(
        expense: expense,
        categories: [catCasa, catSvago],
        locale: 'en_US',
      );
      expect(formState.amountText, '1,500.00');
      expect(formState.parsedAmount, const Money.fromCents(150000));
      expect(formState.hasUnsavedChanges, isFalse);

      final updated = formState.copyWith(amountText: '2,500');
      expect(updated.parsedAmount, const Money.fromCents(250000));
    });

    test('yearlyEstimatedCost computes exact annual total without monthly rounding drift', () {
      final base = ExpenseFormState.initial(
        today: DateTime(2026, 6, 15),
        currency: Currency.eur,
        categories: [catCasa, catSvago],
      );

      final yearlyPrime = base.copyWith(
        amountText: '49,90',
        recurrence: Yearly(month: 6, dayOfMonth: 15),
      );
      expect(yearlyPrime.monthlyEquivalent, const Money.fromCents(416));
      expect(yearlyPrime.yearlyEstimatedCost, const Money.fromCents(4990));

      final weekly = base.copyWith(amountText: '10,00', recurrence: Weekly(DateTime.monday));
      expect(weekly.yearlyEstimatedCost, const Money.fromCents(52000));

      final quarterly = base.copyWith(
        amountText: '100,00',
        recurrence: EveryNMonths(intervalMonths: 3, dayOfMonth: 15),
      );
      expect(quarterly.yearlyEstimatedCost, const Money.fromCents(40000));
    });
  });
}
