import 'package:drift/drift.dart';

/// Monthly income overrides persistence table definition matching schema.dbml.
@TableIndex(name: 'uniq_income_override_year_month', columns: {#yearMonth}, unique: true)
class MonthlyIncomeOverrides extends Table {
  @override
  String get tableName => 'monthly_income_overrides';

  /// Stable unique identifier (UUID v4).
  TextColumn get id => text()();

  /// Format YYYY-MM.
  TextColumn get yearMonth => text().named('year_month')();

  /// Override income amount in integer minor units (cents).
  IntColumn get amountMinorUnits => integer()
      .named('amount_minor_units')
      .customConstraint('NOT NULL CHECK(amount_minor_units >= 0)')();

  /// ISO 4217 currency code (default: EUR).
  TextColumn get currencyCode => text().named('currency_code').withDefault(const Constant('EUR'))();

  /// Optional contextual notes.
  TextColumn get notes => text().nullable()();

  /// ISO-8601 creation timestamp.
  TextColumn get createdAt => text().named('created_at')();

  /// ISO-8601 update timestamp.
  TextColumn get updatedAt => text().named('updated_at')();

  @override
  Set<Column> get primaryKey => {id};
}
