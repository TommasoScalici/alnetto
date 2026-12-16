import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('DriftSyncMetadataRepository integration tests', () {
    late FakeClock clock;
    late AlNettoDataStore store;

    setUp(() {
      clock = FakeClock(DateTime.utc(2026, 11, 10, 8));
      store = AlNettoDataStore.inMemory(clock: clock);
    });

    tearDown(() async {
      await store.close();
    });

    test('queries and updates timestamps across expenses, categories, and overrides', () async {
      final category = Category(
        id: const CategoryId.fromTrusted('cat-custom'),
        name: 'Custom Tag',
        iconKey: 'tag',
        colorKey: 'indigo',
      );
      await store.categories.saveCategory(category);

      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-1'),
        title: 'Fiber Internet',
        amount: const Money.fromCents(2990),
        recurrence: Monthly(1),
        categoryIds: [category.id],
        startDate: DateTime.utc(2026, 11),
      );
      await store.expenses.saveExpense(expense);

      final override = MonthlyIncomeOverride(
        id: const IncomeOverrideId.fromTrusted('ovr-1'),
        yearMonth: YearMonth(2026, 12),
        amount: const Money.fromCents(350000),
        createdAt: clock.now(),
        updatedAt: clock.now(),
      );
      await store.incomes.setOverride(override);

      final customCreated = DateTime.utc(2026, 10, 1, 9);
      final customUpdated = DateTime.utc(2026, 11, 5, 14);
      final expectedTs = EntityTimestamps(createdAt: customCreated, updatedAt: customUpdated);

      await store.syncMetadata.updateEntityTimestamps(
        entityType: SyncEntityType.expense,
        entityId: 'exp-1',
        timestamps: expectedTs,
      );
      await store.syncMetadata.updateEntityTimestamps(
        entityType: SyncEntityType.category,
        entityId: 'cat-custom',
        timestamps: expectedTs,
      );
      await store.syncMetadata.updateEntityTimestamps(
        entityType: SyncEntityType.incomeOverride,
        entityId: '2026-12',
        timestamps: expectedTs,
      );

      expect(
        await store.syncMetadata.getTimestamps(SyncEntityType.expense),
        equals({'exp-1': expectedTs}),
      );
      expect(
        await store.syncMetadata.getTimestamps(SyncEntityType.category),
        equals({'cat-custom': expectedTs}),
      );
      expect(
        await store.syncMetadata.getTimestamps(SyncEntityType.incomeOverride),
        equals({'2026-12': expectedTs}),
      );
    });

    test('records tombstones on real deletions and clears them on re-save', () async {
      final category = Category(
        id: const CategoryId.fromTrusted('cat-custom'),
        name: 'Custom Tag',
        iconKey: 'tag',
        colorKey: 'indigo',
      );
      await store.categories.saveCategory(category);

      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-1'),
        title: 'Gym',
        amount: const Money.fromCents(4900),
        recurrence: Monthly(5),
        categoryIds: [category.id],
        startDate: DateTime.utc(2026, 11),
      );
      await store.expenses.saveExpense(expense);

      // Deleting non-existent IDs must not create tombstones.
      await store.expenses.deleteExpense(const ExpenseId.fromTrusted('exp-missing'));
      expect(await store.syncMetadata.getTombstones(), isEmpty);

      // Deleting existing entities records tombstones.
      await store.expenses.deleteExpense(expense.id);
      await store.categories.deleteCategory(category.id);

      final tombstones = await store.syncMetadata.getTombstones();
      expect(tombstones, hasLength(2));

      // Re-saving removes the stale tombstone.
      await store.categories.saveCategory(category);
      final remaining = await store.syncMetadata.getTombstones();
      expect(remaining, hasLength(1));
      expect(remaining.first.entityType, equals(SyncEntityType.expense));

      // Prune and clear work deterministically.
      await store.syncMetadata.pruneTombstonesOlderThan(DateTime.utc(2026, 11, 11));
      expect(await store.syncMetadata.getTombstones(), isEmpty);
    });
  });
}
