import 'package:drift/drift.dart';

/// User profiles persistence table definition matching schema.dbml.
class UserProfiles extends Table {
  @override
  String get tableName => 'user_profiles';

  /// Stable unique identifier (UUID v4 for guest or Google UID).
  TextColumn get id => text()();

  /// Verified email address (nullable for guest).
  TextColumn get email => text().nullable()();

  /// User display name (nullable for guest).
  TextColumn get displayName => text().named('display_name').nullable()();

  /// Avatar photo URL (nullable for guest).
  TextColumn get photoUrl => text().named('photo_url').nullable()();

  /// Boolean flag: 1 (guest) or 0 (linked account).
  IntColumn get isGuest =>
      integer().named('is_guest').customConstraint('NOT NULL DEFAULT 1 CHECK(is_guest IN (0,1))')();

  /// Subscription tier: free | pro.
  TextColumn get tier =>
      text().customConstraint("NOT NULL DEFAULT 'free' CHECK(tier IN ('free', 'pro'))")();

  /// Theme preference: system | light | dark.
  TextColumn get themeMode => text()
      .named('theme_mode')
      .customConstraint(
        "NOT NULL DEFAULT 'system' CHECK(theme_mode IN ('system', 'light', 'dark'))",
      )();

  /// Boolean flag: 0 (disabled) or 1 (enabled).
  IntColumn get cloudSyncEnabled => integer()
      .named('cloud_sync_enabled')
      .customConstraint('NOT NULL DEFAULT 0 CHECK(cloud_sync_enabled IN (0,1))')();

  /// RFC 3339 timestamp of last successful sync.
  TextColumn get lastSyncedAt => text().named('last_synced_at').nullable()();

  /// ISO-8601 creation timestamp.
  TextColumn get createdAt => text().named('created_at')();

  /// ISO-8601 update timestamp.
  TextColumn get updatedAt => text().named('updated_at')();

  @override
  Set<Column> get primaryKey => {id};
}
