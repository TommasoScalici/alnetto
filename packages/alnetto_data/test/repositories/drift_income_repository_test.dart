import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/repositories/drift_income_repository.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:alnetto_domain/testing.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('DriftIncomeRepository Contract Tests', () {
    late db.AppDatabase database;

    setUp(() {
      database = db.AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await database.close();
    });

    testIncomeRepositoryContract(
      createRepository: ({initialBaseIncome, initialOverrides = const [], clock}) async {
        final contractDb = db.AppDatabase(NativeDatabase.memory());
        final repo = DriftIncomeRepository(contractDb, clock: clock ?? const SystemClock());

        if (initialBaseIncome != null) {
          await repo.setBaseIncome(initialBaseIncome);
        }
        for (final override in initialOverrides) {
          await repo.setOverride(override);
        }

        return repo;
      },
      tearDownRepository: (repo) async {},
    );
  });

  group('DriftIncomeRepository specific tests', () {
    late db.AppDatabase database;
    late DriftIncomeRepository repository;
    final clock = FakeClock(DateTime.utc(2026, 11, 1, 10));

    setUp(() {
      database = db.AppDatabase(NativeDatabase.memory());
      repository = DriftIncomeRepository(database, clock: clock);
    });

    tearDown(() async {
      await database.close();
    });

    test('updates existing profile when setting base income', () async {
      final initialProfile = db.UserProfilesCompanion.insert(
        id: 'user-main',
        displayName: const Value('Mario'),
        createdAt: '2026-10-01T00:00:00.000Z',
        updatedAt: '2026-10-01T00:00:00.000Z',
      );
      await database.into(database.userProfiles).insert(initialProfile);

      const income = Money.fromCents(260000);
      await repository.setBaseIncome(income);

      final row = await database.select(database.userProfiles).getSingle();
      expect(row.displayName, equals('Mario'));
      expect(row.baseMonthlyIncomeMinorUnits, equals(260000));
    });

    test('preserves createdAt and updates updatedAt on override update', () async {
      final initialOverride = MonthlyIncomeOverride(
        id: const IncomeOverrideId.fromTrusted('ovr-1'),
        yearMonth: YearMonth(2026, 12),
        amount: const Money.fromCents(300000),
        notes: 'Initial',
        createdAt: DateTime.utc(2026, 12, 1, 9),
        updatedAt: DateTime.utc(2026, 12, 1, 9),
      );
      await repository.setOverride(initialOverride);

      final updateTime = DateTime.utc(2026, 12, 5, 14);
      final updateRepo = DriftIncomeRepository(database, clock: FakeClock(updateTime));

      final updatedOverride = initialOverride.copyWith(
        amount: const Money.fromCents(350000),
        notes: 'Updated bonus',
      );
      await updateRepo.setOverride(updatedOverride);

      final row = await database.select(database.monthlyIncomeOverrides).getSingle();
      expect(row.amountMinorUnits, equals(350000));
      expect(row.notes, equals('Updated bonus'));
      expect(DateTime.parse(row.createdAt), equals(initialOverride.createdAt));
      expect(DateTime.parse(row.updatedAt), equals(updateTime));
    });

    test(
      'preserves non-EUR currency on setBaseIncome, getBaseIncome and watchBaseIncome',
      () async {
        const usdSalary = Money.fromCents(450000, Currency.usd);
        await repository.setBaseIncome(usdSalary);

        expect(await repository.getBaseIncome(), equals(usdSalary));
        expect(await repository.watchBaseIncome().first, equals(usdSalary));

        const chfSalary = Money.fromCents(520000, Currency.chf);
        await repository.setBaseIncome(chfSalary);
        expect(await repository.getBaseIncome(), equals(chfSalary));
      },
    );

    test(
      'watchOverrides deduplicates identical lists and watchMonthlyIncome re-subscribes cleanly',
      () async {
        const ym = YearMonth.fromTrusted(2026, 12);
        final now = DateTime.utc(2026, 12, 1, 10);
        await repository.setOverride(
          MonthlyIncomeOverride(
            id: const IncomeOverrideId.fromTrusted('ovr-1'),
            yearMonth: ym,
            amount: const Money.fromCents(300000),
            createdAt: now,
            updatedAt: now,
          ),
        );

        final emissions = <List<MonthlyIncomeOverride>>[];
        final sub = repository.watchOverrides().listen(emissions.add);
        await Future<void>.delayed(const Duration(milliseconds: 30));
        // Unrelated table write should not cause duplicate list emission.
        await repository.setBaseIncome(const Money.fromCents(200000));
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(emissions, hasLength(1));
        await sub.cancel();

        final incomeStream = repository.watchMonthlyIncome(ym);
        expect((await incomeStream.first).effectiveIncome, equals(const Money.fromCents(300000)));
        await repository.deleteOverride(ym);
        expect((await incomeStream.first).effectiveIncome, equals(const Money.fromCents(200000)));
      },
    );
  });
}
