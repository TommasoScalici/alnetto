import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/repositories/drift_category_repository.dart';
import 'package:alnetto_data/src/repositories/drift_expense_repository.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:alnetto_domain/testing.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('DriftExpenseRepository', () {
    late db.AppDatabase database;
    late DriftExpenseRepository repository;
    late DriftCategoryRepository categoryRepository;

    final defaultHousing = Category(
      id: const CategoryId.fromTrusted('cat-housing'),
      name: 'Housing',
      iconKey: 'home',
      colorKey: 'emerald',
    );

    final defaultSubs = Category(
      id: const CategoryId.fromTrusted('cat-subs'),
      name: 'Subscriptions',
      iconKey: 'subscriptions',
      colorKey: 'indigo',
    );

    setUp(() async {
      database = db.AppDatabase(NativeDatabase.memory());
      repository = DriftExpenseRepository(database);
      categoryRepository = DriftCategoryRepository(database);

      await categoryRepository.saveCategory(defaultHousing);
      await categoryRepository.saveCategory(defaultSubs);
    });

    tearDown(() async {
      await database.close();
    });

    testExpenseRepositoryContract(
      createRepository: ({initialExpenses, categoriesProvider}) async {
        final contractDb = db.AppDatabase(NativeDatabase.memory());
        final catRepo = DriftCategoryRepository(contractDb);
        final repo = DriftExpenseRepository(contractDb);

        // Seed categories: either from provider or default fixtures
        final categories = categoriesProvider?.call() ?? [defaultHousing, defaultSubs];
        for (final cat in categories) {
          await catRepo.saveCategory(cat);
        }

        if (initialExpenses != null) {
          for (final exp in initialExpenses) {
            await repo.saveExpense(exp);
          }
        }

        return repo;
      },
      tearDownRepository: (repo) async {
        // Contract tests tearDown
      },
    );

    test('preserves createdAt and updates updatedAt on expense update', () async {
      final initialClock = FakeClock(DateTime.utc(2026, 1, 1, 10));
      final updateClock = FakeClock(DateTime.utc(2026, 1, 2, 15));

      final clockRepo = DriftExpenseRepository(database, clock: initialClock);
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-timestamps'),
        title: 'Initial Title',
        amount: const Money.fromCents(5000),
        recurrence: Monthly(1),
        categoryIds: [defaultHousing.id],
        startDate: DateTime(2026),
      );

      await clockRepo.saveExpense(expense);

      final rowInitial = await (database.select(
        database.expenses,
      )..where((tbl) => tbl.id.equals(expense.id.value))).getSingle();

      expect(rowInitial.createdAt, '2026-01-01T10:00:00.000Z');
      expect(rowInitial.updatedAt, '2026-01-01T10:00:00.000Z');

      // Update with later clock
      final updatingRepo = DriftExpenseRepository(database, clock: updateClock);
      final updatedExpense = expense.copyWith(title: 'Updated Title');
      await updatingRepo.saveExpense(updatedExpense);

      final rowUpdated = await (database.select(
        database.expenses,
      )..where((tbl) => tbl.id.equals(expense.id.value))).getSingle();

      expect(rowUpdated.title, 'Updated Title');
      expect(rowUpdated.createdAt, '2026-01-01T10:00:00.000Z');
      expect(rowUpdated.updatedAt, '2026-01-02T15:00:00.000Z');
    });

    test('reordering categories updates bridge table order_index properly', () async {
      final multiCatExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-reorder'),
        title: 'Multi Cat',
        amount: const Money.fromCents(10000),
        recurrence: Monthly(1),
        categoryIds: [defaultHousing.id, defaultSubs.id],
        startDate: DateTime(2026),
      );

      await repository.saveExpense(multiCatExpense);

      var fetched = await repository.getExpenseById(multiCatExpense.id);
      expect(fetched!.primaryCategory, equals(defaultHousing.id));
      expect(fetched.categoryIds, [defaultHousing.id, defaultSubs.id]);

      // Reorder: make subscriptions primary
      final reordered = multiCatExpense.copyWith(categoryIds: [defaultSubs.id, defaultHousing.id]);
      await repository.saveExpense(reordered);

      fetched = await repository.getExpenseById(multiCatExpense.id);
      expect(fetched!.primaryCategory, equals(defaultSubs.id));
      expect(fetched.categoryIds, [defaultSubs.id, defaultHousing.id]);
    });

    test('deleting expense cascades and removes all associated bridge rows', () async {
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-cascade'),
        title: 'Cascade Test',
        amount: const Money.fromCents(2500),
        recurrence: Monthly(1),
        categoryIds: [defaultHousing.id, defaultSubs.id],
        startDate: DateTime(2026),
      );

      await repository.saveExpense(expense);

      final bridgeRowsBefore = await (database.select(
        database.expenseCategories,
      )..where((tbl) => tbl.expenseId.equals(expense.id.value))).get();
      expect(bridgeRowsBefore.length, 2);

      await repository.deleteExpense(expense.id);

      final bridgeRowsAfter = await (database.select(
        database.expenseCategories,
      )..where((tbl) => tbl.expenseId.equals(expense.id.value))).get();
      expect(bridgeRowsAfter, isEmpty);
    });

    test('deleteExpense is idempotent when expense does not exist', () async {
      await expectLater(
        repository.deleteExpense(const ExpenseId.fromTrusted('non-existent')),
        completes,
      );
    });

    test(
      'saveExpense atomicity: failure rolling back leaves no partial expense or bridge rows',
      () async {
        final invalidExpense = Expense(
          id: const ExpenseId.fromTrusted('exp-rollback-test'),
          title: 'Rollback Test',
          amount: const Money.fromCents(5000),
          recurrence: Monthly(1),
          categoryIds: [defaultHousing.id, const CategoryId.fromTrusted('non-existent-cat')],
          startDate: DateTime(2026),
        );

        await expectLater(
          () => repository.saveExpense(invalidExpense),
          throwsA(
            isA<AppFailureException>().having(
              (e) => e.failure,
              'failure',
              isA<EntityNotFoundFailure>().having((f) => f.id, 'id', 'non-existent-cat'),
            ),
          ),
        );

        // Verify no expense row was written
        final expenseRow = await (database.select(
          database.expenses,
        )..where((tbl) => tbl.id.equals(invalidExpense.id.value))).getSingleOrNull();
        expect(expenseRow, isNull);

        // Verify no bridge rows were written
        final bridgeRows = await (database.select(
          database.expenseCategories,
        )..where((tbl) => tbl.expenseId.equals(invalidExpense.id.value))).get();
        expect(bridgeRows, isEmpty);
      },
    );

    test('watchExpenses emits updated snapshot when expense is modified', () async {
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-watch-mod'),
        title: 'Initial Title',
        amount: const Money.fromCents(1500),
        recurrence: Monthly(1),
        categoryIds: [defaultHousing.id],
        startDate: DateTime(2026),
      );

      await repository.saveExpense(expense);

      final expectation = expectLater(
        repository.watchExpenses(),
        emitsInOrder([
          predicate<List<Expense>>((list) => list.any((e) => e.title == 'Initial Title')),
          predicate<List<Expense>>((list) => list.any((e) => e.title == 'Updated Title')),
        ]),
      );

      final updated = expense.copyWith(title: 'Updated Title');
      await repository.saveExpense(updated);

      await expectation;
    });

    test('persists and updates notes field correctly', () async {
      final expenseWithNotes = Expense(
        id: const ExpenseId.fromTrusted('exp-notes-test'),
        title: 'Loan with Notes',
        amount: const Money.fromCents(25000),
        recurrence: Monthly(10),
        categoryIds: [defaultHousing.id],
        startDate: DateTime(2026),
        notes: 'Initial contract details',
      );

      await repository.saveExpense(expenseWithNotes);

      final retrieved = await repository.getExpenseById(expenseWithNotes.id);
      expect(retrieved, isA<Expense>());
      expect(retrieved!.notes, equals('Initial contract details'));

      final updatedWithNewNotes = expenseWithNotes.copyWith(notes: 'Updated contract details');
      await repository.saveExpense(updatedWithNewNotes);

      final retrievedUpdated = await repository.getExpenseById(expenseWithNotes.id);
      expect(retrievedUpdated!.notes, equals('Updated contract details'));

      final updatedClearedNotes = expenseWithNotes.copyWith(notes: null);
      await repository.saveExpense(updatedClearedNotes);

      final retrievedCleared = await repository.getExpenseById(expenseWithNotes.id);
      expect(retrievedCleared!.notes, isNull);
    });
  });
}
