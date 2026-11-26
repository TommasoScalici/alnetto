import 'package:alnetto_domain/src/entities/sync_metadata.dart';

/// Repository contract for querying entity sync timestamps and offline deletion tombstones.
abstract interface class SyncMetadataRepository {
  /// Returns persisted creation and modification timestamps keyed by canonical entity ID
  /// for all rows of [entityType].
  Future<Map<String, EntityTimestamps>> getTimestamps(SyncEntityType entityType);

  /// Updates persisted [timestamps] for the entity identified by [entityType] and [entityId].
  Future<void> updateEntityTimestamps({
    required SyncEntityType entityType,
    required String entityId,
    required EntityTimestamps timestamps,
  });

  /// Returns recorded offline deletion tombstones, optionally filtered by [entityType].
  Future<List<SyncTombstone>> getTombstones({SyncEntityType? entityType});

  /// Persists or updates a deletion [tombstone] (upsert by entityType + entityId).
  Future<void> recordTombstone(SyncTombstone tombstone);

  /// Removes any tombstone matching [entityType] and [entityId].
  Future<void> removeTombstone({required SyncEntityType entityType, required String entityId});

  /// Removes all persisted tombstones (e.g. during full local wipe).
  Future<void> clearAllTombstones();

  /// Deletes tombstones whose `deletedAt` timestamp is strictly before [cutoff].
  Future<void> pruneTombstonesOlderThan(DateTime cutoff);
}
