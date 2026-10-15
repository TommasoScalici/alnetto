import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/mappers/budget_mapper.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('BudgetMapper', () {
    final testNow = DateTime.utc(2026, 10, 15, 12);

    test('maps domain Budget to insert companion', () {
      final companion = BudgetMapper.toCompanion(kFixtureBudgetNormal, now: testNow);

      expect(companion.id.value, kFixtureBudgetNormal.id.value);
      expect(companion.monthlyLimitMinorUnits.value, 200000);
      expect(companion.currencyCode.value, 'EUR');
      expect(companion.effectiveFrom.value, '2026-01-01');
      expect(companion.effectiveTo.value, isNull);
      expect(companion.createdAt.value, '2026-10-15T12:00:00.000Z');
      expect(companion.updatedAt.value, '2026-10-15T12:00:00.000Z');
    });

    test('maps domain Budget to update companion preserving existing createdAt', () {
      final updateCompanion = BudgetMapper.toUpdateCompanion(
        kFixtureBudgetNormal,
        now: testNow,
        existingCreatedAt: '2026-01-01T00:00:00.000Z',
      );

      expect(updateCompanion.createdAt.value, '2026-01-01T00:00:00.000Z');
      expect(updateCompanion.updatedAt.value, '2026-10-15T12:00:00.000Z');
    });

    test('maps Drift Budget row to domain Budget', () {
      const row = db.Budget(
        id: 'bgt-normal',
        monthlyLimitMinorUnits: 200000,
        currencyCode: 'EUR',
        effectiveFrom: '2026-01-01',
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-10-15T12:00:00.000Z',
      );

      final domainBudget = BudgetMapper.toDomain(row);
      expect(domainBudget, equals(kFixtureBudgetNormal));
    });

    test('preserves round-trip on all kFixtureBudgets', () {
      for (final fixture in kFixtureBudgets) {
        final companion = BudgetMapper.toCompanion(fixture, now: testNow);
        final simulatedRow = db.Budget(
          id: companion.id.value,
          monthlyLimitMinorUnits: companion.monthlyLimitMinorUnits.value,
          currencyCode: companion.currencyCode.value,
          effectiveFrom: companion.effectiveFrom.value,
          effectiveTo: companion.effectiveTo.value,
          createdAt: companion.createdAt.value,
          updatedAt: companion.updatedAt.value,
        );

        final restored = BudgetMapper.toDomain(simulatedRow);
        expect(restored, equals(fixture));
      }
    });

    test('round-trips Budget with non-null effectiveTo date', () {
      final budgetWithEnd = createFixtureBudget(
        effectiveFrom: DateTime(2026),
        effectiveTo: DateTime(2026, 6, 30),
      );

      final companion = BudgetMapper.toCompanion(budgetWithEnd, now: testNow);
      expect(companion.effectiveTo.value, '2026-06-30');

      final simulatedRow = db.Budget(
        id: companion.id.value,
        monthlyLimitMinorUnits: companion.monthlyLimitMinorUnits.value,
        currencyCode: companion.currencyCode.value,
        effectiveFrom: companion.effectiveFrom.value,
        effectiveTo: companion.effectiveTo.value,
        createdAt: companion.createdAt.value,
        updatedAt: companion.updatedAt.value,
      );

      final restored = BudgetMapper.toDomain(simulatedRow);
      expect(restored, equals(budgetWithEnd));
    });

    test('throws AppFailureException on corrupt budget row (negative monthlyLimit)', () {
      const corruptRow = db.Budget(
        id: 'bgt-corrupt',
        monthlyLimitMinorUnits: -100,
        currencyCode: 'EUR',
        effectiveFrom: '2026-01-01',
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-10-15T12:00:00.000Z',
      );

      expect(
        () => BudgetMapper.toDomain(corruptRow),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<StorageFailure>().having(
              (f) => f.reason,
              'reason',
              contains('Corrupt budget row in database'),
            ),
          ),
        ),
      );
    });

    test('throws AppFailureException on corrupt budget row (effectiveTo before effectiveFrom)', () {
      const corruptRow = db.Budget(
        id: 'bgt-corrupt',
        monthlyLimitMinorUnits: 10000,
        currencyCode: 'EUR',
        effectiveFrom: '2026-06-01',
        effectiveTo: '2026-05-01',
        createdAt: '2026-01-01T00:00:00.000Z',
        updatedAt: '2026-10-15T12:00:00.000Z',
      );

      expect(() => BudgetMapper.toDomain(corruptRow), throwsA(isA<AppFailureException>()));
    });
  });
}
