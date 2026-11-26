import 'package:drift/drift.dart';

/// Offline deletion tombstones persistence table definition matching schema.dbml.
@TableIndex(name: 'idx_sync_tombstones_deleted_at', columns: {#deletedAt})
class SyncTombstones extends Table {
  @override
  String get tableName => 'sync_tombstones';

  /// Entity kind: expense | category | incomeOverride.
  TextColumn get entityType => text()
      .named('entity_type')
      .customConstraint(
        "NOT NULL CHECK(entity_type IN ('expense', 'category', 'incomeOverride'))",
      )();

  /// Stable identifier of the deleted entity (ExpenseId, CategoryId, or YYYY-MM).
  TextColumn get entityId => text().named('entity_id')();

  /// ISO-8601 UTC deletion timestamp for LWW conflict resolution.
  TextColumn get deletedAt => text().named('deleted_at')();

  @override
  Set<Column> get primaryKey => {entityType, entityId};
}
