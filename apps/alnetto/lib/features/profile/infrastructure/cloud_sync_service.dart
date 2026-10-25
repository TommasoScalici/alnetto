import 'package:alnetto_domain/alnetto_domain.dart';

/// Contract for bidirectional cloud data synchronization.
abstract interface class CloudSyncService {
  /// Synchronizes local SQLite entities with remote Firestore documents.
  ///
  /// Guarantees zero data loss: local-first master with Last-Write-Wins (LWW) merge.
  Future<DateTime> sync({required UserProfile profile});
}

/// Local mock/offline implementation of [CloudSyncService] for preview and testing.
final class OfflineCloudSyncService implements CloudSyncService {
  /// Creates an [OfflineCloudSyncService] with optional [clock].
  const OfflineCloudSyncService({this.clock = const SystemClock()});

  /// Monotonic clock for timestamp generation.
  final Clock clock;

  @override
  Future<DateTime> sync({required UserProfile profile}) async {
    // Simulated fast network roundtrip for zero data-loss verification.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return clock.now();
  }
}
