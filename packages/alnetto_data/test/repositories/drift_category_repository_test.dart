import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/repositories/drift_category_repository.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:alnetto_domain/testing.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('DriftCategoryRepository', () {
    late db.AppDatabase database;
    late DriftCategoryRepository repository;

    setUp(() {
      database = db.AppDatabase(NativeDatabase.memory());
      repository = DriftCategoryRepository(database);
    });

    tearDown(() async {
      await database.close();
    });

    testCategoryRepositoryContract(
      createRepository: ({initialCategories, expensesProvider}) async {
        final contractDb = db.AppDatabase(NativeDatabase.memory());
        final repo = DriftCategoryRepository(contractDb);

        if (initialCategories != null) {
          for (final cat in initialCategories) {
            await repo.saveCategory(cat);
          }
        }

        if (expensesProvider != null) {
          // Pre-seed any referenced expenses to trigger RESTRICT checks
          final expenses = expensesProvider();
          for (final exp in expenses) {
            final now = DateTime.now();
            final companion = db.ExpensesCompanion.insert(
              id: exp.id.value,
              title: exp.title,
              amountMinorUnits: exp.amount.minorUnits,
              currencyCode: Value(exp.amount.currency.code),
              recurrenceKind: 'monthly',
              startDate: '2026-01-01',
              createdAt: now.toIso8601String(),
              updatedAt: now.toIso8601String(),
            );
            await contractDb.into(contractDb.expenses).insert(companion);

            for (var i = 0; i < exp.categoryIds.length; i++) {
              await contractDb
                  .into(contractDb.expenseCategories)
                  .insert(
                    db.ExpenseCategoriesCompanion.insert(
                      expenseId: exp.id.value,
                      categoryId: exp.categoryIds[i].value,
                      orderIndex: i,
                    ),
                  );
            }
          }
        }

        return repo;
      },
      tearDownRepository: (repo) async {
        // Contract tests tearDown
      },
    );

    test('preserves createdAt and updates updatedAt on update', () async {
      final initialClock = FakeClock(DateTime.utc(2026, 1, 1, 10));
      final updateClock = FakeClock(DateTime.utc(2026, 1, 2, 15));

      final clockRepo = DriftCategoryRepository(database, clock: initialClock);
      final category = Category(
        id: const CategoryId.fromTrusted('cat-timestamps'),
        name: 'Initial Name',
        iconKey: 'star',
        colorKey: 'gold',
      );

      await clockRepo.saveCategory(category);

      final rowInitial = await (database.select(
        database.categories,
      )..where((tbl) => tbl.id.equals(category.id.value))).getSingle();

      expect(rowInitial.createdAt, '2026-01-01T10:00:00.000Z');
      expect(rowInitial.updatedAt, '2026-01-01T10:00:00.000Z');

      // Update with later clock
      final updatingRepo = DriftCategoryRepository(database, clock: updateClock);
      final updatedCategory = category.copyWith(name: 'Updated Name');
      await updatingRepo.saveCategory(updatedCategory);

      final rowUpdated = await (database.select(
        database.categories,
      )..where((tbl) => tbl.id.equals(category.id.value))).getSingle();

      expect(rowUpdated.name, 'Updated Name');
      expect(rowUpdated.createdAt, '2026-01-01T10:00:00.000Z');
      expect(rowUpdated.updatedAt, '2026-01-02T15:00:00.000Z');
    });

    test('deleteCategory is idempotent when category does not exist', () async {
      await expectLater(
        repository.deleteCategory(const CategoryId.fromTrusted('non-existent')),
        completes,
      );
    });
  });
}
