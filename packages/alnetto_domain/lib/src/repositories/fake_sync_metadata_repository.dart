import 'package:alnetto_domain/src/entities/sync_metadata.dart';
import 'package:alnetto_domain/src/repositories/sync_metadata_repository.dart';

/// Pure in-memory fake implementation of [SyncMetadataRepository] for testing.
final class FakeSyncMetadataRepository implements SyncMetadataRepository {
  final Map<SyncEntityType, Map<String, EntityTimestamps>> _timestamps = {
    for (final type in SyncEntityType.values) type: <String, EntityTimestamps>{},
  };
  final Map<(SyncEntityType, String), SyncTombstone> _tombstones = {};

  @override
  Future<Map<String, EntityTimestamps>> getTimestamps(SyncEntityType entityType) async {
    return Map.unmodifiable(_timestamps[entityType]!);
  }

  @override
  Future<void> updateEntityTimestamps({
    required SyncEntityType entityType,
    required String entityId,
    required EntityTimestamps timestamps,
  }) async {
    _timestamps[entityType]![entityId] = timestamps;
  }

  @override
  Future<List<SyncTombstone>> getTombstones({SyncEntityType? entityType}) async {
    final matching =
        _tombstones.values.where((t) => entityType == null || t.entityType == entityType).toList()
          ..sort((a, b) => a.deletedAt.compareTo(b.deletedAt));
    return List.unmodifiable(matching);
  }

  @override
  Future<void> recordTombstone(SyncTombstone tombstone) async {
    _tombstones[(tombstone.entityType, tombstone.entityId)] = tombstone;
  }

  @override
  Future<void> removeTombstone({
    required SyncEntityType entityType,
    required String entityId,
  }) async {
    _tombstones.remove((entityType, entityId));
  }

  @override
  Future<void> clearAllTombstones() async {
    _tombstones.clear();
  }

  @override
  Future<void> pruneTombstonesOlderThan(DateTime cutoff) async {
    _tombstones.removeWhere((_, tombstone) => tombstone.deletedAt.isBefore(cutoff));
  }
}
