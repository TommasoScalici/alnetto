import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart';

/// Represents the high-level synchronization state of the local database with the cloud.
enum CloudSyncStatus {
  /// Successfully synchronized with the cloud.
  synced,

  /// Cloud synchronization is currently in progress.
  syncing,

  /// Changes are saved locally and will synchronize when back online.
  offlinePending,

  /// Cloud sync is disabled by the user or running in offline guest mode.
  disabled,

  /// A non-transient error occurred during synchronization.
  error,
}

/// State of the active user profile and cloud synchronization status.
@immutable
final class ProfileState {
  /// Creates a [ProfileState] instance.
  const ProfileState({
    required this.profile,
    required this.totalExpensesCount,
    this.isSyncing = false,
    this.isOfflinePending = false,
    this.syncError,
  });

  /// The active user profile entity.
  final UserProfile profile;

  /// Total number of expenses currently saved on this device.
  final int totalExpensesCount;

  /// Whether a cloud synchronization task is currently executing.
  final bool isSyncing;

  /// Whether local changes are pending synchronization due to an offline state.
  final bool isOfflinePending;

  /// Optional error message from the last sync attempt.
  final String? syncError;

  /// Whether cloud sync is active.
  bool get isCloudSyncEnabled => profile.cloudSyncEnabled;

  /// Whether the user is an offline guest.
  bool get isGuest => profile.isGuest;

  /// The high-level cloud sync status.
  CloudSyncStatus get syncStatus {
    if (!isCloudSyncEnabled) return CloudSyncStatus.disabled;
    if (isSyncing) return CloudSyncStatus.syncing;
    if (isOfflinePending) return CloudSyncStatus.offlinePending;
    if (syncError != null) return CloudSyncStatus.error;
    return CloudSyncStatus.synced;
  }

  /// Creates a copy of [ProfileState] with optional replacements.
  ProfileState copyWith({
    UserProfile? profile,
    int? totalExpensesCount,
    bool? isSyncing,
    bool? isOfflinePending,
    String? syncError,
    bool clearSyncError = false,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      totalExpensesCount: totalExpensesCount ?? this.totalExpensesCount,
      isSyncing: isSyncing ?? this.isSyncing,
      isOfflinePending: isOfflinePending ?? this.isOfflinePending,
      syncError: clearSyncError ? null : (syncError ?? this.syncError),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProfileState &&
          profile == other.profile &&
          totalExpensesCount == other.totalExpensesCount &&
          isSyncing == other.isSyncing &&
          isOfflinePending == other.isOfflinePending &&
          syncError == other.syncError;

  @override
  int get hashCode =>
      Object.hash(profile, totalExpensesCount, isSyncing, isOfflinePending, syncError);

  @override
  String toString() =>
      'ProfileState(profile: $profile, count: $totalExpensesCount, syncing: $isSyncing, offlinePending: $isOfflinePending)';
}
