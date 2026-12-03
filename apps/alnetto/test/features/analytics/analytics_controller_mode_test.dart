import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/analytics/application/analytics_controller.dart';
import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AnalyticsController.setMode', () {
    test('resets selectedCategoryId when switching breakdown modes', () async {
      final clock = FakeClock(DateTime(2026, 6, 15));
      final store = AlNettoDataStore.inMemory(clock: clock);
      addTearDown(store.close);

      final primary = Category(
        id: const CategoryId.fromTrusted('cat-housing'),
        name: 'Housing',
        iconKey: 'home',
        colorKey: 'primary',
      );
      await store.categories.saveCategory(primary);
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-mode-reset'),
          title: 'Fiber Internet',
          amount: const Money.fromCents(3500),
          recurrence: Monthly(10),
          categoryIds: [primary.id],
          startDate: DateTime(2026, 1, 10),
        ),
      );

      final container = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(clock),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(analyticsControllerProvider, (_, _) {});
      addTearDown(sub.close);

      final initialState = await container.read(analyticsControllerProvider.future);
      expect(initialState.mode, AnalyticsBreakdownMode.primaryOnly);

      final notifier = container.read(analyticsControllerProvider.notifier)
        ..setMode(AnalyticsBreakdownMode.allTags)
        ..selectCategory(primary.id);
      expect(
        container.read(analyticsControllerProvider).requireValue.selectedCategoryId,
        primary.id,
      );

      notifier.setMode(AnalyticsBreakdownMode.primaryOnly);
      final afterSwitch = container.read(analyticsControllerProvider).requireValue;
      expect(afterSwitch.mode, AnalyticsBreakdownMode.primaryOnly);
      expect(afterSwitch.selectedCategoryId, isNull);
    });
  });
}
