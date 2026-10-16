import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/repositories/drift_budget_repository.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:alnetto_domain/testing.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('DriftBudgetRepository', () {
    late db.AppDatabase database;
    late DriftBudgetRepository repository;

    setUp(() {
      database = db.AppDatabase(NativeDatabase.memory());
      repository = DriftBudgetRepository(database);
    });

    tearDown(() async {
      await database.close();
    });

    testBudgetRepositoryContract(
      createRepository: ({initialBudget, initialBudgets, clock}) async {
        final contractDb = db.AppDatabase(NativeDatabase.memory());
        final repo = DriftBudgetRepository(contractDb, clock: clock ?? const SystemClock());

        if (initialBudget != null) {
          await repo.setBudget(initialBudget);
        }
        if (initialBudgets != null) {
          for (final b in initialBudgets) {
            await repo.setBudget(b);
          }
        }

        return repo;
      },
      tearDownRepository: (repo) async {
        // Contract tests tearDown
      },
    );

    test('preserves createdAt and updates updatedAt on budget update', () async {
      final initialClock = FakeClock(DateTime.utc(2026, 1, 1, 10));
      final updateClock = FakeClock(DateTime.utc(2026, 1, 2, 15));

      final clockRepo = DriftBudgetRepository(database, clock: initialClock);
      final budget = Budget(
        id: const BudgetId.fromTrusted('bgt-timestamps'),
        monthlyLimit: const Money.fromCents(100000),
        effectiveFrom: DateTime(2026),
      );

      await clockRepo.setBudget(budget);

      final rowInitial = await (database.select(
        database.budgets,
      )..where((tbl) => tbl.id.equals(budget.id.value))).getSingle();

      expect(rowInitial.createdAt, '2026-01-01T10:00:00.000Z');
      expect(rowInitial.updatedAt, '2026-01-01T10:00:00.000Z');

      // Update with later clock
      final updatingRepo = DriftBudgetRepository(database, clock: updateClock);
      final updatedBudget = budget.copyWith(monthlyLimit: const Money.fromCents(120000));
      await updatingRepo.setBudget(updatedBudget);

      final rowUpdated = await (database.select(
        database.budgets,
      )..where((tbl) => tbl.id.equals(budget.id.value))).getSingle();

      expect(rowUpdated.monthlyLimitMinorUnits, 120000);
      expect(rowUpdated.createdAt, '2026-01-01T10:00:00.000Z');
      expect(rowUpdated.updatedAt, '2026-01-02T15:00:00.000Z');
    });

    test('deleteBudget is idempotent when budget does not exist', () async {
      await expectLater(
        repository.deleteBudget(const BudgetId.fromTrusted('non-existent')),
        completes,
      );
    });
  });
}
