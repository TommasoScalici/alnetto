import 'package:alnetto_domain/alnetto_domain.dart';

/// Resolution outcome when an entity exists both locally and in Firestore.
enum LocalRemoteLwwAction {
  /// Remote tombstone is newer than local edit: delete local entity.
  deleteLocal,

  /// Remote entity is newer than local entity: upsert remote entity locally.
  pullRemote,

  /// Local entity is newer or remote timestamp is missing: push local entity to Firestore.
  pushLocal,

  /// Local and remote timestamps match: no write required.
  noOp,
}

/// Resolution outcome when an entity exists in Firestore but is absent from local SQLite.
enum RemoteOnlyLwwAction {
  /// Pull the active remote document into local SQLite.
  pullRemote,

  /// Local tombstone is newer than or equal to remote edit: write tombstone to Firestore.
  pushTombstone,

  /// Remote is already tombstoned: clear the redundant local tombstone only.
  clearTombstoneOnly,

  /// Remote is already tombstoned and no local tombstone exists: do nothing.
  noOp,
}

/// Pure Last-Write-Wins (LWW) conflict resolution helpers shared across Firestore sync helpers.
abstract final class FirestoreLwwResolver {
  /// Builds the canonical UTC Firestore tombstone payload for [deletedAt].
  static Map<String, Object?> tombstonePayload(DateTime deletedAt) {
    final iso = deletedAt.toUtc().toIso8601String();
    return {'deleted_at': iso, 'updated_at': iso};
  }

  /// Resolves LWW direction when an entity exists both locally and remotely.
  static LocalRemoteLwwAction resolveLocalAndRemote({
    required DateTime localUpdatedAt,
    required DateTime? remoteUpdatedAt,
    required DateTime? remoteDeletedAt,
  }) {
    final localUtc = localUpdatedAt.toUtc();
    if (remoteDeletedAt != null) {
      final remoteEffective = (remoteUpdatedAt ?? remoteDeletedAt).toUtc();
      return remoteEffective.isAfter(localUtc)
          ? LocalRemoteLwwAction.deleteLocal
          : LocalRemoteLwwAction.pushLocal;
    }
    if (remoteUpdatedAt != null && remoteUpdatedAt.toUtc().isAfter(localUtc)) {
      return LocalRemoteLwwAction.pullRemote;
    }
    if (remoteUpdatedAt == null || localUtc.isAfter(remoteUpdatedAt.toUtc())) {
      return LocalRemoteLwwAction.pushLocal;
    }
    return LocalRemoteLwwAction.noOp;
  }

  /// Resolves LWW direction when a document exists in Firestore without a local SQLite row.
  ///
  /// Active remote documents without a local tombstone are ALWAYS pulled (`pullRemote`) rather
  /// than tombstoned, preventing offline-created items on another device from being destroyed.
  static RemoteOnlyLwwAction resolveRemoteOnly({
    required DateTime? remoteUpdatedAt,
    required DateTime? remoteDeletedAt,
    required SyncTombstone? localTombstone,
  }) {
    if (remoteDeletedAt != null) {
      return localTombstone != null
          ? RemoteOnlyLwwAction.clearTombstoneOnly
          : RemoteOnlyLwwAction.noOp;
    }
    if (localTombstone != null) {
      if (remoteUpdatedAt != null &&
          remoteUpdatedAt.toUtc().isAfter(localTombstone.deletedAt.toUtc())) {
        return RemoteOnlyLwwAction.pullRemote;
      }
      return RemoteOnlyLwwAction.pushTombstone;
    }
    return RemoteOnlyLwwAction.pullRemote;
  }
}
