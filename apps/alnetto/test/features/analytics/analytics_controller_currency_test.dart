import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/analytics/application/analytics_controller.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AnalyticsController Multi-Currency Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      await store.categories.saveCategory(catCasa);
    });

    tearDown(() async {
      await store.close();
    });

    test('projects cashflow in non-EUR expense currency when baseIncome is null', () async {
      final usdExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-usd-1'),
        title: 'Cloud VM',
        amount: const Money.fromCents(4500, Currency.usd),
        recurrence: Monthly(10),
        categoryIds: [catCasa.id],
        startDate: DateTime(2026),
      );
      await store.expenses.saveExpense(usdExpense);

      final container = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(fakeClock),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(analyticsControllerProvider, (_, _) {});
      addTearDown(sub.close);

      final state = await container.read(analyticsControllerProvider.future);
      expect(state.totalMonthly, equals(const Money.fromCents(4500, Currency.usd)));
      expect(state.cashflowProjection.first.actualOutflow.currency, equals(Currency.usd));
      expect(
        state.cashflowProjection.first.actualOutflow,
        equals(const Money.fromCents(4500, Currency.usd)),
      );
    });
  });
}
