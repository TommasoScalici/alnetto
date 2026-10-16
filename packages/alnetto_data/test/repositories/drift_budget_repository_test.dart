import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/repositories/drift_budget_repository.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:alnetto_domain/testing.dart';
import 'package:drift/drift.dart' hide isNull;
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

    test('returns null when budget effectiveFrom is in the future', () async {
      final clock = FakeClock(DateTime(2026));
      final repo = DriftBudgetRepository(database, clock: clock);
      final futureBudget = Budget(
        id: const BudgetId.fromTrusted('bgt-future'),
        monthlyLimit: const Money.fromCents(200000),
        effectiveFrom: DateTime(2026, 2),
      );

      await repo.setBudget(futureBudget);
      expect(await repo.getCurrentBudget(), isNull);
    });

    test('returns null when budget effectiveTo has already passed', () async {
      final clock = FakeClock(DateTime(2026, 3));
      final repo = DriftBudgetRepository(database, clock: clock);
      final expiredBudget = Budget(
        id: const BudgetId.fromTrusted('bgt-expired'),
        monthlyLimit: const Money.fromCents(200000),
        effectiveFrom: DateTime(2026),
        effectiveTo: DateTime(2026, 2, 28),
      );

      await repo.setBudget(expiredBudget);
      expect(await repo.getCurrentBudget(), isNull);
    });

    test(
      'selects active budget with most recent effectiveFrom among overlapping budgets',
      () async {
        final clock = FakeClock(DateTime(2026, 6, 15));
        final repo = DriftBudgetRepository(database, clock: clock);

        final olderBudget = Budget(
          id: const BudgetId.fromTrusted('bgt-older'),
          monthlyLimit: const Money.fromCents(200000),
          effectiveFrom: DateTime(2026),
        );
        final newerBudget = Budget(
          id: const BudgetId.fromTrusted('bgt-newer'),
          monthlyLimit: const Money.fromCents(250000),
          effectiveFrom: DateTime(2026, 6),
        );

        await repo.setBudget(olderBudget);
        await repo.setBudget(newerBudget);

        final current = await repo.getCurrentBudget();
        expect(current?.id, equals(newerBudget.id));
        expect(current?.monthlyLimit, equals(const Money.fromCents(250000)));
      },
    );

    test('breaks ties deterministically by id when effectiveFrom is identical', () async {
      final clock = FakeClock(DateTime(2026, 6, 15));
      final repo = DriftBudgetRepository(database, clock: clock);

      final budgetA = Budget(
        id: const BudgetId.fromTrusted('bgt-a'),
        monthlyLimit: const Money.fromCents(200000),
        effectiveFrom: DateTime(2026, 6),
      );
      final budgetB = Budget(
        id: const BudgetId.fromTrusted('bgt-b'),
        monthlyLimit: const Money.fromCents(250000),
        effectiveFrom: DateTime(2026, 6),
      );

      await repo.setBudget(budgetA);
      await repo.setBudget(budgetB);

      final current = await repo.getCurrentBudget();
      // 'bgt-b'.compareTo('bgt-a') > 0 so bgt-b is chosen
      expect(current?.id, equals(budgetB.id));
    });

    test('reacts correctly when time advances across budget boundaries', () async {
      final clock = FakeClock(DateTime(2026, 1, 15));
      final repo = DriftBudgetRepository(database, clock: clock);

      final scheduledBudget = Budget(
        id: const BudgetId.fromTrusted('bgt-scheduled'),
        monthlyLimit: const Money.fromCents(180000),
        effectiveFrom: DateTime(2026, 2),
        effectiveTo: DateTime(2026, 2, 28),
      );
      await repo.setBudget(scheduledBudget);

      // Before start date
      expect(await repo.getCurrentBudget(), isNull);

      // Advance into active period
      clock.current = DateTime(2026, 2, 15);
      expect(await repo.getCurrentBudget(), equals(scheduledBudget));

      // Advance past end date
      clock.current = DateTime(2026, 3);
      expect(await repo.getCurrentBudget(), isNull);
    });
  });
}
