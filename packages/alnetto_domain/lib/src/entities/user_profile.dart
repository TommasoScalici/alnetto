import 'package:alnetto_domain/src/ids/user_profile_id.dart';
import 'package:meta/meta.dart';

/// Subscription tier for an AlNetto user account.
enum SubscriptionTier {
  /// Free tier with local deterministic categorization and offline storage.
  free,

  /// PRO / Premium tier with Cloud AI, cloud sync, and advanced features.
  pro;

  /// Whether this tier includes PRO features.
  bool get isPro => this == pro;
}

/// Theme preference stored in the user profile.
enum ProfileThemeMode {
  /// Follows system brightness.
  system,

  /// Forces light theme.
  light,

  /// Forces dark theme.
  dark,
}

/// Domain entity representing a user profile (local guest or linked Google account).
@immutable
final class UserProfile {
  /// Creates a [UserProfile] instance.
  const UserProfile({
    required this.id,
    required this.isGuest,
    required this.tier,
    required this.themeMode,
    required this.cloudSyncEnabled,
    required this.createdAt,
    required this.updatedAt,
    this.email,
    this.displayName,
    this.photoUrl,
    this.lastSyncedAt,
  });

  /// Factory creating an initial local guest user profile.
  factory UserProfile.guest({
    required UserProfileId id,
    required DateTime now,
    ProfileThemeMode themeMode = ProfileThemeMode.system,
  }) {
    return UserProfile(
      id: id,
      isGuest: true,
      tier: SubscriptionTier.free,
      themeMode: themeMode,
      cloudSyncEnabled: false,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Unique identifier (UUID for guest, Google UID for linked account).
  final UserProfileId id;

  /// Verified email address (populated when linked with Google).
  final String? email;

  /// Display name of the user.
  final String? displayName;

  /// Avatar image URL.
  final String? photoUrl;

  /// Whether this profile operates in offline-first guest mode.
  final bool isGuest;

  /// Current subscription tier (free or pro).
  final SubscriptionTier tier;

  /// Preferred application theme mode.
  final ProfileThemeMode themeMode;

  /// Whether cloud synchronization is enabled.
  final bool cloudSyncEnabled;

  /// Monotonic timestamp of the last successful cloud synchronization.
  final DateTime? lastSyncedAt;

  /// Timestamp when the profile was first created.
  final DateTime createdAt;

  /// Timestamp when the profile was last modified.
  final DateTime updatedAt;

  /// Creates a copy with the given fields replaced.
  UserProfile copyWith({
    UserProfileId? id,
    String? email,
    bool clearEmail = false,
    String? displayName,
    bool clearDisplayName = false,
    String? photoUrl,
    bool clearPhotoUrl = false,
    bool? isGuest,
    SubscriptionTier? tier,
    ProfileThemeMode? themeMode,
    bool? cloudSyncEnabled,
    DateTime? lastSyncedAt,
    bool clearLastSyncedAt = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: clearEmail ? null : (email ?? this.email),
      displayName: clearDisplayName ? null : (displayName ?? this.displayName),
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      isGuest: isGuest ?? this.isGuest,
      tier: tier ?? this.tier,
      themeMode: themeMode ?? this.themeMode,
      cloudSyncEnabled: cloudSyncEnabled ?? this.cloudSyncEnabled,
      lastSyncedAt: clearLastSyncedAt ? null : (lastSyncedAt ?? this.lastSyncedAt),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          id == other.id &&
          email == other.email &&
          displayName == other.displayName &&
          photoUrl == other.photoUrl &&
          isGuest == other.isGuest &&
          tier == other.tier &&
          themeMode == other.themeMode &&
          cloudSyncEnabled == other.cloudSyncEnabled &&
          lastSyncedAt == other.lastSyncedAt &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    email,
    displayName,
    photoUrl,
    isGuest,
    tier,
    themeMode,
    cloudSyncEnabled,
    lastSyncedAt,
    createdAt,
    updatedAt,
  );

  @override
  String toString() =>
      'UserProfile(id: $id, email: $email, isGuest: $isGuest, tier: $tier, cloudSync: $cloudSyncEnabled)';
}
