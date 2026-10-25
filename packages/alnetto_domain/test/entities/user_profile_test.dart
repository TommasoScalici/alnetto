import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('UserProfile Entity Tests', () {
    final now = DateTime.utc(2026, 10, 25, 12);
    const guestId = UserProfileId('guest-uuid-123');

    test('UserProfile.guest factory initializes valid default guest profile', () {
      final profile = UserProfile.guest(id: guestId, now: now);

      expect(profile.id, equals(guestId));
      expect(profile.isGuest, isTrue);
      expect(profile.email, isNull);
      expect(profile.displayName, isNull);
      expect(profile.photoUrl, isNull);
      expect(profile.tier, equals(SubscriptionTier.free));
      expect(profile.tier.isPro, isFalse);
      expect(profile.themeMode, equals(ProfileThemeMode.system));
      expect(profile.cloudSyncEnabled, isFalse);
      expect(profile.lastSyncedAt, isNull);
      expect(profile.createdAt, equals(now));
      expect(profile.updatedAt, equals(now));
    });

    test('UserProfile copyWith updates fields correctly', () {
      final profile = UserProfile.guest(id: guestId, now: now);
      final updatedTime = DateTime.utc(2026, 10, 25, 13);

      final updated = profile.copyWith(
        displayName: 'Mario Rossi',
        email: 'mario.rossi@example.com',
        tier: SubscriptionTier.pro,
        themeMode: ProfileThemeMode.dark,
        cloudSyncEnabled: true,
        lastSyncedAt: updatedTime,
        updatedAt: updatedTime,
      );

      expect(updated.displayName, equals('Mario Rossi'));
      expect(updated.email, equals('mario.rossi@example.com'));
      expect(updated.tier, equals(SubscriptionTier.pro));
      expect(updated.tier.isPro, isTrue);
      expect(updated.themeMode, equals(ProfileThemeMode.dark));
      expect(updated.cloudSyncEnabled, isTrue);
      expect(updated.lastSyncedAt, equals(updatedTime));
      expect(updated.updatedAt, equals(updatedTime));
    });

    test('UserProfile supports value equality and hashCode', () {
      final p1 = UserProfile.guest(id: guestId, now: now);
      final p2 = UserProfile.guest(id: guestId, now: now);

      expect(p1, equals(p2));
      expect(p1.hashCode, equals(p2.hashCode));
    });

    test('FakeUserProfileRepository supports get, watch, save and delete', () async {
      final repo = FakeUserProfileRepository();
      expect(await repo.getProfile(), isNull);

      final profile = UserProfile.guest(id: guestId, now: now);
      await repo.saveProfile(profile);

      expect(await repo.getProfile(), equals(profile));

      final emitted = <UserProfile?>[];
      final sub = repo.watchProfile().listen(emitted.add);

      final updated = profile.copyWith(displayName: 'Test User');
      await repo.saveProfile(updated);
      await repo.deleteProfile();

      await Future<void>.delayed(Duration.zero);
      expect(emitted, containsAllInOrder([profile, updated, null]));

      await sub.cancel();
      repo.dispose();
    });
  });
}
