import 'package:alnetto_data/src/database/tables/expenses_table.dart';
import 'package:drift/drift.dart';

/// Expense pause intervals persistence table definition matching schema.dbml.
@TableIndex(name: 'idx_pause_intervals_expense_id', columns: {#expenseId})
class ExpensePauseIntervals extends Table {
  @override
  String get tableName => 'expense_pause_intervals';

  /// Stable unique identifier (UUID v4).
  TextColumn get id => text()();

  /// Foreign key pointing to the paused expense.
  TextColumn get expenseId =>
      text().named('expense_id').references(Expenses, #id, onDelete: KeyAction.cascade)();

  /// Calendar start date of the pause interval in ISO-8601 format (YYYY-MM-DD).
  TextColumn get pausedFrom => text().named('paused_from')();

  /// Optional calendar end/resumption date of the pause interval in ISO-8601 format (YYYY-MM-DD).
  TextColumn get pausedUntil => text().named('paused_until').nullable()();

  /// ISO-8601 creation timestamp.
  TextColumn get createdAt => text().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}
