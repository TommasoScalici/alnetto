import 'package:alnetto_data/src/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  group('AppDatabase schema and constraints integration tests', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('enforces PRAGMA foreign_keys = ON', () async {
      final pragma = await db.customSelect('PRAGMA foreign_keys;').getSingle();
      expect(pragma.data['foreign_keys'], 1);
    });

    test(
      'categories table persists valid rows and enforces CHECK(length(trim(name)) > 0)',
      () async {
        await db
            .into(db.categories)
            .insert(
              CategoriesCompanion.insert(
                id: 'cat-1',
                name: 'Groceries',
                iconKey: 'cart',
                colorKey: 'green',
                createdAt: '2026-10-15T12:00:00.000Z',
                updatedAt: '2026-10-15T12:00:00.000Z',
              ),
            );

        final row = await (db.select(
          db.categories,
        )..where((tbl) => tbl.id.equals('cat-1'))).getSingle();
        expect(row.name, 'Groceries');

        expect(
          () => db
              .into(db.categories)
              .insert(
                CategoriesCompanion.insert(
                  id: 'cat-2',
                  name: '   ',
                  iconKey: 'cart',
                  colorKey: 'green',
                  createdAt: '2026-10-15T12:00:00.000Z',
                  updatedAt: '2026-10-15T12:00:00.000Z',
                ),
              ),
          throwsA(isA<SqliteException>()),
        );
      },
    );

    test('expenses table enforces amount >= 0 and end_date >= start_date', () async {
      // Valid insert
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              id: 'exp-1',
              title: 'Supermarket',
              amountMinorUnits: 4500,
              recurrenceKind: 'monthly',
              recurrenceDayOfMonth: const Value(15),
              startDate: '2026-10-01',
              endDate: const Value('2026-10-31'),
              createdAt: '2026-10-15T12:00:00.000Z',
              updatedAt: '2026-10-15T12:00:00.000Z',
            ),
          );

      // Negative amount
      expect(
        () => db
            .into(db.expenses)
            .insert(
              ExpensesCompanion.insert(
                id: 'exp-2',
                title: 'Invalid Amount',
                amountMinorUnits: -100,
                recurrenceKind: 'monthly',
                startDate: '2026-10-01',
                createdAt: '2026-10-15T12:00:00.000Z',
                updatedAt: '2026-10-15T12:00:00.000Z',
              ),
            ),
        throwsA(isA<SqliteException>()),
      );

      // Invalid date range (end_date < start_date)
      expect(
        () => db
            .into(db.expenses)
            .insert(
              ExpensesCompanion.insert(
                id: 'exp-3',
                title: 'Invalid Dates',
                amountMinorUnits: 100,
                recurrenceKind: 'monthly',
                startDate: '2026-10-15',
                endDate: const Value('2026-10-10'),
                createdAt: '2026-10-15T12:00:00.000Z',
                updatedAt: '2026-10-15T12:00:00.000Z',
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test(
      'expense_categories enforces foreign keys with CASCADE on expense and RESTRICT on category',
      () async {
        await db
            .into(db.categories)
            .insert(
              CategoriesCompanion.insert(
                id: 'cat-food',
                name: 'Food',
                iconKey: 'restaurant',
                colorKey: 'orange',
                createdAt: '2026-10-15T12:00:00.000Z',
                updatedAt: '2026-10-15T12:00:00.000Z',
              ),
            );

        await db
            .into(db.expenses)
            .insert(
              ExpensesCompanion.insert(
                id: 'exp-lunch',
                title: 'Lunch',
                amountMinorUnits: 1500,
                recurrenceKind: 'weekly',
                recurrenceWeekday: const Value(3),
                startDate: '2026-10-15',
                createdAt: '2026-10-15T12:00:00.000Z',
                updatedAt: '2026-10-15T12:00:00.000Z',
              ),
            );

        // Valid bridge row
        await db
            .into(db.expenseCategories)
            .insert(
              ExpenseCategoriesCompanion.insert(
                expenseId: 'exp-lunch',
                categoryId: 'cat-food',
                orderIndex: 0,
              ),
            );

        // RESTRICT test: Deleting category in use throws SqliteException
        expect(
          () => (db.delete(db.categories)..where((tbl) => tbl.id.equals('cat-food'))).go(),
          throwsA(isA<SqliteException>()),
        );

        // CASCADE test: Deleting expense automatically cascades and removes bridge row
        await (db.delete(db.expenses)..where((tbl) => tbl.id.equals('exp-lunch'))).go();
        final bridgeRows = await (db.select(
          db.expenseCategories,
        )..where((tbl) => tbl.expenseId.equals('exp-lunch'))).get();
        expect(bridgeRows, isEmpty);

        // Now category is no longer in use, deleting it succeeds
        final deletedCats = await (db.delete(
          db.categories,
        )..where((tbl) => tbl.id.equals('cat-food'))).go();
        expect(deletedCats, 1);
      },
    );

    test('expense_categories enforces UNIQUE(expense_id, order_index)', () async {
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'cat-1',
              name: 'Cat 1',
              iconKey: 'icon1',
              colorKey: 'color1',
              createdAt: '2026-10-15T12:00:00.000Z',
              updatedAt: '2026-10-15T12:00:00.000Z',
            ),
          );
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'cat-2',
              name: 'Cat 2',
              iconKey: 'icon2',
              colorKey: 'color2',
              createdAt: '2026-10-15T12:00:00.000Z',
              updatedAt: '2026-10-15T12:00:00.000Z',
            ),
          );
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              id: 'exp-multi',
              title: 'Multi Category Expense',
              amountMinorUnits: 2000,
              recurrenceKind: 'monthly',
              startDate: '2026-10-15',
              createdAt: '2026-10-15T12:00:00.000Z',
              updatedAt: '2026-10-15T12:00:00.000Z',
            ),
          );

      await db
          .into(db.expenseCategories)
          .insert(
            ExpenseCategoriesCompanion.insert(
              expenseId: 'exp-multi',
              categoryId: 'cat-1',
              orderIndex: 0,
            ),
          );

      // Duplicate orderIndex for same expense must throw
      expect(
        () => db
            .into(db.expenseCategories)
            .insert(
              ExpenseCategoriesCompanion.insert(
                expenseId: 'exp-multi',
                categoryId: 'cat-2',
                orderIndex: 0,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('budgets table enforces limit >= 0 and effective_to >= effective_from', () async {
      await db
          .into(db.budgets)
          .insert(
            BudgetsCompanion.insert(
              id: 'budget-2026',
              monthlyLimitMinorUnits: 150000,
              effectiveFrom: '2026-01-01',
              effectiveTo: const Value('2026-12-31'),
              createdAt: '2026-10-15T12:00:00.000Z',
              updatedAt: '2026-10-15T12:00:00.000Z',
            ),
          );

      final row = await (db.select(
        db.budgets,
      )..where((tbl) => tbl.id.equals('budget-2026'))).getSingle();
      expect(row.monthlyLimitMinorUnits, 150000);

      // Negative limit
      expect(
        () => db
            .into(db.budgets)
            .insert(
              BudgetsCompanion.insert(
                id: 'budget-neg',
                monthlyLimitMinorUnits: -10,
                effectiveFrom: '2026-01-01',
                createdAt: '2026-10-15T12:00:00.000Z',
                updatedAt: '2026-10-15T12:00:00.000Z',
              ),
            ),
        throwsA(isA<SqliteException>()),
      );

      // Inverted date range
      expect(
        () => db
            .into(db.budgets)
            .insert(
              BudgetsCompanion.insert(
                id: 'budget-inv',
                monthlyLimitMinorUnits: 50000,
                effectiveFrom: '2026-05-01',
                effectiveTo: const Value('2026-04-01'),
                createdAt: '2026-10-15T12:00:00.000Z',
                updatedAt: '2026-10-15T12:00:00.000Z',
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });
  });
}
