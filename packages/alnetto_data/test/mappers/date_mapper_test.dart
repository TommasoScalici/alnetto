import 'package:alnetto_data/src/mappers/date_mapper.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('DateMapper', () {
    test('formats local DateTime to ISO-8601 date string YYYY-MM-DD', () {
      final date = DateTime(2026, 6, 15);
      expect(DateMapper.toDateString(date), '2026-06-15');
    });

    test('formats optional dates with toNullableDateString', () {
      expect(DateMapper.toNullableDateString(DateTime(2026, 12, 31)), '2026-12-31');
      expect(DateMapper.toNullableDateString(null), isNull);
    });

    test('parses valid date string into local midnight DateTime', () {
      final parsed = DateMapper.fromDateString('2026-06-15');
      expect(parsed, DateTime(2026, 6, 15));
      expect(parsed.isUtc, isFalse);
    });

    test('parses optional date strings with fromNullableDateString', () {
      expect(DateMapper.fromNullableDateString('2026-12-31'), DateTime(2026, 12, 31));
      expect(DateMapper.fromNullableDateString(null), isNull);
    });

    test('formats UTC timestamp correctly', () {
      final ts = DateTime.utc(2026, 10, 15, 14, 30, 45, 123);
      expect(DateMapper.toTimestampString(ts), '2026-10-15T14:30:45.123Z');
    });

    test('handles leap day correctly (2024-02-29)', () {
      final date = DateTime(2024, 2, 29);
      final formatted = DateMapper.toDateString(date);
      expect(formatted, '2024-02-29');
      expect(DateMapper.fromDateString(formatted), date);
    });

    test('throws AppFailureException on malformed date string', () {
      expect(
        () => DateMapper.fromDateString('invalid-date'),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<StorageFailure>().having(
              (f) => f.reason,
              'reason',
              contains('expected YYYY-MM-DD'),
            ),
          ),
        ),
      );
    });

    test('throws AppFailureException on invalid month (13)', () {
      expect(
        () => DateMapper.fromDateString('2026-13-01'),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<StorageFailure>().having(
              (f) => f.reason,
              'reason',
              contains('Corrupt calendar date value'),
            ),
          ),
        ),
      );
    });

    test(
      'throws AppFailureException on invalid day for month (e.g. Feb 30 or Feb 29 non-leap)',
      () {
        expect(
          () => DateMapper.fromDateString('2026-02-29'),
          throwsA(
            isA<AppFailureException>().having(
              (e) => e.failure,
              'failure',
              isA<StorageFailure>().having(
                (f) => f.reason,
                'reason',
                contains('Corrupt calendar date value'),
              ),
            ),
          ),
        );

        expect(
          () => DateMapper.fromDateString('2026-04-31'),
          throwsA(
            isA<AppFailureException>().having(
              (e) => e.failure,
              'failure',
              isA<StorageFailure>().having(
                (f) => f.reason,
                'reason',
                contains('Corrupt calendar date value'),
              ),
            ),
          ),
        );
      },
    );

    test('preserves date equality round-trip on all reference fixtures', () {
      final fixtures = [
        kFixtureReferenceDate,
        kFixtureLeapDay,
        kFixtureMonthEnd,
        kFixtureDstSpring,
      ];

      for (final fixture in fixtures) {
        final serialized = DateMapper.toDateString(fixture);
        final restored = DateMapper.fromDateString(serialized);
        expect(restored, equals(fixture));
      }
    });
  });
}
