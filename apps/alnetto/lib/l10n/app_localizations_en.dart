// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AlNetto';

  @override
  String get failureCategoryInUse =>
      'Cannot delete category: it is associated with one or more expenses.';

  @override
  String failureCategoryInUseWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cannot delete category: it is associated with $count expenses.',
      one: 'Cannot delete category: it is associated with 1 expense.',
    );
    return '$_temp0';
  }

  @override
  String failureCurrencyMismatch(String expectedCode, String actualCode) {
    return 'Currency mismatch: expected $expectedCode, but got $actualCode.';
  }

  @override
  String failureEmptyField(String fieldName) {
    return 'The field \"$fieldName\" cannot be empty.';
  }

  @override
  String failureEntityNotFound(String entityType, String id) {
    return '$entityType with ID \"$id\" was not found.';
  }

  @override
  String get failureInvalidDateRange => 'The end date cannot be earlier than the start date.';

  @override
  String failureInvalidDayOfMonth(int day) {
    return 'Invalid day of month: $day. It must be between 1 and 31.';
  }

  @override
  String failureInvalidInterval(int interval) {
    return 'Invalid recurrence interval: every $interval months. The interval must be at least 2 months.';
  }

  @override
  String failureInvalidMonth(int month) {
    return 'Invalid month: $month. It must be between 1 and 12.';
  }

  @override
  String failureInvalidWeekday(int weekday) {
    return 'Invalid weekday: $weekday. It must be between 1 and 7.';
  }

  @override
  String get failureNegativeAmount => 'Amount cannot be negative.';

  @override
  String failureStorage(String operation, String reason) {
    return 'Storage error during \"$operation\": $reason.';
  }

  @override
  String failureUnexpected(String message) {
    return 'An unexpected error occurred: $message.';
  }

  @override
  String get homeOpenShowcaseButton => 'Explore Design System';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navExpenses => 'Expenses';

  @override
  String get navSettings => 'Settings';

  @override
  String get notFoundActionButton => 'Back to Dashboard';

  @override
  String get notFoundDescription => 'The requested screen does not exist or has been moved.';

  @override
  String get notFoundTitle => 'Page not found';
}
