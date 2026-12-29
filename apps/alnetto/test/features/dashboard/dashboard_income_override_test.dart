import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DashboardController Income & SafeToSpend Integration Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );

    final expense = Expense(
      id: const ExpenseId.fromTrusted('exp-1'),
      title: 'Affitto',
      amount: const Money.fromCents(65000), // 650 EUR
      recurrence: Monthly(5),
      categoryIds: [catCasa.id],
      startDate: DateTime(2026),
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 11, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      await store.categories.saveCategory(catCasa);
      await store.expenses.saveExpense(expense);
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
      final sub = container.listen(dashboardControllerProvider, (_, _) {});
      addTearDown(sub.close);
      addTearDown(container.dispose);
      return container;
    }

    Future<DashboardState> waitForState(
      ProviderContainer container,
      bool Function(DashboardState state) predicate, {
      Duration timeout = const Duration(seconds: 3),
    }) {
      final current = container.read(dashboardControllerProvider).value;
      if (current != null && predicate(current)) {
        return Future.syncValue(current);
      }
      final completer = Completer<DashboardState>();
      ProviderSubscription<AsyncValue<DashboardState>>? sub;
      sub = container.listen<AsyncValue<DashboardState>>(dashboardControllerProvider, (_, next) {
        if (next.hasValue && predicate(next.requireValue)) {
          if (!completer.isCompleted) {
            completer.complete(next.requireValue);
          }
          sub?.close();
        }
      }, fireImmediately: true);
      return completer.future.timeout(timeout);
    }

    test('setting base income evaluates SafeToSpend and ComfortableMargin', () async {
      final container = createContainer();
      final controller = container.read(dashboardControllerProvider.notifier);

      // Wait for initial ready state
      await container.read(dashboardControllerProvider.future);

      final nextState = waitForState(
        container,
        (s) => s.effectiveIncome == const Money.fromCents(240000),
      );
      await controller.setBaseIncome(const Money.fromCents(240000)); // 2.400 EUR

      final state = await nextState;
      expect(state.effectiveIncome, equals(const Money.fromCents(240000)));
      expect(state.totalMonthlyExpenses, equals(const Money.fromCents(65000)));
      expect(state.safeToSpend, equals(const Money.fromCents(175000)));
      expect(state.safeToSpendStatus, isA<ComfortableMargin>());
      expect(state.isIncomeOverridden, isFalse);
    });

    test('setting income override takes precedence over base income', () async {
      final container = createContainer();
      final controller = container.read(dashboardControllerProvider.notifier);

      // Wait for initial ready state
      await container.read(dashboardControllerProvider.future);

      // Base income: 2.400 EUR
      var next = waitForState(container, (s) => s.effectiveIncome == const Money.fromCents(240000));
      await controller.setBaseIncome(const Money.fromCents(240000));
      await next;

      // Quick override for November: 3.500 EUR (e.g. bonus)
      next = waitForState(container, (s) => s.effectiveIncome == const Money.fromCents(350000));
      await controller.setIncomeOverride(
        const Money.fromCents(350000),
        notes: 'Bonus straordinario',
      );

      final state = await next;
      expect(state.effectiveIncome, equals(const Money.fromCents(350000)));
      expect(state.safeToSpend, equals(const Money.fromCents(285000))); // 3500 - 650
      expect(state.isIncomeOverridden, isTrue);
      expect(state.monthlyIncome?.incomeOverride?.notes, equals('Bonus straordinario'));

      // Delete override reverts to base income
      next = waitForState(
        container,
        (s) => s.effectiveIncome == const Money.fromCents(240000) && !s.isIncomeOverridden,
      );
      await controller.deleteIncomeOverride();
      final revertedState = await next;
      expect(revertedState.effectiveIncome, equals(const Money.fromCents(240000)));
      expect(revertedState.safeToSpend, equals(const Money.fromCents(175000)));
      expect(revertedState.isIncomeOverridden, isFalse);
    });

    test('updating existing income override reuses its ID and preserves createdAt', () async {
      final container = createContainer();
      final controller = container.read(dashboardControllerProvider.notifier);

      await container.read(dashboardControllerProvider.future);

      var next = waitForState(container, (s) => s.effectiveIncome == const Money.fromCents(300000));
      await controller.setIncomeOverride(const Money.fromCents(300000), notes: 'Primo inserimento');
      var state = await next;
      final originalId = state.monthlyIncome!.incomeOverride!.id;
      final originalCreatedAt = state.monthlyIncome!.incomeOverride!.createdAt;

      // Update the override with a different amount
      fakeClock.advance(const Duration(hours: 2));
      next = waitForState(container, (s) => s.effectiveIncome == const Money.fromCents(320000));
      await controller.setIncomeOverride(
        const Money.fromCents(320000),
        notes: 'Correzione importo',
      );
      state = await next;

      final updatedOverride = state.monthlyIncome!.incomeOverride!;
      expect(updatedOverride.id, equals(originalId));
      expect(updatedOverride.createdAt, equals(originalCreatedAt));
      expect(updatedOverride.amount, equals(const Money.fromCents(320000)));
      expect(updatedOverride.notes, equals('Correzione importo'));
      expect(updatedOverride.updatedAt.isAfter(originalCreatedAt), isTrue);
    });

    test(
      'setting income override to zero evaluates Deficit rather than unconfigured income',
      () async {
        final container = createContainer();
        final controller = container.read(dashboardControllerProvider.notifier);

        await container.read(dashboardControllerProvider.future);

        var next = waitForState(
          container,
          (s) => s.effectiveIncome == const Money.fromCents(240000),
        );
        await controller.setBaseIncome(const Money.fromCents(240000));
        await next;

        next = waitForState(container, (s) => s.isIncomeOverridden && s.effectiveIncome.isZero);
        await controller.setIncomeOverride(const Money.zero(), notes: 'Mese senza entrate');
        final state = await next;

        expect(state.hasIncome, isTrue);
        expect(state.isIncomeOverridden, isTrue);
        expect(state.effectiveIncome, equals(const Money.zero()));
        expect(state.safeToSpend, equals(const Money.fromCents(-65000)));
        expect(state.safeToSpendStatus, isA<Deficit>());
        expect(state.incomeCommittedRatio, equals(2.0));
      },
    );
  });
}
