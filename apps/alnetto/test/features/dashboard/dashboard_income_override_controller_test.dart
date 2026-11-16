import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DashboardController Income Override Integration Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 10));
      store = AlNettoDataStore.inMemory(clock: fakeClock);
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

    test('sets new override when amount differs from base income', () async {
      await store.incomes.setBaseIncome(const Money.fromCents(200000));
      final container = createContainer();
      final controller = container.read(dashboardControllerProvider.notifier);

      await controller.setIncomeOverride(const Money.fromCents(250000), notes: 'Bonus');

      final ym = YearMonth.fromDateTime(fakeClock.now());
      final saved = await store.incomes.getOverride(ym);
      expect(saved, isNotNull);
      expect(saved?.amount, equals(const Money.fromCents(250000)));
      expect(saved?.notes, equals('Bonus'));
    });

    test(
      'deletes existing override when setIncomeOverride amount equals base income with no notes',
      () async {
        final ym = YearMonth.fromDateTime(fakeClock.now());
        await store.incomes.setBaseIncome(const Money.fromCents(200000));
        await store.incomes.setOverride(
          MonthlyIncomeOverride(
            id: const IncomeOverrideId.fromTrusted('ovr-initial'),
            yearMonth: ym,
            amount: const Money.fromCents(250000),
            createdAt: fakeClock.now(),
            updatedAt: fakeClock.now(),
          ),
        );

        final container = createContainer();
        final controller = container.read(dashboardControllerProvider.notifier);

        // Save amount equal to base income without notes
        await controller.setIncomeOverride(const Money.fromCents(200000));

        final result = await store.incomes.getOverride(ym);
        expect(result, isNull);
      },
    );

    test('deleteIncomeOverride removes override for current month', () async {
      final ym = YearMonth.fromDateTime(fakeClock.now());
      await store.incomes.setOverride(
        MonthlyIncomeOverride(
          id: const IncomeOverrideId.fromTrusted('ovr-to-delete'),
          yearMonth: ym,
          amount: const Money.fromCents(300000),
          createdAt: fakeClock.now(),
          updatedAt: fakeClock.now(),
        ),
      );

      final container = createContainer();
      final controller = container.read(dashboardControllerProvider.notifier);

      await controller.deleteIncomeOverride();

      final result = await store.incomes.getOverride(ym);
      expect(result, isNull);
    });
  });
}
