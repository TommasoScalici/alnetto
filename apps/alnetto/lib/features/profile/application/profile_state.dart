import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart';

/// State of the active user profile and cloud synchronization status.
@immutable
final class ProfileState {
  /// Creates a [ProfileState] instance.
  const ProfileState({
    required this.profile,
    required this.totalExpensesCount,
    this.isSyncing = false,
    this.syncError,
  });

  /// The active user profile entity.
  final UserProfile profile;

  /// Total number of expenses currently saved on this device.
  final int totalExpensesCount;

  /// Whether a cloud synchronization task is currently executing.
  final bool isSyncing;

  /// Optional error message from the last sync attempt.
  final String? syncError;

  /// Whether cloud sync is active.
  bool get isCloudSyncEnabled => profile.cloudSyncEnabled;

  /// Whether the user is an offline guest.
  bool get isGuest => profile.isGuest;

  /// Creates a copy of [ProfileState] with optional replacements.
  ProfileState copyWith({
    UserProfile? profile,
    int? totalExpensesCount,
    bool? isSyncing,
    String? syncError,
    bool clearSyncError = false,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      totalExpensesCount: totalExpensesCount ?? this.totalExpensesCount,
      isSyncing: isSyncing ?? this.isSyncing,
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
          syncError == other.syncError;

  @override
  int get hashCode => Object.hash(profile, totalExpensesCount, isSyncing, syncError);

  @override
  String toString() =>
      'ProfileState(profile: $profile, count: $totalExpensesCount, syncing: $isSyncing)';
}
