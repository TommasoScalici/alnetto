import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('MonthlyIncome & MonthlyIncomeOverride', () {
    final ym = YearMonth(2026, 12);
    final overrideId = IncomeOverrideId('ovr-1');
    const overrideAmount = Money.fromCents(380000); // 3.800 EUR

    test('MonthlyIncomeOverride validates non-negative amount', () {
      expect(
        () => MonthlyIncomeOverride(
          id: overrideId,
          yearMonth: ym,
          amount: const Money.fromCents(-100),
          createdAt: DateTime(2026, 12),
          updatedAt: DateTime(2026, 12),
        ),
        throwsArgumentError,
      );

      final valid = MonthlyIncomeOverride(
        id: overrideId,
        yearMonth: ym,
        amount: overrideAmount,
        notes: 'Tredicesima',
        createdAt: DateTime(2026, 12),
        updatedAt: DateTime(2026, 12),
      );
      expect(valid.amount, equals(overrideAmount));
      expect(valid.notes, equals('Tredicesima'));

      final copy = valid.copyWith(clearNotes: true);
      expect(copy.notes, isNull);
    });

    test('IncomeOverrideId validation', () {
      expect(() => IncomeOverrideId(''), throwsArgumentError);
      expect(() => IncomeOverrideId('   '), throwsArgumentError);
      final id1 = IncomeOverrideId('id-1');
      final id2 = IncomeOverrideId('id-1');
      expect(id1, equals(id2));
      expect(id1.hashCode, equals(id2.hashCode));
      expect(id1.toString(), contains('IncomeOverrideId(id-1)'));
    });

    test('MonthlyIncome resolves effectiveIncome with override taking precedence', () {
      const baseIncome = Money.fromCents(240000);
      final override = MonthlyIncomeOverride(
        id: overrideId,
        yearMonth: ym,
        amount: overrideAmount,
        createdAt: DateTime(2026, 12),
        updatedAt: DateTime(2026, 12),
      );

      // 1. Both base and override -> override wins
      final incomeWithOverride = MonthlyIncome(
        yearMonth: ym,
        baseIncome: baseIncome,
        incomeOverride: override,
      );
      expect(incomeWithOverride.effectiveIncome, equals(overrideAmount));
      expect(incomeWithOverride.isOverridden, isTrue);
      expect(incomeWithOverride.hasIncome, isTrue);

      // 2. Base only -> base is effective
      final incomeBaseOnly = MonthlyIncome(yearMonth: ym, baseIncome: baseIncome);
      expect(incomeBaseOnly.effectiveIncome, equals(baseIncome));
      expect(incomeBaseOnly.isOverridden, isFalse);
      expect(incomeBaseOnly.hasIncome, isTrue);

      // 3. Neither -> zero
      final incomeZero = MonthlyIncome(yearMonth: ym);
      expect(incomeZero.effectiveIncome, equals(const Money.zero()));
      expect(incomeZero.isOverridden, isFalse);
      expect(incomeZero.hasIncome, isFalse);

      // 4. Zero monthly override with base income -> effective is zero, still hasIncome
      final zeroOverrideWithBase = MonthlyIncome(
        yearMonth: ym,
        baseIncome: baseIncome,
        incomeOverride: MonthlyIncomeOverride(
          id: overrideId,
          yearMonth: ym,
          amount: const Money.zero(),
          createdAt: DateTime(2026, 12),
          updatedAt: DateTime(2026, 12),
        ),
      );
      expect(zeroOverrideWithBase.effectiveIncome, equals(const Money.zero()));
      expect(zeroOverrideWithBase.isOverridden, isTrue);
      expect(zeroOverrideWithBase.hasIncome, isTrue);

      // 5. Zero monthly override without base income -> effective is zero, still hasIncome
      final zeroOverrideStandalone = MonthlyIncome(
        yearMonth: ym,
        incomeOverride: MonthlyIncomeOverride(
          id: overrideId,
          yearMonth: ym,
          amount: const Money.zero(),
          createdAt: DateTime(2026, 12),
          updatedAt: DateTime(2026, 12),
        ),
      );
      expect(zeroOverrideStandalone.effectiveIncome, equals(const Money.zero()));
      expect(zeroOverrideStandalone.isOverridden, isTrue);
      expect(zeroOverrideStandalone.hasIncome, isTrue);
    });

    test('MonthlyIncome equality and toString', () {
      final i1 = MonthlyIncome(yearMonth: ym, baseIncome: const Money.fromCents(200000));
      final i2 = MonthlyIncome(yearMonth: ym, baseIncome: const Money.fromCents(200000));
      expect(i1, equals(i2));
      expect(i1.hashCode, equals(i2.hashCode));
      expect(i1.toString(), contains('MonthlyIncome'));
    });
  });
}
