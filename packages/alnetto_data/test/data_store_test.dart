import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  group('AlNettoDataStore', () {
    test('inMemory factory initializes all domain repositories', () async {
      final store = AlNettoDataStore.inMemory();

      expect(store.categories, isA<CategoryRepository>());
      expect(store.budgets, isA<BudgetRepository>());
      expect(store.expenses, isA<ExpenseRepository>());
      expect(store.userProfiles, isA<UserProfileRepository>());

      // Test basic operations across exposed repositories
      expect(await store.categories.getCategories(), isEmpty);
      expect(await store.budgets.getCurrentBudget(), isNull);
      expect(await store.expenses.getExpenses(), isEmpty);
      expect(await store.userProfiles.getProfile(), isNull);

      final category = Category(
        id: const CategoryId.fromTrusted('cat-store-test'),
        name: 'Store Test Category',
        iconKey: 'cart',
        colorKey: 'primary',
      );
      await store.categories.saveCategory(category);
      expect(await store.categories.getCategoryById(category.id), equals(category));

      await store.close();
    });

    test('fromExecutor factory initializes data store with custom executor and clock', () async {
      final executor = NativeDatabase.memory();
      final clock = FakeClock(DateTime(2026, 5, 10));
      final store = AlNettoDataStore.fromExecutor(executor, clock: clock);

      final budget = Budget(
        id: const BudgetId.fromTrusted('bgt-store-test'),
        monthlyLimit: const Money.fromCents(150000),
        effectiveFrom: DateTime(2026, 5),
      );
      await store.budgets.setBudget(budget);
      expect(await store.budgets.getCurrentBudget(), equals(budget));

      // Advance clock past effectiveTo (when set) or verify clock injection
      clock.current = DateTime(2026, 4);
      expect(await store.budgets.getCurrentBudget(), isNull);

      await store.close();
    });
  });
}
