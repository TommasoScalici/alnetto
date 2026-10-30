import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Yearly Recurrence Comprehensive Tests', () {
    final yearly = Yearly(month: 6, dayOfMonth: 15);

    test('validates month and dayOfMonth bounds', () {
      expect(() => Yearly(month: 0, dayOfMonth: 15), throwsArgumentError);
      expect(() => Yearly(month: 13, dayOfMonth: 15), throwsArgumentError);
      expect(() => Yearly(month: 6, dayOfMonth: 0), throwsArgumentError);
      expect(() => Yearly(month: 6, dayOfMonth: 32), throwsArgumentError);
    });

    test('calculateEndDate throws on invalid installments and computes valid schedules', () {
      expect(
        () => yearly.calculateEndDate(startDate: DateTime.utc(2026), installments: 0),
        throwsArgumentError,
      );

      final start = DateTime.utc(2026);
      // First due date: 2026-06-15
      expect(
        yearly.calculateEndDate(startDate: start, installments: 1),
        equals(DateTime.utc(2026, 6, 15)),
      );

      // 3 installments -> 2028-06-15
      expect(
        yearly.calculateEndDate(startDate: start, installments: 3),
        equals(DateTime.utc(2028, 6, 15)),
      );
    });

    test('occurrencesBetween handles boundaries, multi-year spans and reverse dates', () {
      final start = DateTime.utc(2026, 6, 15);
      final before = DateTime.utc(2026, 6, 10);
      expect(yearly.occurrencesBetween(startDate: start, endDate: before), equals(0));

      // End date before first due date
      expect(
        yearly.occurrencesBetween(
          startDate: DateTime.utc(2026, 7),
          endDate: DateTime.utc(2027, 5, 31),
        ),
        equals(0), // First due is 2027-06-15
      );

      // Over 3 calendar years (2026-01-01 to 2028-12-31) -> 3 occurrences (2026, 2027, 2028)
      expect(
        yearly.occurrencesBetween(
          startDate: DateTime.utc(2026),
          endDate: DateTime.utc(2028, 12, 31),
        ),
        equals(3),
      );

      // End date before due date in 2028 (2028-05-01) -> 2 occurrences
      expect(
        yearly.occurrencesBetween(startDate: DateTime.utc(2026), endDate: DateTime.utc(2028, 5)),
        equals(2),
      );
    });

    test('isDueOrPastInMonth checks month matching and day boundaries', () {
      final start = DateTime.utc(2026, 6, 15);
      final end = DateTime.utc(2028, 6, 15);

      // Date before startDate
      expect(
        yearly.isDueOrPastInMonth(DateTime.utc(2026, 6, 10), startDate: start, endDate: end),
        isFalse,
      );

      // Date after endDate
      expect(
        yearly.isDueOrPastInMonth(DateTime.utc(2028, 7), startDate: start, endDate: end),
        isFalse,
      );

      // Wrong month (e.g. July)
      expect(
        yearly.isDueOrPastInMonth(DateTime.utc(2027, 7, 15), startDate: start, endDate: end),
        isFalse,
      );

      // Right month, before due date (June 5)
      expect(
        yearly.isDueOrPastInMonth(DateTime.utc(2027, 6, 5), startDate: start, endDate: end),
        isFalse,
      );

      // Right month, on due date (June 15)
      expect(
        yearly.isDueOrPastInMonth(DateTime.utc(2027, 6, 15), startDate: start, endDate: end),
        isTrue,
      );

      // Right month, after due date (June 20)
      expect(
        yearly.isDueOrPastInMonth(DateTime.utc(2027, 6, 20), startDate: start, endDate: end),
        isTrue,
      );
    });

    test('supports equality, hashCode and toString', () {
      final y1 = Yearly(month: 6, dayOfMonth: 15);
      final y2 = Yearly(month: 6, dayOfMonth: 15);
      final y3 = Yearly(month: 7, dayOfMonth: 15);

      expect(y1, equals(y2));
      expect(y1.hashCode, equals(y2.hashCode));
      expect(y1, isNot(equals(y3)));
      expect(y1, isNot(equals('not-yearly')));
      expect(y1.toString(), equals('Yearly(month: 6, dayOfMonth: 15)'));
    });
  });
}
