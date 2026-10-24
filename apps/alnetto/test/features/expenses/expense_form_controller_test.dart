import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/application/expense_form_controller.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  });

  group('ExpenseFormController Integration Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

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

    final existingExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-netflix'),
      title: 'Netflix',
      amount: const Money.fromCents(1799),
      recurrence: Monthly(15),
      categoryIds: [catSvago.id],
      startDate: DateTime(2026, 2),
      notes: 'Piano Premium 4K',
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);

      await store.categories.saveCategory(catCasa);
      await store.categories.saveCategory(catSvago);
      await store.expenses.saveExpense(existingExpense);
    });

    tearDown(() async {
      await store.close();
    });

    ProviderContainer createContainer() {
      final container = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(fakeClock),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('loads default values for new expense creation mode', () async {
      final container = createContainer();
      final formState = await container.read(expenseFormControllerProvider(null).future);

      expect(formState.isEditing, isFalse);
      expect(formState.title, isEmpty);
      expect(formState.amountText, isEmpty);
      expect(formState.primaryCategoryId, equals(catCasa.id));
      expect(formState.secondaryCategoryIds, isEmpty);
      expect(formState.startDate, equals(DateTime(2026, 6, 15)));
      expect(formState.endDate, isNull);
      expect(formState.availableCategories.length, equals(2));
    });

    test('loads existing expense values for edit mode', () async {
      final container = createContainer();
      final formState = await container.read(expenseFormControllerProvider('exp-netflix').future);

      expect(formState.isEditing, isTrue);
      expect(formState.title, equals('Netflix'));
      expect(formState.parsedAmount, equals(const Money.fromCents(1799)));
      expect(formState.primaryCategoryId, equals(catSvago.id));
      expect(formState.notes, equals('Piano Premium 4K'));
    });

    test('updates form fields and handles category mutations', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider(null);
      await container.read(provider.future);

      final notifier = container.read(provider.notifier)
        ..setTitle('Nuova Spesa')
        ..setAmountText('49,99')
        ..setRecurrence(Weekly(DateTime.friday))
        ..setStartDate(DateTime(2026, 7))
        ..setEndDate(DateTime(2026, 12, 31))
        ..setNotes('Nuove note')
        ..setPrimaryCategory(catCasa.id)
        ..toggleSecondaryCategory(catSvago.id);

      final state = container.read(provider).asData!.value;
      expect(state.title, equals('Nuova Spesa'));
      expect(state.parsedAmount, equals(const Money.fromCents(4999)));
      expect(state.recurrence, isA<Weekly>());
      expect(state.primaryCategoryId, equals(catCasa.id));
      expect(state.secondaryCategoryIds, contains(catSvago.id));
      expect(state.startDate, equals(DateTime(2026, 7)));
      expect(state.endDate, equals(DateTime(2026, 12, 31)));
      expect(state.notes, equals('Nuove note'));

      // If category is primary, toggling secondary does nothing
      notifier.toggleSecondaryCategory(catCasa.id);
      expect(
        container.read(provider).asData!.value.secondaryCategoryIds,
        isNot(contains(catCasa.id)),
      );

      // Setting primary category removes it from secondary
      notifier.setPrimaryCategory(catSvago.id);
      expect(container.read(provider).asData!.value.primaryCategoryId, equals(catSvago.id));
      expect(container.read(provider).asData!.value.secondaryCategoryIds, isEmpty);
    });

    test('saves new expense to repository successfully', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider(null);
      await container.read(provider.future);

      final notifier = container.read(provider.notifier)
        ..setTitle('Fibra Internet')
        ..setAmountText('29,90')
        ..setPrimaryCategory(catCasa.id);

      final result = await notifier.saveExpense();
      expect(result, isTrue);

      final savedList = await store.expenses.getExpenses();
      final created = savedList.firstWhere((e) => e.title == 'Fibra Internet');
      expect(created.amount, equals(const Money.fromCents(2990)));
      expect(created.primaryCategory, equals(catCasa.id));
    });

    test('updates existing expense in repository', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider('exp-netflix');
      await container.read(provider.future);

      final notifier = container.read(provider.notifier)
        ..setTitle('Netflix Standard')
        ..setAmountText('13,99');

      final result = await notifier.saveExpense();
      expect(result, isTrue);

      final updated = await store.expenses.getExpenseById(
        const ExpenseId.fromTrusted('exp-netflix'),
      );
      expect(updated, isNotNull);
      expect(updated!.title, equals('Netflix Standard'));
      expect(updated.amount, equals(const Money.fromCents(1399)));
    });

    test('returns false when saveExpense is invoked on invalid state', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider(null);
      await container.read(provider.future);

      final notifier = container.read(provider.notifier);
      // Empty title & amount
      final result = await notifier.saveExpense();
      expect(result, isFalse);
    });

    test('synchronizes recurrence cadence and start date bidirectionally', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider(null);
      await container.read(provider.future);
      final notifier = container.read(provider.notifier)..setDebitDay(5);

      // Initially Monthly(15), startDate 2026-06-15
      // 1. Changing debit day synchronizes startDate
      var state = container.read(provider).asData!.value;
      expect(state.recurrence, equals(Monthly(5)));
      expect(state.startDate, equals(DateTime(2026, 6, 5)));

      // 2. Setting startDate synchronizes Monthly recurrence
      notifier.setStartDate(DateTime(2026, 8, 22));
      state = container.read(provider).asData!.value;
      expect(state.startDate, equals(DateTime(2026, 8, 22)));
      expect(state.recurrence, equals(Monthly(22)));

      // 3. Changing to Weekly synchronizes startDate weekday
      notifier.setWeeklyDay(DateTime.monday);
      state = container.read(provider).asData!.value;
      expect(state.recurrence, equals(Weekly(DateTime.monday)));
      expect(state.startDate.weekday, equals(DateTime.monday));

      // 4. Changing to Yearly synchronizes startDate month and day
      notifier.setYearlyMonthAndDay(month: 11, dayOfMonth: 19);
      state = container.read(provider).asData!.value;
      expect(state.recurrence, equals(Yearly(month: 11, dayOfMonth: 19)));
      expect(state.startDate.month, equals(11));
      expect(state.startDate.day, equals(19));

      // 5. When duration plan has installments, changing startDate recalculates endDate
      notifier.setDurationTerminated();
      state = container.read(provider).asData!.value;
      expect(state.totalInstallments, equals(12));
      final originalEndDate = state.endDate;

      notifier.setStartDate(DateTime(2027, 4, 10));
      state = container.read(provider).asData!.value;
      expect(state.startDate, equals(DateTime(2027, 4, 10)));
      expect(state.totalInstallments, equals(12));
      expect(state.endDate, isNot(equals(originalEndDate)));
    });

    test('creates custom secondary category, refreshes categories, and selects it', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider(null);
      await container.read(provider.future);

      final notifier = container.read(provider.notifier);
      final initialCategoriesCount = container
          .read(provider)
          .asData!
          .value
          .availableCategories
          .length;

      final created = await notifier.createAndSelectSecondaryCategory(
        name: 'Spotify',
        iconKey: 'spotify',
        colorKey: 'emerald',
      );

      final state = container.read(provider).asData!.value;
      expect(state.availableCategories.length, equals(initialCategoriesCount + 1));
      expect(state.availableCategories.any((c) => c.id == created.id), isTrue);
      expect(state.secondaryCategoryIds.contains(created.id), isTrue);
    });

    test('fetches smart suggestions upon title update and applies suggestion', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider(null);
      final sub = container.listen(provider, (_, _) {});
      await container.read(provider.future);

      // Title typing triggers suggestions
      container.read(provider.notifier).setTitle('Spotify Premium');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final state = container.read(provider).asData!.value;
      expect(state.suggestions, isNotEmpty);
      final suggestion = state.suggestions.first;
      expect(suggestion.suggestedTag, equals('Spotify'));

      // Apply suggestion
      await container.read(provider.notifier).applySuggestion(suggestion);

      final updatedState = container.read(provider).asData!.value;
      expect(updatedState.primaryCategoryId, equals(SystemCategories.subscriptionsId));
      expect(
        updatedState.availableCategories.any(
          (c) => c.name == 'Spotify' && updatedState.secondaryCategoryIds.contains(c.id),
        ),
        isTrue,
      );
      sub.close();
    });
  });
}
