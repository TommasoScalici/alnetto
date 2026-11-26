import 'package:meta/meta.dart';

/// Entity types tracked for delta LWW synchronization and offline deletion tombstones.
enum SyncEntityType {
  /// Recurring expense entity (`entityId` is `ExpenseId.value`).
  expense,

  /// Expense category entity (`entityId` is `CategoryId.value`).
  category,

  /// Monthly income override entity (`entityId` is canonical `YYYY-MM` from `YearMonth`).
  incomeOverride,
}

/// Persisted creation and modification timestamps for a synced local entity.
@immutable
final class EntityTimestamps {
  /// Creates an [EntityTimestamps] pair.
  const EntityTimestamps({required this.createdAt, required this.updatedAt});

  /// Timestamp when the entity was originally created.
  final DateTime createdAt;

  /// Timestamp when the entity was last modified.
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EntityTimestamps &&
          runtimeType == other.runtimeType &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(createdAt, updatedAt);

  @override
  String toString() => 'EntityTimestamps(createdAt: $createdAt, updatedAt: $updatedAt)';
}

/// Tombstone recording an offline deletion for LWW cloud synchronization.
@immutable
final class SyncTombstone {
  /// Creates a validated [SyncTombstone].
  ///
  /// Throws [ArgumentError] if [entityId] is blank.
  SyncTombstone({required this.entityType, required this.entityId, required this.deletedAt}) {
    if (entityId.trim().isEmpty) {
      throw ArgumentError.value(entityId, 'entityId', 'Tombstone entityId cannot be empty.');
    }
  }

  /// Kind of entity that was deleted.
  final SyncEntityType entityType;

  /// Stable identifier of the deleted entity.
  final String entityId;

  /// UTC timestamp when the entity was deleted locally.
  final DateTime deletedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncTombstone &&
          runtimeType == other.runtimeType &&
          entityType == other.entityType &&
          entityId == other.entityId &&
          deletedAt == other.deletedAt;

  @override
  int get hashCode => Object.hash(entityType, entityId, deletedAt);

  @override
  String toString() =>
      'SyncTombstone(entityType: $entityType, entityId: $entityId, deletedAt: $deletedAt)';
}
