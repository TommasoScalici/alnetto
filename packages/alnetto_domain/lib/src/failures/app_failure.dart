import 'package:alnetto_domain/src/money/currency.dart';
import 'package:meta/meta.dart';

/// Sealed algebraic hierarchy representing all expected domain and application failures.
///
/// Exhaustive pattern matching guarantees that every failure is translated
/// into a user-facing localized message in the presentation layer.
@immutable
sealed class AppFailure {
  const new();

  /// A diagnostic message explaining the failure for logs and debugging.
  String get debugMessage;
}

/// Failure occurring when a negative amount is provided where positive or zero is required.
final class NegativeAmountFailure extends AppFailure {
  const new({required this.attemptedCents, required this.currency});

  final int attemptedCents;
  final Currency currency;

  @override
  String get debugMessage =>
      'Amount cannot be negative: $attemptedCents minor units ${currency.code}.';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NegativeAmountFailure &&
          runtimeType == other.runtimeType &&
          attemptedCents == other.attemptedCents &&
          currency == other.currency;

  @override
  int get hashCode => Object.hash(attemptedCents, currency);

  @override
  String toString() => 'NegativeAmountFailure($debugMessage)';
}

/// Failure occurring when day of month is outside the valid range 1..31.
final class InvalidDayOfMonthFailure extends AppFailure {
  const new({required this.attemptedDay});

  final int attemptedDay;

  @override
  String get debugMessage => 'Invalid day of month: $attemptedDay (must be between 1 and 31).';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvalidDayOfMonthFailure &&
          runtimeType == other.runtimeType &&
          attemptedDay == other.attemptedDay;

  @override
  int get hashCode => attemptedDay.hashCode;

  @override
  String toString() => 'InvalidDayOfMonthFailure($debugMessage)';
}

/// Failure occurring when an interval for EveryNMonths recurrence is less than 2.
final class InvalidIntervalFailure extends AppFailure {
  const new({required this.attemptedInterval});

  final int attemptedInterval;

  @override
  String get debugMessage => 'Invalid recurrence interval: $attemptedInterval (must be >= 2).';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvalidIntervalFailure &&
          runtimeType == other.runtimeType &&
          attemptedInterval == other.attemptedInterval;

  @override
  int get hashCode => attemptedInterval.hashCode;

  @override
  String toString() => 'InvalidIntervalFailure($debugMessage)';
}

/// Failure occurring when a weekday is outside 1..7 (Monday..Sunday).
final class InvalidWeekdayFailure extends AppFailure {
  const new({required this.attemptedWeekday});

  final int attemptedWeekday;

  @override
  String get debugMessage => 'Invalid weekday: $attemptedWeekday (must be between 1 and 7).';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvalidWeekdayFailure &&
          runtimeType == other.runtimeType &&
          attemptedWeekday == other.attemptedWeekday;

  @override
  int get hashCode => attemptedWeekday.hashCode;

  @override
  String toString() => 'InvalidWeekdayFailure($debugMessage)';
}

/// Failure occurring when a month is outside 1..12.
final class InvalidMonthFailure extends AppFailure {
  const new({required this.attemptedMonth});

  final int attemptedMonth;

  @override
  String get debugMessage => 'Invalid month: $attemptedMonth (must be between 1 and 12).';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvalidMonthFailure &&
          runtimeType == other.runtimeType &&
          attemptedMonth == other.attemptedMonth;

  @override
  int get hashCode => attemptedMonth.hashCode;

  @override
  String toString() => 'InvalidMonthFailure($debugMessage)';
}

/// Failure occurring when an operation is attempted between mismatched currencies.
final class CurrencyMismatchFailure extends AppFailure {
  const new({required this.expectedCode, required this.actualCode});

  final String expectedCode;
  final String actualCode;

  @override
  String get debugMessage => 'Currency mismatch: expected $expectedCode, but got $actualCode.';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CurrencyMismatchFailure &&
          runtimeType == other.runtimeType &&
          expectedCode == other.expectedCode &&
          actualCode == other.actualCode;

  @override
  int get hashCode => Object.hash(expectedCode, actualCode);

  @override
  String toString() => 'CurrencyMismatchFailure($debugMessage)';
}

/// Failure occurring when a required field (e.g. title, name) is empty or whitespace only.
final class EmptyFieldFailure extends AppFailure {
  const new({required this.fieldName});

  final String fieldName;

  @override
  String get debugMessage => 'Field "$fieldName" cannot be empty or blank.';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EmptyFieldFailure &&
          runtimeType == other.runtimeType &&
          fieldName == other.fieldName;

  @override
  int get hashCode => fieldName.hashCode;

  @override
  String toString() => 'EmptyFieldFailure($debugMessage)';
}

/// Failure occurring when a date interval is logically invalid (e.g. endDate is before startDate).
final class InvalidDateRangeFailure extends AppFailure {
  const new({required this.startDate, required this.endDate});

  final DateTime startDate;
  final DateTime endDate;

  @override
  String get debugMessage => 'End date ($endDate) cannot be before start date ($startDate).';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvalidDateRangeFailure &&
          runtimeType == other.runtimeType &&
          startDate == other.startDate &&
          endDate == other.endDate;

  @override
  int get hashCode => Object.hash(startDate, endDate);

  @override
  String toString() => 'InvalidDateRangeFailure($debugMessage)';
}

/// Failure occurring when an entity is not found in the persistence store.
final class EntityNotFoundFailure extends AppFailure {
  const new({required this.entityType, required this.id});

  final String entityType;
  final String id;

  @override
  String get debugMessage => '$entityType with ID "$id" was not found.';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EntityNotFoundFailure &&
          runtimeType == other.runtimeType &&
          entityType == other.entityType &&
          id == other.id;

  @override
  int get hashCode => Object.hash(entityType, id);

  @override
  String toString() => 'EntityNotFoundFailure($debugMessage)';
}

/// Failure occurring when attempting to delete a category that is still referenced by expenses.
final class CategoryInUseFailure extends AppFailure {
  const new({required this.categoryId, this.expenseCount});

  final String categoryId;
  final int? expenseCount;

  @override
  String get debugMessage => expenseCount != null
      ? 'Category "$categoryId" cannot be deleted because it is referenced by $expenseCount expense(s).'
      : 'Category "$categoryId" cannot be deleted because it is referenced by one or more expenses.';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryInUseFailure &&
          runtimeType == other.runtimeType &&
          categoryId == other.categoryId &&
          expenseCount == other.expenseCount;

  @override
  int get hashCode => Object.hash(categoryId, expenseCount);

  @override
  String toString() => 'CategoryInUseFailure($debugMessage)';
}

/// Failure occurring when attempting to hide a category that is still referenced by active expenses.
final class CategoryCannotBeHiddenFailure extends AppFailure {
  const new({required this.categoryId, this.activeExpenseCount});

  final String categoryId;
  final int? activeExpenseCount;

  @override
  String get debugMessage => activeExpenseCount != null
      ? 'Category "$categoryId" cannot be hidden because it is referenced by $activeExpenseCount active expense(s).'
      : 'Category "$categoryId" cannot be hidden because it is referenced by active expenses.';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryCannotBeHiddenFailure &&
          runtimeType == other.runtimeType &&
          categoryId == other.categoryId &&
          activeExpenseCount == other.activeExpenseCount;

  @override
  int get hashCode => Object.hash(categoryId, activeExpenseCount);

  @override
  String toString() => 'CategoryCannotBeHiddenFailure($debugMessage)';
}

/// Failure occurring when attempting to delete or mutate an immutable system pillar category.
final class SystemCategoryImmutableFailure extends AppFailure {
  const new({required this.categoryId});

  final String categoryId;

  @override
  String get debugMessage =>
      'Category "$categoryId" is an immutable system pillar and cannot be modified or deleted.';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SystemCategoryImmutableFailure &&
          runtimeType == other.runtimeType &&
          categoryId == other.categoryId;

  @override
  int get hashCode => Object.hash(categoryId, 'SystemCategoryImmutableFailure');

  @override
  String toString() => 'SystemCategoryImmutableFailure($debugMessage)';
}

/// Failure occurring when attempting to save a category whose normalized name
/// (trimmed, case-insensitive) collides with another existing category.
final class CategoryNameAlreadyExistsFailure extends AppFailure {
  const new({required this.name});

  final String name;

  @override
  String get debugMessage => 'A category named "$name" already exists.';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryNameAlreadyExistsFailure &&
          runtimeType == other.runtimeType &&
          name == other.name;

  @override
  int get hashCode => Object.hash(name, 'CategoryNameAlreadyExistsFailure');

  @override
  String toString() => 'CategoryNameAlreadyExistsFailure($debugMessage)';
}

/// Failure occurring when a local persistence or SQLite/Drift operation fails.
final class StorageFailure extends AppFailure {
  const new({required this.operation, required this.reason, this.cause});

  final String operation;
  final String reason;
  final Object? cause;

  @override
  String get debugMessage => 'Storage operation "$operation" failed: $reason (cause: $cause).';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StorageFailure &&
          runtimeType == other.runtimeType &&
          operation == other.operation &&
          reason == other.reason;

  @override
  int get hashCode => Object.hash(operation, reason);

  @override
  String toString() => 'StorageFailure($debugMessage)';
}

/// Fallback failure for unexpected or unmapped errors.
final class UnexpectedFailure extends AppFailure {
  const new({required this.message, this.cause});

  final String message;
  final Object? cause;

  @override
  String get debugMessage => 'Unexpected failure: $message (cause: $cause).';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnexpectedFailure && runtimeType == other.runtimeType && message == other.message;

  @override
  int get hashCode => message.hashCode;

  @override
  String toString() => 'UnexpectedFailure($debugMessage)';
}
