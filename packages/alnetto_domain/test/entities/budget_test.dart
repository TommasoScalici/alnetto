import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Budget', () {
    const budgetId = BudgetId.fromTrusted('budget-2026');
    const limit1000 = Money.fromCents(100000); // 1000.00 EUR
    final fromDate = DateTime(2026);
    final toDate = DateTime(2026, 12, 31);

    group('validation', () {
      test('throws ArgumentError on negative monthlyLimit', () {
        expect(
          () => Budget(
            id: budgetId,
            monthlyLimit: const Money.fromCents(-1),
            effectiveFrom: fromDate,
          ),
          throwsArgumentError,
        );
      });

      test('allows zero monthlyLimit', () {
        final budget = Budget(
          id: budgetId,
          monthlyLimit: const Money.zero(),
          effectiveFrom: fromDate,
        );
        expect(budget.monthlyLimit.isZero, isTrue);
      });

      test('throws ArgumentError when effectiveTo precedes effectiveFrom', () {
        expect(
          () => Budget(
            id: budgetId,
            monthlyLimit: limit1000,
            effectiveFrom: DateTime(2026, 6),
            effectiveTo: DateTime(2026, 5, 31),
          ),
          throwsArgumentError,
        );
      });

      test('normalizes effectiveFrom and effectiveTo to midnight dateOnly', () {
        final withTimeFrom = DateTime(2026, 1, 1, 14, 30, 45);
        final withTimeTo = DateTime(2026, 12, 31, 23, 59, 59);

        final budget = Budget(
          id: budgetId,
          monthlyLimit: limit1000,
          effectiveFrom: withTimeFrom,
          effectiveTo: withTimeTo,
        );

        expect(budget.effectiveFrom, equals(DateTime(2026)));
        expect(budget.effectiveTo, equals(DateTime(2026, 12, 31)));
      });

      test('aligns effectiveTo timezone representation with effectiveFrom', () {
        final localFrom = DateTime(2026, 3);
        final utcTo = DateTime.utc(2026, 6, 30);

        final budget = Budget(
          id: budgetId,
          monthlyLimit: limit1000,
          effectiveFrom: localFrom,
          effectiveTo: utcTo,
        );

        expect(budget.effectiveFrom.isUtc, isFalse);
        expect(budget.effectiveTo!.isUtc, isFalse);
        expect(budget.effectiveTo, equals(DateTime(2026, 6, 30)));
      });
    });

    group('temporal status (isActiveAt, isEndedAt, isUpcomingAt)', () {
      final budget = Budget(
        id: budgetId,
        monthlyLimit: limit1000,
        effectiveFrom: DateTime(2026, 3),
        effectiveTo: DateTime(2026, 6, 30),
      );

      test('isUpcomingAt returns true only before effectiveFrom', () {
        expect(budget.isUpcomingAt(DateTime(2026, 2, 28)), isTrue);
        expect(budget.isUpcomingAt(DateTime(2026, 3)), isFalse);
      });

      test('isEndedAt returns true only after effectiveTo', () {
        expect(budget.isEndedAt(DateTime(2026, 6, 30)), isFalse);
        expect(budget.isEndedAt(DateTime(2026, 7)), isTrue);

        final openBudget = Budget(
          id: budgetId,
          monthlyLimit: limit1000,
          effectiveFrom: DateTime(2026),
        );
        expect(openBudget.isEndedAt(DateTime(2030)), isFalse);
      });

      test('isActiveAt returns true on effectiveFrom and effectiveTo inclusive', () {
        expect(budget.isActiveAt(DateTime(2026, 2, 28)), isFalse);
        expect(budget.isActiveAt(DateTime(2026, 3)), isTrue);
        expect(budget.isActiveAt(DateTime(2026, 4, 15)), isTrue);
        expect(budget.isActiveAt(DateTime(2026, 6, 30)), isTrue);
        expect(budget.isActiveAt(DateTime(2026, 7)), isFalse);
      });

      test('remains active indefinitely when effectiveTo is null', () {
        final openBudget = Budget(
          id: budgetId,
          monthlyLimit: limit1000,
          effectiveFrom: DateTime(2026),
        );

        expect(openBudget.isActiveAt(DateTime(2030)), isTrue);
      });
    });

    group('copyWith', () {
      final base = Budget(
        id: budgetId,
        monthlyLimit: limit1000,
        effectiveFrom: fromDate,
        effectiveTo: toDate,
      );

      test('returns equivalent instance when no parameters are provided', () {
        expect(base.copyWith(), equals(base));
      });

      test('modifies individual properties properly', () {
        final updated = base.copyWith(
          id: const BudgetId.fromTrusted('budget-2027'),
          monthlyLimit: const Money.fromCents(120000),
          effectiveFrom: DateTime(2027),
          effectiveTo: DateTime(2027, 12, 31),
        );

        expect(updated.id.value, equals('budget-2027'));
        expect(updated.monthlyLimit.minorUnits, equals(120000));
        expect(updated.effectiveFrom, equals(DateTime(2027)));
        expect(updated.effectiveTo, equals(DateTime(2027, 12, 31)));
      });

      test('allows clearing effectiveTo by explicitly passing null', () {
        final cleared = base.copyWith(effectiveTo: null);
        expect(cleared.effectiveTo, isNull);
      });
    });

    group('equality and hashCode', () {
      final a = Budget(
        id: budgetId,
        monthlyLimit: limit1000,
        effectiveFrom: fromDate,
        effectiveTo: toDate,
      );
      final b = Budget(
        id: budgetId,
        monthlyLimit: limit1000,
        effectiveFrom: fromDate,
        effectiveTo: toDate,
      );
      final different = Budget(
        id: budgetId,
        monthlyLimit: const Money.fromCents(80000),
        effectiveFrom: fromDate,
        effectiveTo: toDate,
      );

      test('implements structural equality', () {
        expect(a, equals(b));
        expect(a.hashCode, equals(b.hashCode));
        expect(a, isNot(equals(different)));
      });

      test('toString produces descriptive representation', () {
        expect(
          a.toString(),
          contains('Budget(id: BudgetId(budget-2026), monthlyLimit: Money(100000 minor units EUR)'),
        );
      });

      test('supports fromTrusted constructor for fixtures', () {
        final trusted = Budget.fromTrusted(
          id: budgetId,
          monthlyLimit: limit1000,
          effectiveFrom: DateTime(2026),
        );
        expect(trusted.id, equals(budgetId));
      });
    });
  });
}
