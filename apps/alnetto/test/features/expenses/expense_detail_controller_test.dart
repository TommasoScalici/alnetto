import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/application/expense_detail_controller.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExpenseDetailState Unit Tests', () {
    final catMutuo = Category(
      id: const CategoryId.fromTrusted('cat-mutuo'),
      name: 'Mutuo',
      iconKey: 'account_balance',
      colorKey: 'primary',
    );
    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'indigo',
    );

    final installmentExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-loan'),
      title: 'Mutuo Prima Casa',
      amount: const Money.fromCents(75000),
      recurrence: Monthly(5),
      categoryIds: [catMutuo.id, catCasa.id],
      startDate: DateTime(2026),
      endDate: DateTime(2026, 12, 31),
      notes: 'Tasso fisso 2.1%',
    );

    test('exposes all installment metrics, categories, and getters correctly', () {
      final now = DateTime(2026, 6, 10);
      final state = ExpenseDetailState(
        expense: installmentExpense,
        primaryCategory: catMutuo,
        secondaryCategories: [catCasa],
        now: now,
      );

      expect(state.amount, equals(const Money.fromCents(75000)));
      expect(state.monthlyEquivalent, equals(const Money.fromCents(75000)));
      expect(state.isPaused, isFalse);
      expect(state.isInstallment, isTrue);
      expect(state.totalInstallments, equals(12));
      expect(state.completedInstallments, equals(6));
      expect(state.remainingInstallments, equals(6));
      expect(state.installmentProgress, closeTo(0.5, 0.001));
      expect(state.totalContractAmount, equals(const Money.fromCents(900000)));
      expect(state.nextDueDate, equals(DateTime(2026, 7, 5)));
      expect(state.notes, equals('Tasso fisso 2.1%'));
      expect(state.primaryCategory, equals(catMutuo));
      expect(state.secondaryCategories, equals([catCasa]));

      expect(() => state.secondaryCategories.add(catCasa), throwsUnsupportedError);
    });

    test('equality and hashCode support structural comparison', () {
      final now = DateTime(2026, 6, 10);
      final state1 = ExpenseDetailState(
        expense: installmentExpense,
        primaryCategory: catMutuo,
        secondaryCategories: [catCasa],
        now: now,
      );
      final state2 = ExpenseDetailState(
        expense: installmentExpense,
        primaryCategory: catMutuo,
        secondaryCategories: [catCasa],
        now: now,
      );

      expect(state1, equals(state2));
      expect(state1.hashCode, equals(state2.hashCode));
    });
  });

  group('ExpenseDetailController Integration Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );

    final expAffitto = Expense(
      id: const ExpenseId.fromTrusted('exp-affitto'),
      title: 'Affitto',
      amount: const Money.fromCents(60000),
      recurrence: Monthly(1),
      categoryIds: [catCasa.id],
      startDate: DateTime(2026),
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);

      await store.categories.saveCategory(catCasa);
      await store.expenses.saveExpense(expAffitto);
    });

    tearDown(() async {
      await store.close();
    });

    ProviderContainer createContainer(String expenseId) {
      final container = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(fakeClock),
        ],
      );
      final sub = container.listen(expenseDetailControllerProvider(expenseId), (_, _) {});
      addTearDown(sub.close);
      addTearDown(container.dispose);
      return container;
    }

    test('emits resolved ExpenseDetailState when expense exists in store', () async {
      final container = createContainer('exp-affitto');
      final state = await container.read(expenseDetailControllerProvider('exp-affitto').future);

      expect(state, isNotNull);
      expect(state!.expense.title, equals('Affitto'));
      expect(state.primaryCategory, equals(catCasa));
      expect(state.amount, equals(const Money.fromCents(60000)));
      expect(state.isPaused, isFalse);
    });

    test('emits null when expense is not found in store', () async {
      final container = createContainer('exp-unknown');
      final state = await container.read(expenseDetailControllerProvider('exp-unknown').future);

      expect(state, isNull);
    });

    test('togglePause updates the paused status in persistence store', () async {
      final container = createContainer('exp-affitto');
      await container.read(expenseDetailControllerProvider('exp-affitto').future);

      await container.read(expenseDetailControllerProvider('exp-affitto').notifier).togglePause();

      final reloaded = await store.expenses.getExpenseById(expAffitto.id);
      expect(reloaded!.isPaused, isTrue);

      await pumpEventQueue();
      final updatedState = container
          .read(expenseDetailControllerProvider('exp-affitto'))
          .requireValue;
      expect(updatedState!.isPaused, isTrue);
    });

    test('toggleReminder updates reminderEnabled status in persistence store', () async {
      final container = createContainer('exp-affitto');
      await container.read(expenseDetailControllerProvider('exp-affitto').future);

      expect(expAffitto.reminderEnabled, isTrue);

      await container
          .read(expenseDetailControllerProvider('exp-affitto').notifier)
          .toggleReminder();

      final reloaded = await store.expenses.getExpenseById(expAffitto.id);
      expect(reloaded!.reminderEnabled, isFalse);

      await pumpEventQueue();
      final updatedState = container
          .read(expenseDetailControllerProvider('exp-affitto'))
          .requireValue;
      expect(updatedState!.expense.reminderEnabled, isFalse);
    });

    test('updateLastBill records actual bill and updates persistence store', () async {
      final container = createContainer('exp-affitto');
      await container.read(expenseDetailControllerProvider('exp-affitto').future);

      const newAmount = Money.fromCents(64500);
      final newDate = DateTime(2026, 6, 15);

      await container
          .read(expenseDetailControllerProvider('exp-affitto').notifier)
          .updateLastBill(amount: newAmount, date: newDate);

      final reloaded = await store.expenses.getExpenseById(expAffitto.id);
      expect(reloaded!.lastBilledAmount, equals(newAmount));
      expect(reloaded.lastBilledDate, equals(newDate));

      await pumpEventQueue();
      final updatedState = container
          .read(expenseDetailControllerProvider('exp-affitto'))
          .requireValue;
      expect(updatedState!.expense.lastBilledAmount, equals(newAmount));
      expect(updatedState.expense.lastBilledDate, equals(newDate));

      // Once terminated, updateLastBill must be a no-op
      await container
          .read(expenseDetailControllerProvider('exp-affitto').notifier)
          .terminateContract();
      await pumpEventQueue();

      await container
          .read(expenseDetailControllerProvider('exp-affitto').notifier)
          .updateLastBill(amount: const Money.fromCents(99999), date: DateTime(2026, 6, 15));
      await pumpEventQueue();

      final afterEnded = await store.expenses.getExpenseById(expAffitto.id);
      expect(afterEnded!.lastBilledAmount, equals(newAmount));
    });

    test('deleteExpense removes the expense from persistence store', () async {
      final container = createContainer('exp-affitto');
      await container.read(expenseDetailControllerProvider('exp-affitto').future);

      await container.read(expenseDetailControllerProvider('exp-affitto').notifier).deleteExpense();

      final reloaded = await store.expenses.getExpenseById(expAffitto.id);
      expect(reloaded, isNull);

      await pumpEventQueue();
      final updatedState = container
          .read(expenseDetailControllerProvider('exp-affitto'))
          .requireValue;
      expect(updatedState, isNull);
    });

    test('pausing and resuming on the same day clears pause immediately in SQLite', () async {
      final container = createContainer('exp-affitto');
      await container.read(expenseDetailControllerProvider('exp-affitto').future);
      final notifier = container.read(expenseDetailControllerProvider('exp-affitto').notifier);

      await notifier.pauseExpense();
      await pumpEventQueue();
      expect(
        container.read(expenseDetailControllerProvider('exp-affitto')).requireValue!.isPaused,
        isTrue,
      );

      await notifier.resumeExpense();
      await pumpEventQueue();

      final reloaded = await store.expenses.getExpenseById(expAffitto.id);
      expect(reloaded!.isPaused, isFalse);
      expect(reloaded.pauseIntervals, isEmpty);
      expect(reloaded.isPausedAt(fakeClock.now()), isFalse);
      expect(
        container.read(expenseDetailControllerProvider('exp-affitto')).requireValue!.isPaused,
        isFalse,
      );
    });

    test('resuming on a later day closes pause interval on previous day immediately', () async {
      final container = createContainer('exp-affitto');
      await container.read(expenseDetailControllerProvider('exp-affitto').future);
      final notifier = container.read(expenseDetailControllerProvider('exp-affitto').notifier);

      await notifier.pauseExpense();
      await pumpEventQueue();

      fakeClock.current = DateTime(2026, 6, 20);
      await notifier.resumeExpense();
      await pumpEventQueue();

      final reloaded = await store.expenses.getExpenseById(expAffitto.id);
      expect(reloaded!.isPaused, isFalse);
      expect(reloaded.pauseIntervals.single.pausedFrom, DateTime(2026, 6, 15));
      expect(reloaded.pauseIntervals.single.pausedUntil, DateTime(2026, 6, 19));
      expect(reloaded.isPausedAt(DateTime(2026, 6, 20)), isFalse);
      expect(
        container.read(expenseDetailControllerProvider('exp-affitto')).requireValue!.isPaused,
        isFalse,
      );
    });

    test(
      'terminateContract marks expense ended immediately and blocks subsequent lifecycle mutations',
      () async {
        final container = createContainer('exp-affitto');
        await container.read(expenseDetailControllerProvider('exp-affitto').future);
        final notifier = container.read(expenseDetailControllerProvider('exp-affitto').notifier);

        await notifier.pauseExpense();
        await pumpEventQueue();
        await notifier.terminateContract();
        await pumpEventQueue();

        final endedState = container
            .read(expenseDetailControllerProvider('exp-affitto'))
            .requireValue!;
        expect(endedState.isEnded, isTrue);
        expect(endedState.isPaused, isFalse);
        expect(endedState.endDate, DateTime(2026, 6, 14));

        // Guard: lifecycle actions on an already-ended expense must be no-ops.
        fakeClock.current = DateTime(2026, 7);
        await notifier.pauseExpense();
        await notifier.resumeExpense();
        await notifier.togglePause();
        await notifier.terminateContract();
        await pumpEventQueue();

        final reloaded = await store.expenses.getExpenseById(expAffitto.id);
        expect(reloaded!.endDate, DateTime(2026, 6, 14));
        expect(reloaded.isPaused, isFalse);
        expect(reloaded.pauseIntervals, isEmpty);
      },
    );

    test(
      'terminateContract succeeds in SQLite for future-scheduled expenses without phantom charges',
      () async {
        final futureExpense = Expense(
          id: const ExpenseId.fromTrusted('exp-future'),
          title: 'Nuovo Abbonamento',
          amount: const Money.fromCents(1999),
          recurrence: Monthly(14),
          categoryIds: [catCasa.id],
          startDate: DateTime(2026, 7),
        );
        await store.expenses.saveExpense(futureExpense);

        final container = createContainer('exp-future');
        await container.read(expenseDetailControllerProvider('exp-future').future);

        await container
            .read(expenseDetailControllerProvider('exp-future').notifier)
            .terminateContract();
        await pumpEventQueue();

        final reloaded = await store.expenses.getExpenseById(futureExpense.id);
        expect(reloaded, isNotNull);
        expect(reloaded!.isEndedAt(fakeClock.now()), isTrue);
        expect(reloaded.endDate!.isBefore(reloaded.startDate), isFalse);
        expect(reloaded.totalInstallments, 0);
        expect(
          container.read(expenseDetailControllerProvider('exp-future')).requireValue!.isEnded,
          isTrue,
        );
      },
    );
  });
}
