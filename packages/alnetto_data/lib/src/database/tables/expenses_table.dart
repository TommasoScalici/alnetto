import 'package:drift/drift.dart';

/// Expenses persistence table definition matching schema.dbml.
@TableIndex(name: 'idx_expenses_start_date', columns: {#startDate})
@TableIndex(name: 'idx_expenses_title', columns: {#title})
@TableIndex(name: 'idx_expenses_previous_expense_id', columns: {#previousExpenseId})
class Expenses extends Table {
  @override
  String get tableName => 'expenses';

  /// Stable unique identifier (UUID v4).
  TextColumn get id => text()();

  /// Non-empty expense title / description.
  TextColumn get title => text().customConstraint('NOT NULL CHECK(length(trim(title)) > 0)')();

  /// Monetary amount in integer minor units (e.g. cents).
  IntColumn get amountMinorUnits => integer()
      .named('amount_minor_units')
      .customConstraint('NOT NULL CHECK(amount_minor_units >= 0)')();

  /// ISO 4217 currency code (default: EUR).
  TextColumn get currencyCode => text().named('currency_code').withDefault(const Constant('EUR'))();

  /// Recurrence sealed hierarchy kind: weekly | monthly | everyNMonths | yearly.
  TextColumn get recurrenceKind => text()
      .named('recurrence_kind')
      .customConstraint(
        "NOT NULL CHECK(recurrence_kind IN ('weekly', 'monthly', 'everyNMonths', 'yearly'))",
      )();

  /// Day of week (1 = Monday, 7 = Sunday) populated when recurrence_kind == 'weekly'.
  IntColumn get recurrenceWeekday => integer()
      .named('recurrence_weekday')
      .nullable()
      .customConstraint(
        'CHECK(recurrence_weekday IS NULL OR (recurrence_weekday >= 1 AND recurrence_weekday <= 7))',
      )();

  /// Day of month (1-31) populated when recurrence_kind in ('monthly', 'everyNMonths', 'yearly').
  IntColumn get recurrenceDayOfMonth => integer()
      .named('recurrence_day_of_month')
      .nullable()
      .customConstraint(
        'CHECK(recurrence_day_of_month IS NULL OR (recurrence_day_of_month >= 1 AND recurrence_day_of_month <= 31))',
      )();

  /// Interval in months (>= 2) populated when recurrence_kind == 'everyNMonths'.
  IntColumn get recurrenceIntervalMonths => integer()
      .named('recurrence_interval_months')
      .nullable()
      .customConstraint(
        'CHECK(recurrence_interval_months IS NULL OR recurrence_interval_months >= 2)',
      )();

  /// Month of year (1-12) populated when recurrence_kind == 'yearly'.
  IntColumn get recurrenceMonth => integer()
      .named('recurrence_month')
      .nullable()
      .customConstraint(
        'CHECK(recurrence_month IS NULL OR (recurrence_month >= 1 AND recurrence_month <= 12))',
      )();

  /// Calendar start date in ISO-8601 format (YYYY-MM-DD).
  TextColumn get startDate => text().named('start_date')();

  /// Optional calendar end date in ISO-8601 format (YYYY-MM-DD).
  TextColumn get endDate => text()
      .named('end_date')
      .nullable()
      .customConstraint('CHECK(end_date IS NULL OR end_date >= start_date)')();

  /// Boolean active flag (0 = active, 1 = paused).
  IntColumn get isPaused => integer()
      .named('is_paused')
      .customConstraint('NOT NULL DEFAULT 0 CHECK(is_paused IN (0, 1))')();

  /// Boolean flag: 1 (enabled) or 0 (disabled).
  IntColumn get reminderEnabled => integer()
      .named('reminder_enabled')
      .customConstraint('NOT NULL DEFAULT 1 CHECK(reminder_enabled IN (0, 1))')();

  /// Boolean flag: 0 (fixed amount) or 1 (floating/variable bill).
  IntColumn get isVariableAmount => integer()
      .named('is_variable_amount')
      .customConstraint('NOT NULL DEFAULT 0 CHECK(is_variable_amount IN (0, 1))')();

  /// Optional amount of the last received bill in integer minor units (cents).
  IntColumn get lastBilledAmountMinorUnits => integer()
      .named('last_billed_amount_minor_units')
      .nullable()
      .customConstraint(
        'CHECK(last_billed_amount_minor_units IS NULL OR last_billed_amount_minor_units >= 0)',
      )();

  /// Optional calendar date of the last received bill in ISO-8601 format (YYYY-MM-DD).
  TextColumn get lastBilledDate => text().named('last_billed_date').nullable()();

  /// Optional free-text user notes or contract details.
  TextColumn get notes => text().nullable()();

  /// Optional expense icon key override (`'none'` disables auto-detection, `null` = auto).
  TextColumn get iconKey => text().named('icon_key').nullable()();

  /// Optional identifier linking to the predecessor contract in a contract succession chain.
  TextColumn get previousExpenseId => text()
      .named('previous_expense_id')
      .nullable()
      .references(Expenses, #id, onDelete: KeyAction.setNull)();

  /// ISO-8601 creation timestamp.
  TextColumn get createdAt => text().named('created_at')();

  /// ISO-8601 update timestamp.
  TextColumn get updatedAt => text().named('updated_at')();

  @override
  Set<Column> get primaryKey => {id};
}
