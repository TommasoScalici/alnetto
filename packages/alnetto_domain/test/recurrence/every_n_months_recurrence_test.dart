import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('EveryNMonths Recurrence Comprehensive Tests', () {
    final quarterly = EveryNMonths(intervalMonths: 3, dayOfMonth: 10);

    test('validates intervalMonths and dayOfMonth bounds', () {
      expect(() => EveryNMonths(intervalMonths: 1, dayOfMonth: 10), throwsArgumentError);
      expect(() => EveryNMonths(intervalMonths: 3, dayOfMonth: 0), throwsArgumentError);
      expect(() => EveryNMonths(intervalMonths: 3, dayOfMonth: 32), throwsArgumentError);
    });

    test('calculateEndDate throws on invalid installments and computes valid schedules', () {
      expect(
        () => quarterly.calculateEndDate(startDate: DateTime.utc(2026), installments: 0),
        throwsArgumentError,
      );

      final start = DateTime.utc(2026, 1, 5);
      // First due date: 2026-01-10
      expect(
        quarterly.calculateEndDate(startDate: start, installments: 1),
        equals(DateTime.utc(2026, 1, 10)),
      );

      // 4 installments every 3 months -> 2026-10-10
      expect(
        quarterly.calculateEndDate(startDate: start, installments: 4),
        equals(DateTime.utc(2026, 10, 10)),
      );
    });

    test('occurrencesBetween handles boundaries, cycle counts, and reverse ranges', () {
      final start = DateTime.utc(2026, 1, 10);
      final before = DateTime.utc(2026, 1, 5);
      expect(quarterly.occurrencesBetween(startDate: start, endDate: before), equals(0));

      // End date before first due date
      expect(
        quarterly.occurrencesBetween(
          startDate: DateTime.utc(2026, 1, 15),
          endDate: DateTime.utc(2026, 3, 31),
        ),
        equals(0), // First due date would be April 10
      );

      // Full year with start on Jan 1: due Jan 10, Apr 10, Jul 10, Oct 10 = 4 occurrences
      expect(
        quarterly.occurrencesBetween(
          startDate: DateTime.utc(2026),
          endDate: DateTime.utc(2026, 12, 31),
        ),
        equals(4),
      );

      // End date on Oct 5 (before Oct 10) -> 3 occurrences
      expect(
        quarterly.occurrencesBetween(
          startDate: DateTime.utc(2026),
          endDate: DateTime.utc(2026, 10, 5),
        ),
        equals(3),
      );
    });

    test('isDueOrPastInMonth handles cycles, dates before/after, and day boundaries', () {
      final start = DateTime.utc(2026, 1, 10);
      final end = DateTime.utc(2026, 10, 10);

      // Date before startDate
      expect(
        quarterly.isDueOrPastInMonth(DateTime.utc(2026, 1, 5), startDate: start, endDate: end),
        isFalse,
      );

      // Date after endDate
      expect(
        quarterly.isDueOrPastInMonth(DateTime.utc(2026, 11), startDate: start, endDate: end),
        isFalse,
      );

      // Off-cycle month (February: month diff 1 % 3 != 0)
      expect(
        quarterly.isDueOrPastInMonth(DateTime.utc(2026, 2, 15), startDate: start, endDate: end),
        isFalse,
      );

      // On-cycle month before due date (April 5 before April 10)
      expect(
        quarterly.isDueOrPastInMonth(DateTime.utc(2026, 4, 5), startDate: start, endDate: end),
        isFalse,
      );

      // On-cycle month on due date (April 10)
      expect(
        quarterly.isDueOrPastInMonth(DateTime.utc(2026, 4, 10), startDate: start, endDate: end),
        isTrue,
      );

      // On-cycle month after due date (April 15)
      expect(
        quarterly.isDueOrPastInMonth(DateTime.utc(2026, 4, 15), startDate: start, endDate: end),
        isTrue,
      );
    });

    test('nextDueDate with anchorDate and multi-cycle advances', () {
      final anchor = DateTime.utc(2026, 1, 10);
      // From March (between Jan and Apr)
      final nextFromMarch = quarterly.nextDueDate(from: DateTime.utc(2026, 3), anchorDate: anchor);
      expect(nextFromMarch, equals(DateTime.utc(2026, 4, 10)));

      // Next from on-due moment
      final onDue = DateTime.utc(2026, 4, 10);
      expect(
        quarterly.nextDueDate(from: onDue, anchorDate: anchor, includeToday: true),
        equals(DateTime.utc(2026, 4, 10)),
      );
      expect(
        quarterly.nextDueDate(from: onDue, anchorDate: anchor),
        equals(DateTime.utc(2026, 7, 10)),
      );
    });

    test('supports equality, hashCode and toString', () {
      final q1 = EveryNMonths(intervalMonths: 3, dayOfMonth: 10);
      final q2 = EveryNMonths(intervalMonths: 3, dayOfMonth: 10);
      final q3 = EveryNMonths(intervalMonths: 6, dayOfMonth: 10);

      expect(q1, equals(q2));
      expect(q1.hashCode, equals(q2.hashCode));
      expect(q1, isNot(equals(q3)));
      expect(q1, isNot(equals('not-every-n-months')));
      expect(q1.toString(), equals('EveryNMonths(intervalMonths: 3, dayOfMonth: 10)'));
    });
  });
}
