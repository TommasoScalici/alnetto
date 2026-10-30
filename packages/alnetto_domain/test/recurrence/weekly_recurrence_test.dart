import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Weekly Recurrence Comprehensive Tests', () {
    final weekly = Weekly(DateTime.friday);

    test('calculateEndDate throws ArgumentError when installments < 1', () {
      expect(
        () => weekly.calculateEndDate(startDate: DateTime.utc(2026, 5), installments: 0),
        throwsArgumentError,
      );
      expect(
        () => weekly.calculateEndDate(startDate: DateTime.utc(2026, 5), installments: -3),
        throwsArgumentError,
      );
    });

    test('calculateEndDate computes accurate single and multi installment dates', () {
      // 2026-05-01 is a Friday.
      final startFriday = DateTime.utc(2026, 5);
      expect(
        weekly.calculateEndDate(startDate: startFriday, installments: 1),
        equals(DateTime.utc(2026, 5)),
      );

      expect(
        weekly.calculateEndDate(startDate: startFriday, installments: 4),
        equals(DateTime.utc(2026, 5, 22)),
      );

      // Start on Wednesday 2026-05-06 -> first due is Friday 2026-05-08
      final startWednesday = DateTime.utc(2026, 5, 6);
      expect(
        weekly.calculateEndDate(startDate: startWednesday, installments: 1),
        equals(DateTime.utc(2026, 5, 8)),
      );
      expect(
        weekly.calculateEndDate(startDate: startWednesday, installments: 3),
        equals(DateTime.utc(2026, 5, 22)),
      );
    });

    test('occurrencesBetween handles boundary and reverse cases', () {
      final start = DateTime.utc(2026, 5);
      final beforeStart = DateTime.utc(2026, 4, 30);
      expect(weekly.occurrencesBetween(startDate: start, endDate: beforeStart), equals(0));

      // End date before first due date
      final wednesday = DateTime.utc(2026, 5, 6);
      final thursday = DateTime.utc(2026, 5, 7);
      expect(weekly.occurrencesBetween(startDate: wednesday, endDate: thursday), equals(0));

      // Over May 2026 (Fridays: 1, 8, 15, 22, 29 = 5 occurrences)
      expect(
        weekly.occurrencesBetween(
          startDate: DateTime.utc(2026, 5),
          endDate: DateTime.utc(2026, 5, 31),
        ),
        equals(5),
      );
    });

    test('isDueOrPastInMonth checks past or due weekday occurrences accurately', () {
      final start = DateTime.utc(2026, 5, 8); // Second Friday
      final end = DateTime.utc(2026, 5, 22);

      // Date before startDate returns false
      expect(
        weekly.isDueOrPastInMonth(DateTime.utc(2026, 5, 7), startDate: start, endDate: end),
        isFalse,
      );

      // Date after endDate returns false
      expect(
        weekly.isDueOrPastInMonth(DateTime.utc(2026, 5, 25), startDate: start, endDate: end),
        isFalse,
      );

      // May 1st (Friday before start) should return false
      expect(
        weekly.isDueOrPastInMonth(DateTime.utc(2026, 5, 5), startDate: start, endDate: end),
        isFalse,
      );

      // May 8th (on first due date) returns true
      expect(
        weekly.isDueOrPastInMonth(DateTime.utc(2026, 5, 8), startDate: start, endDate: end),
        isTrue,
      );

      // May 10th (Sunday after first Friday) returns true
      expect(
        weekly.isDueOrPastInMonth(DateTime.utc(2026, 5, 10), startDate: start, endDate: end),
        isTrue,
      );

      // Local date handling
      final localStart = DateTime(2026, 5, 8);
      expect(weekly.isDueOrPastInMonth(DateTime(2026, 5, 8), startDate: localStart), isTrue);
    });

    test('supports equality, hashCode, and toString', () {
      final w1 = Weekly(DateTime.monday);
      final w2 = Weekly(DateTime.monday);
      final w3 = Weekly(DateTime.tuesday);

      expect(w1, equals(w2));
      expect(w1.hashCode, equals(w2.hashCode));
      expect(w1, isNot(equals(w3)));
      expect(w1, isNot(equals('not-weekly')));
      expect(w1.toString(), equals('Weekly(weekday: 1)'));
    });
  });
}
