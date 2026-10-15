import 'package:alnetto_data/src/database/tables/categories_table.dart';
import 'package:alnetto_data/src/database/tables/expenses_table.dart';
import 'package:drift/drift.dart';

/// Junction table linking Expenses and Categories with explicit ordering (schema.dbml).
@TableIndex(name: 'idx_expense_categories_category_id', columns: {#categoryId})
class ExpenseCategories extends Table {
  /// Type-safe references to target tables for drift_dev schema analysis.
  static const targetTables = (Expenses, Categories);

  @override
  String get tableName => 'expense_categories';

  /// Foreign key referencing Expenses table (cascade on delete).
  TextColumn get expenseId => text().named('expense_id')();

  /// Foreign key referencing Categories table (restrict on delete).
  TextColumn get categoryId => text().named('category_id')();

  /// Relative ordering of category: 0 = primaryCategory, 1..N = secondary categories.
  IntColumn get orderIndex =>
      integer().named('order_index').customConstraint('NOT NULL CHECK(order_index >= 0)')();

  @override
  Set<Column> get primaryKey => {expenseId, categoryId};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (expense_id) REFERENCES expenses(id) ON DELETE CASCADE',
    'FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT',
    'UNIQUE(expense_id, order_index)',
  ];
}
