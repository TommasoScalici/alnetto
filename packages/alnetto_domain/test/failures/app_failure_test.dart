import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('AppFailure', () {
    test('NegativeAmountFailure holds fields and formats debugMessage', () {
      const failure1 = NegativeAmountFailure(attemptedCents: -500, currency: Currency.eur);
      const failure2 = NegativeAmountFailure(attemptedCents: -500, currency: Currency.eur);
      const failure3 = NegativeAmountFailure(attemptedCents: -100, currency: Currency.eur);
      const failureDiffCurr = NegativeAmountFailure(attemptedCents: -500, currency: Currency.usd);

      expect(failure1.attemptedCents, equals(-500));
      expect(failure1.currency, equals(Currency.eur));
      expect(failure1.debugMessage, contains('-500'));
      expect(failure1.toString(), contains('NegativeAmountFailure'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failure3)));
      expect(failure1, isNot(equals(failureDiffCurr)));
    });

    test('InvalidDayOfMonthFailure holds fields and formats debugMessage', () {
      const failure1 = InvalidDayOfMonthFailure(attemptedDay: 32);
      const failure2 = InvalidDayOfMonthFailure(attemptedDay: 32);
      const failure3 = InvalidDayOfMonthFailure(attemptedDay: 0);

      expect(failure1.attemptedDay, equals(32));
      expect(failure1.debugMessage, contains('32'));
      expect(failure1.toString(), contains('InvalidDayOfMonthFailure'));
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
      expect(failure1.toString(), contains('InvalidIntervalFailure'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failure3)));
    });

    test('InvalidWeekdayFailure holds fields and formats debugMessage', () {
      const failure1 = InvalidWeekdayFailure(attemptedWeekday: 8);
      const failure2 = InvalidWeekdayFailure(attemptedWeekday: 8);
      const failure3 = InvalidWeekdayFailure(attemptedWeekday: 7);

      expect(failure1.attemptedWeekday, equals(8));
      expect(failure1.debugMessage, contains('8'));
      expect(failure1.toString(), contains('InvalidWeekdayFailure'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failure3)));
    });

    test('InvalidMonthFailure holds fields and formats debugMessage', () {
      const failure1 = InvalidMonthFailure(attemptedMonth: 13);
      const failure2 = InvalidMonthFailure(attemptedMonth: 13);
      const failure3 = InvalidMonthFailure(attemptedMonth: 12);

      expect(failure1.attemptedMonth, equals(13));
      expect(failure1.debugMessage, contains('13'));
      expect(failure1.toString(), contains('InvalidMonthFailure'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failure3)));
    });

    test('CurrencyMismatchFailure holds fields and formats debugMessage', () {
      const failure1 = CurrencyMismatchFailure(expectedCode: 'EUR', actualCode: 'USD');
      const failure2 = CurrencyMismatchFailure(expectedCode: 'EUR', actualCode: 'USD');
      const failure3 = CurrencyMismatchFailure(expectedCode: 'EUR', actualCode: 'GBP');
      const failure4 = CurrencyMismatchFailure(expectedCode: 'GBP', actualCode: 'USD');

      expect(failure1.expectedCode, equals('EUR'));
      expect(failure1.actualCode, equals('USD'));
      expect(failure1.debugMessage, contains('expected EUR, but got USD'));
      expect(failure1.toString(), contains('CurrencyMismatchFailure'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failure3)));
      expect(failure1, isNot(equals(failure4)));
    });

    test('EmptyFieldFailure holds fields and formats debugMessage', () {
      const failure1 = EmptyFieldFailure(fieldName: 'title');
      const failure2 = EmptyFieldFailure(fieldName: 'title');
      const failure3 = EmptyFieldFailure(fieldName: 'amount');

      expect(failure1.fieldName, equals('title'));
      expect(failure1.debugMessage, contains('title'));
      expect(failure1.toString(), contains('EmptyFieldFailure'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failure3)));
    });

    test('InvalidDateRangeFailure holds fields and formats debugMessage', () {
      final start = DateTime.utc(2026, 6);
      final end = DateTime.utc(2026, 5);
      final failure1 = InvalidDateRangeFailure(startDate: start, endDate: end);
      final failure2 = InvalidDateRangeFailure(startDate: start, endDate: end);
      final failureDiffStart = InvalidDateRangeFailure(
        startDate: DateTime.utc(2026, 7),
        endDate: end,
      );
      final failureDiffEnd = InvalidDateRangeFailure(
        startDate: start,
        endDate: DateTime.utc(2026, 4),
      );

      expect(failure1.startDate, equals(start));
      expect(failure1.endDate, equals(end));
      expect(failure1.debugMessage, contains('cannot be before'));
      expect(failure1.toString(), contains('InvalidDateRangeFailure'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failureDiffStart)));
      expect(failure1, isNot(equals(failureDiffEnd)));
    });

    test('EntityNotFoundFailure holds fields and formats debugMessage', () {
      const failure1 = EntityNotFoundFailure(entityType: 'Expense', id: 'exp-123');
      const failure2 = EntityNotFoundFailure(entityType: 'Expense', id: 'exp-123');
      const failureDiffType = EntityNotFoundFailure(entityType: 'Category', id: 'exp-123');
      const failureDiffId = EntityNotFoundFailure(entityType: 'Expense', id: 'exp-456');

      expect(failure1.entityType, equals('Expense'));
      expect(failure1.id, equals('exp-123'));
      expect(failure1.debugMessage, contains('Expense with ID "exp-123" was not found'));
      expect(failure1.toString(), contains('EntityNotFoundFailure'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failureDiffType)));
      expect(failure1, isNot(equals(failureDiffId)));
    });

    test('StorageFailure holds fields and formats debugMessage', () {
      const failure1 = StorageFailure(operation: 'insert', reason: 'disk full');
      const failure2 = StorageFailure(operation: 'insert', reason: 'disk full');
      const failureDiffOp = StorageFailure(operation: 'delete', reason: 'disk full');
      const failureDiffReason = StorageFailure(operation: 'insert', reason: 'db locked');

      expect(failure1.operation, equals('insert'));
      expect(failure1.reason, equals('disk full'));
      expect(failure1.debugMessage, contains('insert'));
      expect(failure1.toString(), contains('StorageFailure'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failureDiffOp)));
      expect(failure1, isNot(equals(failureDiffReason)));
    });

    test('UnexpectedFailure holds fields and formats debugMessage', () {
      const failure1 = UnexpectedFailure(message: 'unknown error');
      const failure2 = UnexpectedFailure(message: 'unknown error');
      const failure3 = UnexpectedFailure(message: 'other error');

      expect(failure1.message, equals('unknown error'));
      expect(failure1.debugMessage, contains('unknown error'));
      expect(failure1.toString(), contains('UnexpectedFailure'));
      expect(failure1, equals(failure2));
      expect(failure1.hashCode, equals(failure2.hashCode));
      expect(failure1, isNot(equals(failure3)));
    });

    test('CategoryInUseFailure holds fields and formats debugMessage', () {
      const failureWithCount = CategoryInUseFailure(categoryId: 'cat-1', expenseCount: 3);
      const failureSame = CategoryInUseFailure(categoryId: 'cat-1', expenseCount: 3);
      const failureNoCount = CategoryInUseFailure(categoryId: 'cat-1');
      const failureDiffCat = CategoryInUseFailure(categoryId: 'cat-2', expenseCount: 3);
      const failureDiffCount = CategoryInUseFailure(categoryId: 'cat-1', expenseCount: 5);

      expect(failureWithCount.categoryId, equals('cat-1'));
      expect(failureWithCount.expenseCount, equals(3));
      expect(
        failureWithCount.debugMessage,
        contains('cannot be deleted because it is referenced by 3 expense(s)'),
      );
      expect(
        failureNoCount.debugMessage,
        contains('cannot be deleted because it is referenced by one or more expenses'),
      );
      expect(failureWithCount.toString(), contains('CategoryInUseFailure'));
      expect(failureWithCount, equals(failureSame));
      expect(failureWithCount.hashCode, equals(failureSame.hashCode));
      expect(failureWithCount, isNot(equals(failureNoCount)));
      expect(failureWithCount, isNot(equals(failureDiffCat)));
      expect(failureWithCount, isNot(equals(failureDiffCount)));
    });

    test('CategoryCannotBeHiddenFailure holds fields and formats debugMessage', () {
      const failureWithCount = CategoryCannotBeHiddenFailure(
        categoryId: 'cat-housing',
        activeExpenseCount: 3,
      );
      const failureSame = CategoryCannotBeHiddenFailure(
        categoryId: 'cat-housing',
        activeExpenseCount: 3,
      );
      const failureNoCount = CategoryCannotBeHiddenFailure(categoryId: 'cat-housing');
      const failureDiffCat = CategoryCannotBeHiddenFailure(
        categoryId: 'cat-subs',
        activeExpenseCount: 3,
      );
      const failureDiffCount = CategoryCannotBeHiddenFailure(
        categoryId: 'cat-housing',
        activeExpenseCount: 5,
      );

      expect(failureWithCount.categoryId, equals('cat-housing'));
      expect(failureWithCount.activeExpenseCount, equals(3));
      expect(failureWithCount.debugMessage, contains('3 active expense(s)'));
      expect(failureNoCount.debugMessage, contains('active expenses'));
      expect(failureWithCount.toString(), contains('CategoryCannotBeHiddenFailure'));
      expect(failureWithCount, equals(failureSame));
      expect(failureWithCount.hashCode, equals(failureSame.hashCode));
      expect(failureWithCount, isNot(equals(failureNoCount)));
      expect(failureWithCount, isNot(equals(failureDiffCat)));
      expect(failureWithCount, isNot(equals(failureDiffCount)));
    });

    test('SystemCategoryImmutableFailure holds fields and formats debugMessage', () {
      const failure1 = SystemCategoryImmutableFailure(categoryId: 'cat-subscriptions');
      const failureSame = SystemCategoryImmutableFailure(categoryId: 'cat-subscriptions');
      const failureDiff = SystemCategoryImmutableFailure(categoryId: 'cat-leases');

      expect(failure1.categoryId, equals('cat-subscriptions'));
      expect(
        failure1.debugMessage,
        contains('is an immutable system pillar and cannot be modified or deleted'),
      );
      expect(failure1.toString(), contains('SystemCategoryImmutableFailure'));
      expect(failure1, equals(failureSame));
      expect(failure1.hashCode, equals(failureSame.hashCode));
      expect(failure1, isNot(equals(failureDiff)));
    });

    test('CategoryNameAlreadyExistsFailure holds fields and formats debugMessage', () {
      const failure1 = CategoryNameAlreadyExistsFailure(name: 'Casa');
      const failureSame = CategoryNameAlreadyExistsFailure(name: 'Casa');
      const failureDiff = CategoryNameAlreadyExistsFailure(name: 'Auto');

      expect(failure1.name, equals('Casa'));
      expect(failure1.debugMessage, contains('Casa'));
      expect(failure1.toString(), contains('CategoryNameAlreadyExistsFailure'));
      expect(failure1, equals(failureSame));
      expect(failure1.hashCode, equals(failureSame.hashCode));
      expect(failure1, isNot(equals(failureDiff)));
    });

    test('AppFailureException holds failure and supports value equality and toString', () {
      const failure = EmptyFieldFailure(fieldName: 'name');
      const otherFailure = UnexpectedFailure(message: 'oops');
      const exception1 = AppFailureException(failure);
      const exception2 = AppFailureException(failure);
      const exceptionDiff = AppFailureException(otherFailure);

      expect(exception1.failure, equals(failure));
      expect(exception1, equals(exception2));
      expect(exception1.hashCode, equals(exception2.hashCode));
      expect(exception1, isNot(equals(exceptionDiff)));
      expect(exception1.toString(), equals('AppFailureException($failure)'));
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
        CategoryInUseFailure(categoryId: 'cat-1', expenseCount: 2),
        CategoryCannotBeHiddenFailure(categoryId: 'cat-1', activeExpenseCount: 1),
        SystemCategoryImmutableFailure(categoryId: 'cat-subscriptions'),
        CategoryNameAlreadyExistsFailure(name: 'Casa'),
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
          CategoryInUseFailure() => 'category_in_use',
          CategoryCannotBeHiddenFailure() => 'category_cannot_be_hidden',
          SystemCategoryImmutableFailure() => 'system_category_immutable',
          CategoryNameAlreadyExistsFailure() => 'category_name_already_exists',
          StorageFailure() => 'storage',
          UnexpectedFailure() => 'unexpected',
        };
        expect(description, isNotEmpty);
      }
    });
  });
}
