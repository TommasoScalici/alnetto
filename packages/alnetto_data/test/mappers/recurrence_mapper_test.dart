import 'package:alnetto_data/src/mappers/recurrence_mapper.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('RecurrenceMapper', () {
    test('round-trips Weekly recurrence correctly', () {
      final weekly = Weekly(DateTime.friday);
      final rowData = RecurrenceMapper.toRowData(weekly);

      expect(rowData.kind, 'weekly');
      expect(rowData.weekday, DateTime.friday);
      expect(rowData.dayOfMonth, isNull);
      expect(rowData.intervalMonths, isNull);
      expect(rowData.month, isNull);

      final restored = RecurrenceMapper.fromRowData(
        kind: rowData.kind,
        weekday: rowData.weekday,
        dayOfMonth: rowData.dayOfMonth,
        intervalMonths: rowData.intervalMonths,
        month: rowData.month,
      );

      expect(restored, equals(weekly));
      expect(restored, isA<Weekly>());
    });

    test('round-trips Monthly recurrence correctly', () {
      final monthly = Monthly(15);
      final rowData = RecurrenceMapper.toRowData(monthly);

      expect(rowData.kind, 'monthly');
      expect(rowData.weekday, isNull);
      expect(rowData.dayOfMonth, 15);
      expect(rowData.intervalMonths, isNull);
      expect(rowData.month, isNull);

      final restored = RecurrenceMapper.fromRowData(
        kind: rowData.kind,
        weekday: rowData.weekday,
        dayOfMonth: rowData.dayOfMonth,
        intervalMonths: rowData.intervalMonths,
        month: rowData.month,
      );

      expect(restored, equals(monthly));
      expect(restored, isA<Monthly>());
    });

    test('round-trips EveryNMonths recurrence correctly', () {
      final everyN = EveryNMonths(intervalMonths: 3, dayOfMonth: 10);
      final rowData = RecurrenceMapper.toRowData(everyN);

      expect(rowData.kind, 'everyNMonths');
      expect(rowData.weekday, isNull);
      expect(rowData.dayOfMonth, 10);
      expect(rowData.intervalMonths, 3);
      expect(rowData.month, isNull);

      final restored = RecurrenceMapper.fromRowData(
        kind: rowData.kind,
        weekday: rowData.weekday,
        dayOfMonth: rowData.dayOfMonth,
        intervalMonths: rowData.intervalMonths,
        month: rowData.month,
      );

      expect(restored, equals(everyN));
      expect(restored, isA<EveryNMonths>());
    });

    test('round-trips Yearly recurrence correctly', () {
      final yearly = Yearly(month: 5, dayOfMonth: 20);
      final rowData = RecurrenceMapper.toRowData(yearly);

      expect(rowData.kind, 'yearly');
      expect(rowData.weekday, isNull);
      expect(rowData.dayOfMonth, 20);
      expect(rowData.intervalMonths, isNull);
      expect(rowData.month, 5);

      final restored = RecurrenceMapper.fromRowData(
        kind: rowData.kind,
        weekday: rowData.weekday,
        dayOfMonth: rowData.dayOfMonth,
        intervalMonths: rowData.intervalMonths,
        month: rowData.month,
      );

      expect(restored, equals(yearly));
      expect(restored, isA<Yearly>());
    });

    test('throws AppFailureException on unknown recurrence kind', () {
      expect(
        () => RecurrenceMapper.fromRowData(
          kind: 'biweekly',
          weekday: 1,
          dayOfMonth: null,
          intervalMonths: null,
          month: null,
        ),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<StorageFailure>().having(
              (f) => f.reason,
              'reason',
              contains('Corrupt recurrence kind'),
            ),
          ),
        ),
      );
    });

    test('throws AppFailureException on missing required columns for kind', () {
      // Weekly missing weekday
      expect(
        () => RecurrenceMapper.fromRowData(
          kind: 'weekly',
          weekday: null,
          dayOfMonth: null,
          intervalMonths: null,
          month: null,
        ),
        throwsA(isA<AppFailureException>()),
      );

      // Monthly missing dayOfMonth
      expect(
        () => RecurrenceMapper.fromRowData(
          kind: 'monthly',
          weekday: null,
          dayOfMonth: null,
          intervalMonths: null,
          month: null,
        ),
        throwsA(isA<AppFailureException>()),
      );

      // EveryNMonths missing intervalMonths
      expect(
        () => RecurrenceMapper.fromRowData(
          kind: 'everyNMonths',
          weekday: null,
          dayOfMonth: 15,
          intervalMonths: null,
          month: null,
        ),
        throwsA(isA<AppFailureException>()),
      );

      // Yearly missing month
      expect(
        () => RecurrenceMapper.fromRowData(
          kind: 'yearly',
          weekday: null,
          dayOfMonth: 15,
          intervalMonths: null,
          month: null,
        ),
        throwsA(isA<AppFailureException>()),
      );
    });

    test('throws AppFailureException when domain invariants are violated in database columns', () {
      // Weekly weekday out of 1..7
      expect(
        () => RecurrenceMapper.fromRowData(
          kind: 'weekly',
          weekday: 8,
          dayOfMonth: null,
          intervalMonths: null,
          month: null,
        ),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<StorageFailure>().having(
              (f) => f.reason,
              'reason',
              contains('Corrupt recurrence parameters'),
            ),
          ),
        ),
      );

      // Monthly dayOfMonth out of 1..31
      expect(
        () => RecurrenceMapper.fromRowData(
          kind: 'monthly',
          weekday: null,
          dayOfMonth: 32,
          intervalMonths: null,
          month: null,
        ),
        throwsA(isA<AppFailureException>()),
      );

      // EveryNMonths interval < 2
      expect(
        () => RecurrenceMapper.fromRowData(
          kind: 'everyNMonths',
          weekday: null,
          dayOfMonth: 10,
          intervalMonths: 1,
          month: null,
        ),
        throwsA(isA<AppFailureException>()),
      );

      // Yearly month out of 1..12
      expect(
        () => RecurrenceMapper.fromRowData(
          kind: 'yearly',
          weekday: null,
          dayOfMonth: 10,
          intervalMonths: null,
          month: 13,
        ),
        throwsA(isA<AppFailureException>()),
      );
    });
  });
}
