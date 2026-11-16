import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  group('AlNettoDataStore', () {
    test('inMemory factory initializes all domain repositories', () async {
      final store = AlNettoDataStore.inMemory();

      expect(store.categories, isA<CategoryRepository>());
      expect(store.expenses, isA<ExpenseRepository>());
      expect(store.incomes, isA<IncomeRepository>());
      expect(store.userProfiles, isA<UserProfileRepository>());

      // Test basic operations across exposed repositories
      expect(await store.categories.getCategories(), isEmpty);
      expect(await store.incomes.getBaseIncome(), isNull);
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

      const baseIncome = Money.fromCents(250000);
      await store.incomes.setBaseIncome(baseIncome);
      expect(await store.incomes.getBaseIncome(), equals(baseIncome));

      final override = MonthlyIncomeOverride(
        id: const IncomeOverrideId.fromTrusted('ovr-store-test'),
        yearMonth: YearMonth(2026, 5),
        amount: const Money.fromCents(300000),
        createdAt: DateTime(2026, 5),
        updatedAt: DateTime(2026, 5),
      );
      await store.incomes.setOverride(override);
      final monthly = await store.incomes.getMonthlyIncome(YearMonth(2026, 5));
      expect(monthly.effectiveIncome, equals(const Money.fromCents(300000)));

      await store.close();
    });

    test('runInTransaction commits on success and rolls back all mutations on error', () async {
      final store = AlNettoDataStore.inMemory();
      addTearDown(store.close);

      final initialCategory = Category(
        id: const CategoryId.fromTrusted('cat-initial'),
        name: 'Initial',
        iconKey: 'home',
        colorKey: 'emerald',
      );
      await store.categories.saveCategory(initialCategory);

      await expectLater(
        store.runInTransaction(() async {
          await store.categories.deleteCategory(initialCategory.id);
          await store.categories.saveCategory(
            Category(
              id: const CategoryId.fromTrusted('cat-temp'),
              name: 'Temp',
              iconKey: 'cart',
              colorKey: 'indigo',
            ),
          );
          throw StateError('Simulated failure mid-transaction');
        }),
        throwsStateError,
      );

      final categoriesAfterFailure = await store.categories.getCategories();
      expect(categoriesAfterFailure, equals([initialCategory]));
    });
  });
}
