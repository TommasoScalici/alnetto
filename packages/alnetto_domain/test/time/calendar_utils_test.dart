import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('CalendarUtils', () {
    group('isLeapYear', () {
      test('correctly identifies leap years and common years', () {
        const leapYears = [2000, 2020, 2024, 2028, 2400];
        const commonYears = [1900, 2021, 2022, 2023, 2025, 2026, 2100];

        for (final year in leapYears) {
          expect(CalendarUtils.isLeapYear(year), isTrue, reason: '$year should be a leap year');
        }

        for (final year in commonYears) {
          expect(
            CalendarUtils.isLeapYear(year),
            isFalse,
            reason: '$year should not be a leap year',
          );
        }
      });
    });

    group('daysInMonth', () {
      test('throws ArgumentError on invalid month', () {
        expect(() => CalendarUtils.daysInMonth(2026, 0), throwsArgumentError);
        expect(() => CalendarUtils.daysInMonth(2026, 13), throwsArgumentError);
      });

      test('returns 29 for February in leap year and 28 in common year', () {
        expect(CalendarUtils.daysInMonth(2024, 2), 29);
        expect(CalendarUtils.daysInMonth(2026, 2), 28);
      });

      test('returns 30 for 30-day months', () {
        const months30 = [4, 6, 9, 11];
        for (final m in months30) {
          expect(CalendarUtils.daysInMonth(2026, m), 30, reason: 'Month $m has 30 days');
        }
      });

      test('returns 31 for 31-day months', () {
        const months31 = [1, 3, 5, 7, 8, 10, 12];
        for (final m in months31) {
          expect(CalendarUtils.daysInMonth(2026, m), 31, reason: 'Month $m has 31 days');
        }
      });
    });

    group('clampDayOfMonth', () {
      test('throws ArgumentError on targetDay less than 1', () {
        expect(() => CalendarUtils.clampDayOfMonth(2026, 1, 0), throwsArgumentError);
        expect(() => CalendarUtils.clampDayOfMonth(2026, 1, -5), throwsArgumentError);
      });

      test('returns targetDay unchanged if within month limits', () {
        expect(CalendarUtils.clampDayOfMonth(2026, 1, 15), 15);
        expect(CalendarUtils.clampDayOfMonth(2026, 4, 30), 30);
      });

      test('clamps day 31 in 30-day months and February', () {
        expect(CalendarUtils.clampDayOfMonth(2026, 4, 31), 30);
        expect(CalendarUtils.clampDayOfMonth(2026, 6, 31), 30);
        expect(CalendarUtils.clampDayOfMonth(2026, 9, 31), 30);
        expect(CalendarUtils.clampDayOfMonth(2026, 11, 31), 30);
        expect(CalendarUtils.clampDayOfMonth(2026, 2, 31), 28);
        expect(CalendarUtils.clampDayOfMonth(2024, 2, 31), 29);
      });
    });

    group('dateOnly', () {
      test('clears time components and preserves UTC', () {
        final date = DateTime.utc(2026, 5, 20, 14, 30, 45, 123, 456);
        final normalized = CalendarUtils.dateOnly(date);

        expect(normalized, equals(DateTime.utc(2026, 5, 20)));
        expect(normalized.isUtc, isTrue);
      });

      test('clears time components and preserves local time', () {
        final date = DateTime(2026, 5, 20, 14, 30, 45, 123, 456);
        final normalized = CalendarUtils.dateOnly(date);

        expect(normalized, equals(DateTime(2026, 5, 20)));
        expect(normalized.isUtc, isFalse);
      });

      test('forces UTC when asUtc is true and local when asUtc is false', () {
        final localDate = DateTime(2026, 5, 20, 14, 30);
        final forcedUtc = CalendarUtils.dateOnly(localDate, asUtc: true);
        expect(forcedUtc, equals(DateTime.utc(2026, 5, 20)));
        expect(forcedUtc.isUtc, isTrue);

        final utcDate = DateTime.utc(2026, 5, 20, 14, 30);
        final forcedLocal = CalendarUtils.dateOnly(utcDate, asUtc: false);
        expect(forcedLocal, equals(DateTime(2026, 5, 20)));
        expect(forcedLocal.isUtc, isFalse);
      });
    });

    group('addMonths', () {
      test('clamps 31st day to February 28 on common year', () {
        final start = DateTime.utc(2026, 1, 31);
        final result = CalendarUtils.addMonths(start, 1);
        expect(result, equals(DateTime.utc(2026, 2, 28)));
      });

      test('clamps 31st day to February 29 on leap year', () {
        final start = DateTime.utc(2024, 1, 31);
        final result = CalendarUtils.addMonths(start, 1);
        expect(result, equals(DateTime.utc(2024, 2, 29)));
      });

      test('respects preferredDay when advancing multiple months', () {
        final jan31 = DateTime.utc(2026, 1, 31);
        // From Jan 31 + 2 months with preferredDay 31 restores March 31
        final march = CalendarUtils.addMonths(jan31, 2, preferredDay: 31);
        expect(march, equals(DateTime.utc(2026, 3, 31)));
      });

      test('handles forward year transitions', () {
        final start = DateTime.utc(2026, 11, 15);
        final result = CalendarUtils.addMonths(start, 3);
        expect(result, equals(DateTime.utc(2027, 2, 15)));
      });

      test('handles backward year transitions', () {
        final start = DateTime.utc(2026, 2, 15);
        final result = CalendarUtils.addMonths(start, -3);
        expect(result, equals(DateTime.utc(2025, 11, 15)));
      });

      test('clamps backward month transitions', () {
        final start = DateTime.utc(2026, 3, 31);
        final result = CalendarUtils.addMonths(start, -1);
        expect(result, equals(DateTime.utc(2026, 2, 28)));
      });

      test('preserves local DateTime when adding months', () {
        final start = DateTime(2026, 1, 31);
        final result = CalendarUtils.addMonths(start, 1);
        expect(result, equals(DateTime(2026, 2, 28)));
        expect(result.isUtc, isFalse);
      });
    });

    group('addYears', () {
      test('adds years and clamps leap day 29 Feb to 28 Feb on non-leap years', () {
        final leapDay = DateTime.utc(2024, 2, 29);
        expect(CalendarUtils.addYears(leapDay, 1), equals(DateTime.utc(2025, 2, 28)));
        expect(CalendarUtils.addYears(leapDay, 4), equals(DateTime.utc(2028, 2, 29)));
      });

      test('adds regular years', () {
        final start = DateTime.utc(2026, 6, 15);
        expect(CalendarUtils.addYears(start, 2), equals(DateTime.utc(2028, 6, 15)));
      });

      test('preserves local DateTime when adding years', () {
        final start = DateTime(2026, 6, 15);
        final result = CalendarUtils.addYears(start, 2);
        expect(result, equals(DateTime(2028, 6, 15)));
        expect(result.isUtc, isFalse);
      });
    });

    group('nextWeekday', () {
      test('throws ArgumentError on invalid weekday', () {
        expect(() => CalendarUtils.nextWeekday(DateTime.utc(2026, 5, 10), 0), throwsArgumentError);
        expect(() => CalendarUtils.nextWeekday(DateTime.utc(2026, 5, 10), 8), throwsArgumentError);
      });

      test('finds upcoming weekday in same week', () {
        // 2026-10-07 is Wednesday (weekday 3)
        final wednesday = DateTime.utc(2026, 10, 7);
        // Next Friday (weekday 5) is 2026-10-09
        final friday = CalendarUtils.nextWeekday(wednesday, DateTime.friday);
        expect(friday, equals(DateTime.utc(2026, 10, 9)));
      });

      test('finds upcoming weekday wrapping into next week', () {
        // 2026-10-09 is Friday (weekday 5)
        final friday = DateTime.utc(2026, 10, 9);
        // Next Monday (weekday 1) is 2026-10-12
        final monday = CalendarUtils.nextWeekday(friday, DateTime.monday);
        expect(monday, equals(DateTime.utc(2026, 10, 12)));
      });

      test('handles same weekday with includeToday flag', () {
        // 2026-10-07 is Wednesday
        final wednesday = DateTime.utc(2026, 10, 7, 15, 30);

        final sameDay = CalendarUtils.nextWeekday(
          wednesday,
          DateTime.wednesday,
          includeToday: true,
        );
        expect(sameDay, equals(DateTime.utc(2026, 10, 7)));

        final nextWeek = CalendarUtils.nextWeekday(wednesday, DateTime.wednesday);
        expect(nextWeek, equals(DateTime.utc(2026, 10, 14)));
      });

      test('preserves local DateTime representation when calculating nextWeekday', () {
        final fridayLocal = DateTime(2026, 10, 9);
        final mondayLocal = CalendarUtils.nextWeekday(fridayLocal, DateTime.monday);
        expect(mondayLocal, equals(DateTime(2026, 10, 12)));
        expect(mondayLocal.isUtc, isFalse);
      });
    });

    group('formatIsoDate & tryParseIsoDate', () {
      test('formats zero-padded YYYY-MM-DD', () {
        expect(CalendarUtils.formatIsoDate(DateTime.utc(2026, 3, 5)), equals('2026-03-05'));
        expect(CalendarUtils.formatIsoDate(DateTime(2026, 12, 31)), equals('2026-12-31'));
      });

      test('parses valid leap and non-leap dates in local or UTC', () {
        final local = CalendarUtils.tryParseIsoDate('2024-02-29');
        expect(local, equals(DateTime(2024, 2, 29)));
        expect(local?.isUtc, isFalse);

        final utc = CalendarUtils.tryParseIsoDate('2026-06-15', asUtc: true);
        expect(utc, equals(DateTime.utc(2026, 6, 15)));
        expect(utc?.isUtc, isTrue);
      });

      test('rejects invalid format, month, day rollover, and out-of-bounds years', () {
        expect(CalendarUtils.tryParseIsoDate('2026-02-29'), isNull);
        expect(CalendarUtils.tryParseIsoDate('2026-04-31'), isNull);
        expect(CalendarUtils.tryParseIsoDate('2026-13-01'), isNull);
        expect(CalendarUtils.tryParseIsoDate('2026-00-10'), isNull);
        expect(CalendarUtils.tryParseIsoDate('2026/06/15'), isNull);
        expect(CalendarUtils.tryParseIsoDate('1899-12-31', minYear: 1900, maxYear: 2200), isNull);
        expect(CalendarUtils.tryParseIsoDate('2201-01-01', minYear: 1900, maxYear: 2200), isNull);
      });
    });

    group('addDays & daysBetween', () {
      test('addDays supports positive, negative, zero, UTC/local, and DST boundaries', () {
        expect(CalendarUtils.addDays(DateTime.utc(2026, 3, 28), 7), DateTime.utc(2026, 4, 4));
        expect(CalendarUtils.addDays(DateTime(2026, 3, 28), 7), DateTime(2026, 4, 4));
        expect(CalendarUtils.addDays(DateTime(2026, 10, 24), 7), DateTime(2026, 10, 31));
        expect(CalendarUtils.addDays(DateTime.utc(2026, 3, 2), -2), DateTime.utc(2026, 2, 28));
        expect(CalendarUtils.addDays(DateTime(2026, 5, 10, 18), 0), DateTime(2026, 5, 10));
        expect(CalendarUtils.addDays(DateTime(2026, 5, 10), 1, asUtc: true).isUtc, isTrue);
      });

      test('daysBetween computes signed calendar day deltas across DST transitions', () {
        expect(CalendarUtils.daysBetween(DateTime(2026, 3, 28), DateTime(2026, 4, 4)), 7);
        expect(CalendarUtils.daysBetween(DateTime(2026, 10, 24), DateTime(2026, 10, 31)), 7);
        expect(CalendarUtils.daysBetween(DateTime.utc(2026, 5, 10), DateTime.utc(2026, 5, 10)), 0);
        expect(CalendarUtils.daysBetween(DateTime.utc(2026, 5, 10), DateTime.utc(2026, 5, 7)), -3);
      });
    });
  });
}
