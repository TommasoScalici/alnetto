import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('AppFailure', () {
    test('NegativeAmountFailure holds fields and formats debugMessage', () {
      const failure1 = NegativeAmountFailure(attemptedCents: -500, currency: Currency.eur);
      const failure2 = NegativeAmountFailure(attemptedCents: -500, currency: Currency.eur);
      const failure3 = NegativeAmountFailure(attemptedCents: -100, currency: Currency.eur);

      expect(failure1.attemptedCents, equals(-500));
      expect(failure1.currency, equals(Currency.eur));
      expect(failure1.debugMessage, contains('-500'));
      expect(failure1.toString(), contains('NegativeAmountFailure'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failure3)));
    });

    test('InvalidDayOfMonthFailure holds fields and formats debugMessage', () {
      const failure1 = InvalidDayOfMonthFailure(attemptedDay: 32);
      const failure2 = InvalidDayOfMonthFailure(attemptedDay: 32);
      const failure3 = InvalidDayOfMonthFailure(attemptedDay: 0);

      expect(failure1.attemptedDay, equals(32));
      expect(failure1.debugMessage, contains('32'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failure3)));
    });

    test('InvalidIntervalFailure holds fields and formats debugMessage', () {
      const failure1 = InvalidIntervalFailure(attemptedInterval: 1);
      const failure2 = InvalidIntervalFailure(attemptedInterval: 1);
      const failure3 = InvalidIntervalFailure(attemptedInterval: 0);

      expect(failure1.attemptedInterval, equals(1));
      expect(failure1.debugMessage, contains('1'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failure3)));
    });

    test('InvalidWeekdayFailure holds fields and formats debugMessage', () {
      const failure1 = InvalidWeekdayFailure(attemptedWeekday: 8);
      const failure2 = InvalidWeekdayFailure(attemptedWeekday: 8);

      expect(failure1.attemptedWeekday, equals(8));
      expect(failure1.debugMessage, contains('8'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
    });

    test('InvalidMonthFailure holds fields and formats debugMessage', () {
      const failure1 = InvalidMonthFailure(attemptedMonth: 13);
      const failure2 = InvalidMonthFailure(attemptedMonth: 13);

      expect(failure1.attemptedMonth, equals(13));
      expect(failure1.debugMessage, contains('13'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
    });

    test('CurrencyMismatchFailure holds fields and formats debugMessage', () {
      const failure1 = CurrencyMismatchFailure(expectedCode: 'EUR', actualCode: 'USD');
      const failure2 = CurrencyMismatchFailure(expectedCode: 'EUR', actualCode: 'USD');
      const failure3 = CurrencyMismatchFailure(expectedCode: 'EUR', actualCode: 'GBP');

      expect(failure1.expectedCode, equals('EUR'));
      expect(failure1.actualCode, equals('USD'));
      expect(failure1.debugMessage, contains('expected EUR, but got USD'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failure3)));
    });

    test('EmptyFieldFailure holds fields and formats debugMessage', () {
      const failure1 = EmptyFieldFailure(fieldName: 'title');
      const failure2 = EmptyFieldFailure(fieldName: 'title');

      expect(failure1.fieldName, equals('title'));
      expect(failure1.debugMessage, contains('title'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
    });

    test('InvalidDateRangeFailure holds fields and formats debugMessage', () {
      final start = DateTime.utc(2026, 6);
      final end = DateTime.utc(2026, 5);
      final failure1 = InvalidDateRangeFailure(startDate: start, endDate: end);
      final failure2 = InvalidDateRangeFailure(startDate: start, endDate: end);

      expect(failure1.startDate, equals(start));
      expect(failure1.endDate, equals(end));
      expect(failure1.debugMessage, contains('cannot be before'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
    });

    test('EntityNotFoundFailure holds fields and formats debugMessage', () {
      const failure1 = EntityNotFoundFailure(entityType: 'Expense', id: 'exp-123');
      const failure2 = EntityNotFoundFailure(entityType: 'Expense', id: 'exp-123');

      expect(failure1.entityType, equals('Expense'));
      expect(failure1.id, equals('exp-123'));
      expect(failure1.debugMessage, contains('Expense with ID "exp-123" was not found'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
    });

    test('StorageFailure holds fields and formats debugMessage', () {
      const failure1 = StorageFailure(operation: 'insert', reason: 'disk full');
      const failure2 = StorageFailure(operation: 'insert', reason: 'disk full');

      expect(failure1.operation, equals('insert'));
      expect(failure1.reason, equals('disk full'));
      expect(failure1.debugMessage, contains('insert'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
    });

    test('UnexpectedFailure holds fields and formats debugMessage', () {
      const failure1 = UnexpectedFailure(message: 'unknown error');
      const failure2 = UnexpectedFailure(message: 'unknown error');

      expect(failure1.message, equals('unknown error'));
      expect(failure1.debugMessage, contains('unknown error'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
    });

    test('exhaustive pattern matching covers all AppFailure subtypes', () {
      const failures = <AppFailure>[
        NegativeAmountFailure(attemptedCents: -1, currency: Currency.eur),
        InvalidDayOfMonthFailure(attemptedDay: 32),
        InvalidIntervalFailure(attemptedInterval: 1),
        InvalidWeekdayFailure(attemptedWeekday: 8),
        InvalidMonthFailure(attemptedMonth: 13),
        CurrencyMismatchFailure(expectedCode: 'EUR', actualCode: 'USD'),
        EmptyFieldFailure(fieldName: 'title'),
        EntityNotFoundFailure(entityType: 'Expense', id: '1'),
        StorageFailure(operation: 'query', reason: 'failed'),
        UnexpectedFailure(message: 'error'),
      ];

      for (final failure in failures) {
        final description = switch (failure) {
          NegativeAmountFailure() => 'negative_amount',
          InvalidDayOfMonthFailure() => 'invalid_day',
          InvalidIntervalFailure() => 'invalid_interval',
          InvalidWeekdayFailure() => 'invalid_weekday',
          InvalidMonthFailure() => 'invalid_month',
          CurrencyMismatchFailure() => 'currency_mismatch',
          EmptyFieldFailure() => 'empty_field',
          InvalidDateRangeFailure() => 'invalid_date_range',
          EntityNotFoundFailure() => 'not_found',
          StorageFailure() => 'storage',
          UnexpectedFailure() => 'unexpected',
        };
        expect(description, isNotEmpty);
      }
    });
  });
}
