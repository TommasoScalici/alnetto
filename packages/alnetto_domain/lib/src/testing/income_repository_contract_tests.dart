import 'dart:async';

import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

/// Reusable contract test suite for verifying implementations of [IncomeRepository].
void testIncomeRepositoryContract({
  required FutureOr<IncomeRepository> Function({
    Money? initialBaseIncome,
    List<MonthlyIncomeOverride> initialOverrides,
    Clock? clock,
  })
  createRepository,
  FutureOr<void> Function(IncomeRepository repository)? tearDownRepository,
}) {
  group('IncomeRepository contract', () {
    late IncomeRepository repository;
    late FakeClock fakeClock;

    final ymNov2026 = YearMonth(2026, 11);
    final ymDec2026 = YearMonth(2026, 12);

    final overrideNov = MonthlyIncomeOverride(
      id: const IncomeOverrideId.fromTrusted('ovr-2026-11'),
      yearMonth: ymNov2026,
      amount: const Money.fromCents(250000), // 2.500 EUR
      notes: 'Bonus',
      createdAt: DateTime(2026, 11),
      updatedAt: DateTime(2026, 11),
    );

    final overrideDec = MonthlyIncomeOverride(
      id: const IncomeOverrideId.fromTrusted('ovr-2026-12'),
      yearMonth: ymDec2026,
      amount: const Money.fromCents(380000), // 3.800 EUR (13esima)
      notes: 'Tredicesima',
      createdAt: DateTime(2026, 12),
      updatedAt: DateTime(2026, 12),
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 11, 15));
      repository = await createRepository(clock: fakeClock);
    });

    tearDown(() async {
      await tearDownRepository?.call(repository);
      if (repository is FakeIncomeRepository) {
        await (repository as FakeIncomeRepository).close();
      }
    });

    test('getBaseIncome returns null initially', () async {
      final base = await repository.getBaseIncome();
      expect(base, isNull);
    });

    test('setBaseIncome persists and updates base income', () async {
      const salary = Money.fromCents(240000);
      await repository.setBaseIncome(salary);

      expect(await repository.getBaseIncome(), equals(salary));

      await repository.setBaseIncome(null);
      expect(await repository.getBaseIncome(), isNull);
    });

    test('setOverride persists and replaces override by yearMonth', () async {
      expect(await repository.getOverride(ymNov2026), isNull);

      await repository.setOverride(overrideNov);
      final fetched = await repository.getOverride(ymNov2026);
      expect(fetched, isNotNull);
      expect(fetched!.amount, equals(overrideNov.amount));
      expect(fetched.notes, equals('Bonus'));

      final updatedNov = overrideNov.copyWith(
        amount: const Money.fromCents(270000),
        notes: 'Bonus straordinario',
      );
      await repository.setOverride(updatedNov);

      final fetchedUpdated = await repository.getOverride(ymNov2026);
      expect(fetchedUpdated!.amount, equals(const Money.fromCents(270000)));
      expect(fetchedUpdated.notes, equals('Bonus straordinario'));
    });

    test('deleteOverride removes override by yearMonth', () async {
      await repository.setOverride(overrideNov);
      expect(await repository.getOverride(ymNov2026), isNotNull);

      await repository.deleteOverride(ymNov2026);
      expect(await repository.getOverride(ymNov2026), isNull);
    });

    test('getOverrides returns all overrides sorted by yearMonth', () async {
      await repository.setOverride(overrideDec);
      await repository.setOverride(overrideNov);

      final all = await repository.getOverrides();
      expect(all, hasLength(2));
      expect(all.first.yearMonth, equals(ymNov2026));
      expect(all.last.yearMonth, equals(ymDec2026));
    });

    test('getMonthlyIncome evaluates EffectiveIncome = Override ?? Base ?? Zero', () async {
      // 1. Neither base nor override
      var income = await repository.getMonthlyIncome(ymNov2026);
      expect(income.effectiveIncome, equals(const Money.zero()));
      expect(income.isOverridden, isFalse);

      // 2. Base income only
      const baseSalary = Money.fromCents(240000);
      await repository.setBaseIncome(baseSalary);
      income = await repository.getMonthlyIncome(ymNov2026);
      expect(income.effectiveIncome, equals(baseSalary));
      expect(income.isOverridden, isFalse);

      // 3. Override present -> overrides base salary
      await repository.setOverride(overrideNov);
      income = await repository.getMonthlyIncome(ymNov2026);
      expect(income.effectiveIncome, equals(overrideNov.amount));
      expect(income.isOverridden, isTrue);

      // 4. Another month without override retains base salary
      final incomeDec = await repository.getMonthlyIncome(ymDec2026);
      expect(incomeDec.effectiveIncome, equals(baseSalary));
      expect(incomeDec.isOverridden, isFalse);
    });

    test('watchMonthlyIncome emits updates upon changes', () async {
      const baseSalary = Money.fromCents(220000);
      await repository.setBaseIncome(baseSalary);

      final stream = repository.watchMonthlyIncome(ymNov2026);
      final expectation = expectLater(
        stream,
        emitsInOrder([
          predicate<MonthlyIncome>((m) => m.effectiveIncome == baseSalary && !m.isOverridden),
          predicate<MonthlyIncome>(
            (m) => m.effectiveIncome == overrideNov.amount && m.isOverridden,
          ),
        ]),
      );

      await repository.setOverride(overrideNov);
      await expectation;
    });
  });
}
