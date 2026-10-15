import 'package:drift/drift.dart';

/// Budgets persistence table definition matching schema.dbml.
@TableIndex(name: 'idx_budgets_effective_from', columns: {#effectiveFrom})
class Budgets extends Table {
  @override
  String get tableName => 'budgets';

  /// Stable unique identifier (UUID v4).
  TextColumn get id => text()();

  /// Monthly spending limit in integer minor units (e.g. cents).
  IntColumn get monthlyLimitMinorUnits => integer()
      .named('monthly_limit_minor_units')
      .customConstraint('NOT NULL CHECK(monthly_limit_minor_units >= 0)')();

  /// ISO 4217 currency code (default: EUR).
  TextColumn get currencyCode => text().named('currency_code').withDefault(const Constant('EUR'))();

  /// Calendar date from which the budget becomes effective (YYYY-MM-DD).
  TextColumn get effectiveFrom => text().named('effective_from')();

  /// Optional calendar date until which the budget remains effective (YYYY-MM-DD).
  TextColumn get effectiveTo => text()
      .named('effective_to')
      .nullable()
      .customConstraint('CHECK(effective_to IS NULL OR effective_to >= effective_from)')();

  /// ISO-8601 creation timestamp.
  TextColumn get createdAt => text().named('created_at')();

  /// ISO-8601 update timestamp.
  TextColumn get updatedAt => text().named('updated_at')();

  @override
  Set<Column> get primaryKey => {id};
}
