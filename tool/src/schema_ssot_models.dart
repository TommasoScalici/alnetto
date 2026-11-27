// Value objects in tool/ have only final fields and do not depend on package:meta.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

/// Canonical representation of a database column for SSOT parity checks.
final class SchemaColumn {
  /// Creates a [SchemaColumn].
  const SchemaColumn({required this.name, required this.sqlType, required this.nullable});

  /// Column name.
  final String name;

  /// Canonical SQLite storage type (`text`, `integer`, `real`, `blob`).
  final String sqlType;

  /// Whether the column allows `NULL`.
  final bool nullable;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SchemaColumn &&
          name == other.name &&
          sqlType == other.sqlType &&
          nullable == other.nullable;

  @override
  int get hashCode => Object.hash(name, sqlType, nullable);

  @override
  String toString() => '$name $sqlType (${nullable ? 'null' : 'not null'})';
}

/// Canonical representation of a named non-unique or unique index.
final class SchemaIndex {
  /// Creates a [SchemaIndex].
  const SchemaIndex({required this.name, required this.columns, required this.isUnique});

  /// Index name.
  final String name;

  /// Ordered column names covered by the index.
  final List<String> columns;

  /// Whether the index enforces uniqueness.
  final bool isUnique;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SchemaIndex &&
          name == other.name &&
          isUnique == other.isUnique &&
          _listEquals(columns, other.columns);

  @override
  int get hashCode => Object.hash(name, isUnique, Object.hashAll(columns));

  @override
  String toString() => '$name(${columns.join(', ')})';
}

/// Canonical representation of a foreign key constraint.
final class SchemaForeignKey {
  /// Creates a [SchemaForeignKey].
  const SchemaForeignKey({
    required this.fromTable,
    required this.fromColumn,
    required this.toTable,
    required this.toColumn,
    required this.onDelete,
  });

  /// Source table containing the foreign key column.
  final String fromTable;

  /// Source column name.
  final String fromColumn;

  /// Referenced target table.
  final String toTable;

  /// Referenced target column.
  final String toColumn;

  /// Canonical `ON DELETE` action (`cascade`, `restrict`, `set_null`, `no_action`).
  final String onDelete;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SchemaForeignKey &&
          fromTable == other.fromTable &&
          fromColumn == other.fromColumn &&
          toTable == other.toTable &&
          toColumn == other.toColumn &&
          onDelete == other.onDelete;

  @override
  int get hashCode => Object.hash(fromTable, fromColumn, toTable, toColumn, onDelete);

  @override
  String toString() => '$fromTable.$fromColumn -> $toTable.$toColumn [delete: $onDelete]';
}

/// Canonical representation of a database table and its structural metadata.
final class SchemaTable {
  /// Creates a [SchemaTable].
  const SchemaTable({
    required this.name,
    required this.columns,
    required this.primaryKey,
    required this.uniqueColumnTuples,
    required this.namedIndexes,
  });

  /// Table name.
  final String name;

  /// Column definitions keyed by column name.
  final Map<String, SchemaColumn> columns;

  /// Ordered primary key column names.
  final List<String> primaryKey;

  /// Comma-joined column tuples constrained as `UNIQUE`.
  final Set<String> uniqueColumnTuples;

  /// Non-unique named indexes keyed by index name.
  final Map<String, SchemaIndex> namedIndexes;
}

/// Complete parsed database schema used for SSOT verification.
final class ParsedDatabaseSchema {
  /// Creates a [ParsedDatabaseSchema].
  const ParsedDatabaseSchema({required this.tables, required this.foreignKeys});

  /// Parsed tables keyed by table name.
  final Map<String, SchemaTable> tables;

  /// Parsed foreign keys across the schema.
  final Set<SchemaForeignKey> foreignKeys;
}

bool _listEquals(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Normalizes a Drift `moor_type` into canonical SQLite type names.
String normalizeDriftSqlType(String moorType) {
  return switch (moorType.toLowerCase()) {
    'string' || 'datetime' => 'text',
    'int' || 'bool' || 'int64' => 'integer',
    'double' || 'real' => 'real',
    'blob' => 'blob',
    final other => other,
  };
}

/// Normalizes a foreign key `ON DELETE` action across DBML and Drift formats.
String normalizeOnDeleteAction(String? action) {
  if (action == null || action.trim().isEmpty) return 'no_action';
  return switch (action.trim().toLowerCase().replaceAll('_', ' ')) {
    'cascade' => 'cascade',
    'restrict' => 'restrict',
    'set null' || 'setnull' => 'set_null',
    'no action' || 'noaction' => 'no_action',
    final other => other.replaceAll(' ', '_'),
  };
}
