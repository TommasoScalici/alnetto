import 'dart:async';
import 'dart:io';

import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Server-authoritative metadata fetched for a linked cloud account.
@immutable
final class RemoteAccountInfo {
  /// Creates a [RemoteAccountInfo].
  const RemoteAccountInfo({required this.tier, required this.hasCloudData, this.email});

  /// Authoritative subscription tier stored on the server.
  final SubscriptionTier tier;

  /// Whether existing synced data is present on Firestore for this user.
  final bool hasCloudData;

  /// Optional email stored in the remote user profile document.
  final String? email;
}

/// Contract for bidirectional cloud data synchronization.
abstract interface class CloudSyncService {
  /// Fetches server-authoritative account metadata without mutating local data.
  Future<RemoteAccountInfo?> fetchRemoteAccountInfo({required String userId});

  /// Synchronizes local SQLite entities with remote Firestore documents.
  ///
  /// Guarantees zero data loss: local-first master with Last-Write-Wins (LWW) merge.
  Future<DateTime> sync({required UserProfile profile});

  /// Permanently deletes all remote Cloud Firestore documents belonging to [userId],
  /// including subcollections and PRO waitlist registrations.
  Future<void> deleteCloudData({required String userId});
}

/// Classifies failures thrown during cloud sync to distinguish offline retries from errors.
abstract final class CloudSyncErrorClassifier {
  /// Returns `true` when [error] represents a transient connectivity or timeout failure.
  static bool isTransientNetworkError(Object error) {
    if (error is TimeoutException || error is SocketException) return true;
    if (error is FirebaseException) {
      final code = error.code.toLowerCase();
      if (code == 'unavailable' ||
          code == 'deadline-exceeded' ||
          code == 'network-request-failed') {
        return true;
      }
    }
    final message = error.toString().toLowerCase();
    return message.contains('unavailable') ||
        message.contains('network') ||
        message.contains('connection') ||
        message.contains('timeout') ||
        message.contains('socket');
  }
}

/// Local mock/offline implementation of [CloudSyncService] for preview and testing.
final class OfflineCloudSyncService implements CloudSyncService {
  /// Creates an [OfflineCloudSyncService] with optional [clock].
  const OfflineCloudSyncService({this.clock = const SystemClock()});

  /// Monotonic clock for timestamp generation.
  final Clock clock;

  @override
  Future<RemoteAccountInfo?> fetchRemoteAccountInfo({required String userId}) async => null;

  @override
  Future<DateTime> sync({required UserProfile profile}) async {
    // Simulated fast network roundtrip for zero data-loss verification.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return clock.now();
  }

  @override
  Future<void> deleteCloudData({required String userId}) async {}
}
