import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/widgets.dart';

/// Ergonomic extension on [BuildContext] for localized strings and failure translation.
extension AlNettoL10nContextX on BuildContext {
  /// Resolves the current [AppLocalizations] instance.
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Translates an [AppFailure] into a localized user-facing message.
  String localizeFailure(AppFailure failure) => l10n.localizeFailure(failure);
}

/// Exhaustive localizer extension translating domain [AppFailure] into user-facing text.
extension AppFailureLocalizerX on AppLocalizations {
  /// Translates [failure] into a localized message via exhaustive pattern matching.
  String localizeFailure(AppFailure failure) {
    return switch (failure) {
      NegativeAmountFailure() => failureNegativeAmount,
      InvalidDayOfMonthFailure(:final attemptedDay) => failureInvalidDayOfMonth(attemptedDay),
      InvalidIntervalFailure(:final attemptedInterval) => failureInvalidInterval(attemptedInterval),
      InvalidWeekdayFailure(:final attemptedWeekday) => failureInvalidWeekday(attemptedWeekday),
      InvalidMonthFailure(:final attemptedMonth) => failureInvalidMonth(attemptedMonth),
      CurrencyMismatchFailure(:final expectedCode, :final actualCode) => failureCurrencyMismatch(
        expectedCode,
        actualCode,
      ),
      EmptyFieldFailure(:final fieldName) => failureEmptyField(fieldName),
      InvalidDateRangeFailure() => failureInvalidDateRange,
      EntityNotFoundFailure(:final entityType, :final id) => failureEntityNotFound(entityType, id),
      CategoryInUseFailure(:final expenseCount) =>
        expenseCount != null ? failureCategoryInUseWithCount(expenseCount) : failureCategoryInUse,
      CategoryCannotBeHiddenFailure(:final activeExpenseCount) =>
        activeExpenseCount != null
            ? failureCategoryCannotBeHiddenWithCount(activeExpenseCount)
            : failureCategoryCannotBeHidden,
      SystemCategoryImmutableFailure() => failureSystemCategoryImmutable,
      CategoryNameAlreadyExistsFailure(:final name) => failureCategoryNameAlreadyExists(name),
      StorageFailure(:final operation, :final reason) => failureStorage(operation, reason),
      UnexpectedFailure(:final message) => failureUnexpected(message),
    };
  }
}

/// Standalone pure helper function translating [failure] using [l10n].
String localizeAppFailure(AppLocalizations l10n, AppFailure failure) =>
    l10n.localizeFailure(failure);

/// Safe Unicode-aware string formatting helpers for localized UI labels.
extension AlNettoStringFormattingX on String {
  /// Returns this string with its first Unicode code point converted to uppercase.
  String capitalizeFirst() {
    if (isEmpty) return this;
    final it = runes.iterator..moveNext();
    final firstChar = String.fromCharCode(it.current);
    return '${firstChar.toUpperCase()}${substring(firstChar.length)}';
  }
}
