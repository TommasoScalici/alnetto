import 'package:drift/drift.dart';

/// Categories persistence table definition matching schema.dbml.
@TableIndex(name: 'idx_categories_name', columns: {#name})
class Categories extends Table {
  @override
  String get tableName => 'categories';

  /// Stable unique identifier (UUID v4).
  TextColumn get id => text()();

  /// Trimmed non-empty category name.
  TextColumn get name => text().customConstraint('NOT NULL CHECK(length(trim(name)) > 0)')();

  /// Key identifying the Material 3 icon in the presentation layer.
  TextColumn get iconKey => text().named('icon_key')();

  /// Key identifying the semantic color token in the design system.
  TextColumn get colorKey => text().named('color_key')();

  /// Whether this category is hidden from active expense selection.
  BoolColumn get isHidden => boolean().named('is_hidden').withDefault(const Constant(false))();

  /// ISO-8601 creation timestamp.
  TextColumn get createdAt => text().named('created_at')();

  /// ISO-8601 update timestamp.
  TextColumn get updatedAt => text().named('updated_at')();

  @override
  Set<Column> get primaryKey => {id};
}
