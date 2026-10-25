import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/errors/errors.dart';
import 'package:alnetto_data/src/mappers/mappers.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Drift SQLite implementation of [UserProfileRepository].
final class DriftUserProfileRepository implements UserProfileRepository {
  /// Creates a [DriftUserProfileRepository] backed by [_db] and optional [clock].
  DriftUserProfileRepository(this._db, {this.clock = const SystemClock()});

  final db.AppDatabase _db;

  /// Injected clock for deterministic timestamp generation.
  final Clock clock;

  @override
  Stream<UserProfile?> watchProfile() {
    return _db
        .select(_db.userProfiles)
        .watchSingleOrNull()
        .map((row) => row != null ? UserProfileMapper.toDomain(row) : null)
        .distinct()
        .guardPersistenceErrors(operation: 'watchProfile');
  }

  @override
  Future<UserProfile?> getProfile() {
    return runGuarded(
      operation: 'getProfile',
      action: () async {
        final row = await _db.select(_db.userProfiles).getSingleOrNull();
        return row != null ? UserProfileMapper.toDomain(row) : null;
      },
    );
  }

  @override
  Future<void> saveProfile(UserProfile profile) {
    return runGuarded(
      operation: 'saveProfile',
      action: () async {
        final now = clock.now();
        await _db.transaction(() async {
          final existing = await (_db.select(
            _db.userProfiles,
          )..where((tbl) => tbl.id.equals(profile.id.value))).getSingleOrNull();

          if (existing != null) {
            final companion = UserProfileMapper.toUpdateCompanion(
              profile,
              now: now,
              existingCreatedAt: existing.createdAt,
            );
            await (_db.update(
              _db.userProfiles,
            )..where((tbl) => tbl.id.equals(profile.id.value))).write(companion);
          } else {
            // Replace any existing row to maintain a single active user profile
            await _db.delete(_db.userProfiles).go();
            final companion = UserProfileMapper.toCompanion(profile, now: now);
            await _db.into(_db.userProfiles).insert(companion);
          }
        });
      },
    );
  }

  @override
  Future<void> deleteProfile() {
    return runGuarded(
      operation: 'deleteProfile',
      action: () async {
        await _db.delete(_db.userProfiles).go();
      },
    );
  }
}
