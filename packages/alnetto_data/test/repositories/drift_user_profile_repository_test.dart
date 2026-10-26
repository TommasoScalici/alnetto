import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/repositories/drift_user_profile_repository.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  group('DriftUserProfileRepository Integration Tests', () {
    late db.AppDatabase database;
    late FakeClock clock;
    late DriftUserProfileRepository repository;

    final initialTime = DateTime.utc(2026, 10, 25, 12);
    const guestId = UserProfileId('guest-uuid-999');

    setUp(() {
      database = db.AppDatabase(NativeDatabase.memory());
      clock = FakeClock(initialTime);
      repository = DriftUserProfileRepository(database, clock: clock);
    });

    tearDown(() async {
      await database.close();
    });

    test('getProfile returns null when store is empty', () async {
      expect(await repository.getProfile(), isNull);
    });

    test('saveProfile persists new profile and getProfile retrieves it', () async {
      final profile = UserProfile.guest(id: guestId, now: initialTime);
      await repository.saveProfile(profile);

      final retrieved = await repository.getProfile();
      expect(retrieved, isNotNull);
      expect(retrieved!.id, equals(guestId));
      expect(retrieved.isGuest, isTrue);
      expect(retrieved.tier, equals(SubscriptionTier.free));
      expect(retrieved.themeMode, equals(ProfileThemeMode.system));
      expect(retrieved.cloudSyncEnabled, isFalse);
    });

    test('saveProfile updates existing profile preserving createdAt', () async {
      final profile = UserProfile.guest(id: guestId, now: initialTime);
      await repository.saveProfile(profile);

      final updateTime = DateTime.utc(2026, 10, 25, 14);
      clock.current = updateTime;

      final updated = profile.copyWith(
        displayName: 'Google User',
        email: 'user@gmail.com',
        tier: SubscriptionTier.pro,
        themeMode: ProfileThemeMode.dark,
        cloudSyncEnabled: true,
        lastSyncedAt: updateTime,
      );

      await repository.saveProfile(updated);

      final retrieved = await repository.getProfile();
      expect(retrieved, isNotNull);
      expect(retrieved!.displayName, equals('Google User'));
      expect(retrieved.email, equals('user@gmail.com'));
      expect(retrieved.tier, equals(SubscriptionTier.pro));
      expect(retrieved.themeMode, equals(ProfileThemeMode.dark));
      expect(retrieved.cloudSyncEnabled, isTrue);
      expect(retrieved.lastSyncedAt, equals(updateTime));
      expect(retrieved.createdAt, equals(initialTime));
      expect(retrieved.updatedAt, equals(updateTime));
    });

    test('watchProfile emits updates reactively', () async {
      final emitted = <UserProfile?>[];
      final subscription = repository.watchProfile().listen(emitted.add);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final profile = UserProfile.guest(id: guestId, now: initialTime);
      await repository.saveProfile(profile);

      final updated = profile.copyWith(displayName: 'Updated Name');
      await repository.saveProfile(updated);

      await repository.deleteProfile();

      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(emitted, containsAllInOrder([null, profile, updated, null]));

      await subscription.cancel();
    });

    test('deleteProfile removes active profile row', () async {
      final profile = UserProfile.guest(id: guestId, now: initialTime);
      await repository.saveProfile(profile);
      expect(await repository.getProfile(), isNotNull);

      await repository.deleteProfile();
      expect(await repository.getProfile(), isNull);
    });
  });
}
