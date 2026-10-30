import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Monthly Recurrence Comprehensive Tests', () {
    final monthly = Monthly(15);

    test('calculateEndDate throws ArgumentError when installments < 1', () {
      expect(
        () => monthly.calculateEndDate(startDate: DateTime.utc(2026), installments: 0),
        throwsArgumentError,
      );
      expect(
        () => monthly.calculateEndDate(startDate: DateTime.utc(2026), installments: -1),
        throwsArgumentError,
      );
    });

    test('calculateEndDate calculates single and multiple installment end dates', () {
      final start = DateTime.utc(2026, 1, 10);
      // First due date: 2026-01-15
      expect(
        monthly.calculateEndDate(startDate: start, installments: 1),
        equals(DateTime.utc(2026, 1, 15)),
      );

      // 6 installments -> 2026-06-15
      expect(
        monthly.calculateEndDate(startDate: start, installments: 6),
        equals(DateTime.utc(2026, 6, 15)),
      );

      // Clamping day 31 across months
      final monthly31 = Monthly(31);
      final startJan = DateTime.utc(2026);
      expect(
        monthly31.calculateEndDate(startDate: startJan, installments: 2),
        equals(DateTime.utc(2026, 2, 28)),
      );
    });

    test('occurrencesBetween handles edge boundaries and clamping', () {
      final start = DateTime.utc(2026, 1, 15);
      final before = DateTime.utc(2026, 1, 10);
      expect(monthly.occurrencesBetween(startDate: start, endDate: before), equals(0));

      // End date before first due date
      expect(
        monthly.occurrencesBetween(
          startDate: DateTime.utc(2026, 1, 16),
          endDate: DateTime.utc(2026, 2, 10),
        ),
        equals(0),
      );

      // Multiple months
      expect(
        monthly.occurrencesBetween(
          startDate: DateTime.utc(2026),
          endDate: DateTime.utc(2026, 3, 31),
        ),
        equals(3),
      );

      // End date on the 10th of the month (before the 15th)
      expect(
        monthly.occurrencesBetween(
          startDate: DateTime.utc(2026),
          endDate: DateTime.utc(2026, 3, 10),
        ),
        equals(2),
      );
    });

    test('isDueOrPastInMonth handles start, end, and day boundaries', () {
      final start = DateTime.utc(2026, 1, 15);
      final end = DateTime.utc(2026, 3, 15);

      // Before start date
      expect(
        monthly.isDueOrPastInMonth(DateTime.utc(2026, 1, 10), startDate: start, endDate: end),
        isFalse,
      );

      // After end date
      expect(
        monthly.isDueOrPastInMonth(DateTime.utc(2026, 3, 20), startDate: start, endDate: end),
        isFalse,
      );

      // In month before due date (Feb 10 before Feb 15)
      expect(
        monthly.isDueOrPastInMonth(DateTime.utc(2026, 2, 10), startDate: start, endDate: end),
        isFalse,
      );

      // In month on due date (Feb 15)
      expect(
        monthly.isDueOrPastInMonth(DateTime.utc(2026, 2, 15), startDate: start, endDate: end),
        isTrue,
      );

      // In month after due date (Feb 20)
      expect(
        monthly.isDueOrPastInMonth(DateTime.utc(2026, 2, 20), startDate: start, endDate: end),
        isTrue,
      );

      // Local date handling
      expect(monthly.isDueOrPastInMonth(DateTime(2026, 2, 15), startDate: DateTime(2026)), isTrue);
    });

    test('supports equality, hashCode and toString', () {
      final m1 = Monthly(15);
      final m2 = Monthly(15);
      final m3 = Monthly(20);

      expect(m1, equals(m2));
      expect(m1.hashCode, equals(m2.hashCode));
      expect(m1, isNot(equals(m3)));
      expect(m1, isNot(equals('not-monthly')));
      expect(m1.toString(), equals('Monthly(dayOfMonth: 15)'));
    });
  });
}
