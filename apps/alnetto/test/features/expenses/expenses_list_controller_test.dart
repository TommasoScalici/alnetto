import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto/features/expenses/application/expenses_list_controller.dart';
import 'package:alnetto/features/expenses/application/expenses_list_state.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExpensesFilterState', () {
    final now = DateTime(2026, 6, 15);
    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );
    final catUtenze = Category(
      id: const CategoryId.fromTrusted('cat-utenze'),
      name: 'Utenze',
      iconKey: 'bolt',
      colorKey: 'amber',
    );

    final activeExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-active'),
      title: 'Affitto Casa',
      amount: const Money.fromCents(60000),
      recurrence: Monthly(1),
      categoryIds: [catCasa.id, catUtenze.id],
      startDate: DateTime(2026),
      notes: 'Contratto 4+4',
    );

    final pausedExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-paused'),
      title: 'Palestra',
      amount: const Money.fromCents(5000),
      recurrence: Monthly(10),
      categoryIds: [catCasa.id],
      startDate: DateTime(2026),
      isPaused: true,
    );

    final endedExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-ended'),
      title: 'Finanziamento TV',
      amount: const Money.fromCents(3000),
      recurrence: Monthly(1),
      categoryIds: [catCasa.id],
      startDate: DateTime(2025),
      endDate: DateTime(2026, 5, 31),
    );

    test('default state has no active filters and matches all', () {
      const state = ExpensesFilterState();
      expect(state.hasActiveFilters, isFalse);
      expect(state.matches(activeExpense, now), isTrue);
      expect(state.matches(pausedExpense, now), isTrue);
      expect(state.matches(endedExpense, now), isTrue);
    });

    test('hasActiveFilters reflects changes to query, lifecycle, and category', () {
      expect(const ExpensesFilterState(searchQuery: 'casa').hasActiveFilters, isTrue);
      expect(
        const ExpensesFilterState(lifecycleFilter: ExpenseLifecycleFilter.active).hasActiveFilters,
        isTrue,
      );
      expect(ExpensesFilterState(selectedCategoryId: catCasa.id).hasActiveFilters, isTrue);
    });

    test('activeCriteriaCount counts non-search active criteria accurately', () {
      const stateEmpty = ExpensesFilterState();
      expect(stateEmpty.activeCriteriaCount, equals(0));

      const stateLifecycle = ExpensesFilterState(lifecycleFilter: ExpenseLifecycleFilter.paused);
      expect(stateLifecycle.activeCriteriaCount, equals(1));

      final stateBoth = ExpensesFilterState(
        lifecycleFilter: ExpenseLifecycleFilter.active,
        selectedCategoryId: catCasa.id,
      );
      expect(stateBoth.activeCriteriaCount, equals(2));

      const stateSearchOnly = ExpensesFilterState(searchQuery: 'affitto');
      expect(stateSearchOnly.activeCriteriaCount, equals(0));
    });

    test('filters correctly by lifecycle status', () {
      const filterActive = ExpensesFilterState(lifecycleFilter: ExpenseLifecycleFilter.active);
      expect(filterActive.matches(activeExpense, now), isTrue);
      expect(filterActive.matches(pausedExpense, now), isFalse);
      expect(filterActive.matches(endedExpense, now), isFalse);

      const filterPaused = ExpensesFilterState(lifecycleFilter: ExpenseLifecycleFilter.paused);
      expect(filterPaused.matches(activeExpense, now), isFalse);
      expect(filterPaused.matches(pausedExpense, now), isTrue);
      expect(filterPaused.matches(endedExpense, now), isFalse);

      const filterEnded = ExpensesFilterState(lifecycleFilter: ExpenseLifecycleFilter.ended);
      expect(filterEnded.matches(activeExpense, now), isFalse);
      expect(filterEnded.matches(pausedExpense, now), isFalse);
      expect(filterEnded.matches(endedExpense, now), isTrue);
    });

    test('filters correctly by search query matching title or notes', () {
      const filterTitle = ExpensesFilterState(searchQuery: 'affitto');
      expect(filterTitle.matches(activeExpense, now), isTrue);
      expect(filterTitle.matches(pausedExpense, now), isFalse);

      const filterNotes = ExpensesFilterState(searchQuery: '4+4');
      expect(filterNotes.matches(activeExpense, now), isTrue);
      expect(filterNotes.matches(pausedExpense, now), isFalse);

      const filterNoMatch = ExpensesFilterState(searchQuery: 'inesistente');
      expect(filterNoMatch.matches(activeExpense, now), isFalse);
    });

    test('filters correctly by primary category and secondary tags', () {
      final filterCasa = ExpensesFilterState(selectedCategoryId: catCasa.id);
      expect(filterCasa.matches(activeExpense, now), isTrue);

      final filterUtenze = ExpensesFilterState(selectedCategoryId: catUtenze.id);
      expect(filterUtenze.matches(activeExpense, now), isTrue);
      expect(filterUtenze.matches(pausedExpense, now), isFalse);
    });

    test('copyWith updates fields as expected', () {
      const initial = ExpensesFilterState();
      final updated = initial.copyWith(
        searchQuery: 'test',
        lifecycleFilter: ExpenseLifecycleFilter.paused,
        selectedCategoryId: () => catCasa.id,
      );

      expect(updated.searchQuery, equals('test'));
      expect(updated.lifecycleFilter, equals(ExpenseLifecycleFilter.paused));
      expect(updated.selectedCategoryId, equals(catCasa.id));

      final clearedCategory = updated.copyWith(selectedCategoryId: () => null);
      expect(clearedCategory.selectedCategoryId, isNull);
    });
  });

  group('ExpensesListState', () {
    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );
    final catUtenze = Category(
      id: const CategoryId.fromTrusted('cat-utenze'),
      name: 'Utenze',
      iconKey: 'bolt',
      colorKey: 'amber',
    );

    final exp1 = Expense(
      id: const ExpenseId.fromTrusted('exp-1'),
      title: 'Affitto',
      amount: const Money.fromCents(60000),
      recurrence: Monthly(1),
      categoryIds: [catCasa.id, catUtenze.id],
      startDate: DateTime(2026),
    );

    test('exposes unmodifiable lists and correct helper getters', () {
      final state = ExpensesListState(
        allExpenses: [exp1],
        filteredExpenses: [exp1],
        categoriesById: {catCasa.id: catCasa, catUtenze.id: catUtenze},
        filter: const ExpensesFilterState(),
        totalFilteredMonthlyEquivalent: const Money.fromCents(60000),
        now: DateTime(2026, 6),
      );

      expect(state.hasExpenses, isTrue);
      expect(state.hasFilteredResults, isTrue);
      expect(state.totalCount, equals(1));
      expect(state.filteredCount, equals(1));
      expect(state.primaryCategoryOf(exp1), equals(catCasa));
      expect(state.secondaryCategoriesOf(exp1), equals([catUtenze]));

      expect(() => state.allExpenses.add(exp1), throwsUnsupportedError);
      expect(() => state.filteredExpenses.add(exp1), throwsUnsupportedError);
      expect(() => state.categoriesById[catCasa.id] = catCasa, throwsUnsupportedError);
    });
  });

  group('ExpensesListController Integration Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );
    final catAbbonamenti = Category(
      id: const CategoryId.fromTrusted('cat-sub'),
      name: 'Abbonamenti',
      iconKey: 'subscriptions',
      colorKey: 'indigo',
    );

    final expAffitto = Expense(
      id: const ExpenseId.fromTrusted('exp-affitto'),
      title: 'Affitto Casa',
      amount: const Money.fromCents(50000),
      recurrence: Monthly(1),
      categoryIds: [catCasa.id],
      startDate: DateTime(2026),
      notes: 'Bonifico automatico',
    );

    final expNetflix = Expense(
      id: const ExpenseId.fromTrusted('exp-netflix'),
      title: 'Netflix',
      amount: const Money.fromCents(1800),
      recurrence: Monthly(15),
      categoryIds: [catAbbonamenti.id],
      startDate: DateTime(2026),
      isPaused: true,
    );

    final expTerminata = Expense(
      id: const ExpenseId.fromTrusted('exp-conclusa'),
      title: 'Vecchia Spesa',
      amount: const Money.fromCents(2000),
      recurrence: Monthly(10),
      categoryIds: [catCasa.id],
      startDate: DateTime(2025),
      endDate: DateTime(2026, 3),
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);

      await store.categories.saveCategory(catCasa);
      await store.categories.saveCategory(catAbbonamenti);

      await store.expenses.saveExpense(expAffitto);
      await store.expenses.saveExpense(expNetflix);
      await store.expenses.saveExpense(expTerminata);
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
      final sub = container.listen(expensesListControllerProvider, (_, _) {});
      addTearDown(sub.close);
      addTearDown(container.dispose);
      return container;
    }

    test('emits initial unfiltered state with all expenses and total monthly equivalent', () async {
      final container = createContainer();
      final state = await container.read(expensesListControllerProvider.future);

      expect(state.allExpenses.length, equals(3));
      expect(state.filteredExpenses.length, equals(3));
      expect(state.totalCount, equals(3));
      expect(state.filteredCount, equals(3));
      // Active total monthly: Affitto (500.00 EUR); paused Netflix and ended Vecchia Spesa excluded
      expect(state.totalFilteredMonthlyEquivalent, equals(const Money.fromCents(50000)));
    });

    test('setSearchQuery filters expenses by title and notes', () async {
      final container = createContainer();
      await container.read(expensesListControllerProvider.future);

      container.read(expensesListControllerProvider.notifier).setSearchQuery('netflix');
      await pumpEventQueue();

      final updatedState = container.read(expensesListControllerProvider).requireValue;
      expect(updatedState.filteredExpenses.length, equals(1));
      expect(updatedState.filteredExpenses.first.id, equals(expNetflix.id));
      // Netflix is paused, so under default `all` filter active monthly total remains zero
      expect(updatedState.totalFilteredMonthlyEquivalent, equals(const Money.zero()));
    });

    test('setLifecycleFilter filters expenses by active, paused, and ended', () async {
      final container = createContainer();
      await container.read(expensesListControllerProvider.future);

      // Active filter
      container
          .read(expensesListControllerProvider.notifier)
          .setLifecycleFilter(ExpenseLifecycleFilter.active);
      await pumpEventQueue();
      var state = container.read(expensesListControllerProvider).requireValue;
      expect(state.filteredExpenses.length, equals(1));
      expect(state.filteredExpenses.first.id, equals(expAffitto.id));
      expect(state.totalFilteredMonthlyEquivalent, equals(const Money.fromCents(50000)));

      // Paused filter
      container
          .read(expensesListControllerProvider.notifier)
          .setLifecycleFilter(ExpenseLifecycleFilter.paused);
      await pumpEventQueue();
      state = container.read(expensesListControllerProvider).requireValue;
      expect(state.filteredExpenses.length, equals(1));
      expect(state.filteredExpenses.first.id, equals(expNetflix.id));
      expect(state.totalFilteredMonthlyEquivalent, equals(const Money.fromCents(1800)));

      // Ended filter
      container
          .read(expensesListControllerProvider.notifier)
          .setLifecycleFilter(ExpenseLifecycleFilter.ended);
      await pumpEventQueue();
      state = container.read(expensesListControllerProvider).requireValue;
      expect(state.filteredExpenses.length, equals(1));
      expect(state.filteredExpenses.first.id, equals(expTerminata.id));
      expect(state.totalFilteredMonthlyEquivalent, equals(const Money.fromCents(2000)));
    });

    test('setSelectedCategory and resetFilters work correctly', () async {
      final container = createContainer();
      await container.read(expensesListControllerProvider.future);

      container
          .read(expensesListControllerProvider.notifier)
          .setSelectedCategory(catAbbonamenti.id);
      await pumpEventQueue();
      var state = container.read(expensesListControllerProvider).requireValue;
      expect(state.filteredExpenses.length, equals(1));
      expect(state.filteredExpenses.first.id, equals(expNetflix.id));

      container.read(expensesListControllerProvider.notifier).resetFilters();
      await pumpEventQueue();
      state = container.read(expensesListControllerProvider).requireValue;
      expect(state.filteredExpenses.length, equals(3));
      expect(state.filter.hasActiveFilters, isFalse);
    });

    test('togglePauseExpense saves toggled expense to persistence store', () async {
      final container = createContainer();
      await container.read(expensesListControllerProvider.future);

      await container.read(expensesListControllerProvider.notifier).togglePauseExpense(expAffitto);

      final reloaded = await store.expenses.getExpenseById(expAffitto.id);
      expect(reloaded!.isPaused, isTrue);
    });

    test('deleteExpense removes expense from store', () async {
      final container = createContainer();
      await container.read(expensesListControllerProvider.future);

      await container.read(expensesListControllerProvider.notifier).deleteExpense(expAffitto.id);

      final reloaded = await store.expenses.getExpenseById(expAffitto.id);
      expect(reloaded, isNull);
    });
  });
}
