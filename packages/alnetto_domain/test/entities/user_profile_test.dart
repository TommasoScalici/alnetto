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
      expect(profile.upcomingWindowDays, equals(UserProfile.defaultUpcomingWindowDays));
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
        photoUrl: 'https://example.com/avatar.png',
        isGuest: false,
        tier: SubscriptionTier.pro,
        themeMode: ProfileThemeMode.dark,
        cloudSyncEnabled: true,
        notificationsEnabled: true,
        reminderDaysBefore: 3,
        reminderHour: 10,
        reminderMinute: 30,
        baseMonthlyIncome: const Money.fromCents(250000),
        upcomingWindowDays: 14,
        lastSyncedAt: updatedTime,
        updatedAt: updatedTime,
      );

      expect(updated.displayName, equals('Mario Rossi'));
      expect(updated.email, equals('mario.rossi@example.com'));
      expect(updated.photoUrl, equals('https://example.com/avatar.png'));
      expect(updated.isGuest, isFalse);
      expect(updated.tier, equals(SubscriptionTier.pro));
      expect(updated.tier.isPro, isTrue);
      expect(updated.themeMode, equals(ProfileThemeMode.dark));
      expect(updated.cloudSyncEnabled, isTrue);
      expect(updated.notificationsEnabled, isTrue);
      expect(updated.reminderDaysBefore, equals(3));
      expect(updated.reminderHour, equals(10));
      expect(updated.reminderMinute, equals(30));
      expect(updated.baseMonthlyIncome, equals(const Money.fromCents(250000)));
      expect(updated.upcomingWindowDays, equals(14));
      expect(updated.lastSyncedAt, equals(updatedTime));
      expect(updated.updatedAt, equals(updatedTime));
      expect(updated.toString(), contains('upcomingWindowDays: 14'));
      expect(updated.toString(), contains('mario.rossi@example.com'));
    });

    test('UserProfile enforces upcomingWindowDays range via assertion', () {
      expect(
        () => UserProfile.guest(id: guestId, now: now, upcomingWindowDays: 0),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => UserProfile.guest(
          id: guestId,
          now: now,
          upcomingWindowDays: UserProfile.maxUpcomingWindowDays + 1,
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('UserProfile supports value equality, inequality and hashCode', () {
      final p1 = UserProfile.guest(id: guestId, now: now);
      final p2 = UserProfile.guest(id: guestId, now: now);
      final p3 = UserProfile.guest(id: const UserProfileId('other-id'), now: now);

      expect(p1, equals(p2));
      expect(p1.hashCode, equals(p2.hashCode));
      expect(p1, isNot(equals(p3)));
      expect(p1, isNot(equals('not-a-profile')));
    });

    test(
      'UserProfile supports telemetry consent tri-state and Analytics => Crashlytics invariant',
      () {
        final profile = UserProfile.guest(id: guestId, now: now);
        expect(profile.analyticsConsent, isNull);
        expect(profile.crashlyticsConsent, isNull);
        expect(profile.hasAnsweredTelemetryConsent, isFalse);

        // Accepting Analytics automatically enables Crashlytics.
        final bothEnabled = profile.withTelemetryConsent(analyticsConsent: true);
        expect(bothEnabled.analyticsConsent, isTrue);
        expect(bothEnabled.crashlyticsConsent, isTrue);
        expect(bothEnabled.hasAnsweredTelemetryConsent, isTrue);

        // Disabling Crashlytics automatically disables Analytics.
        final bothDisabled = bothEnabled.withTelemetryConsent(crashlyticsConsent: false);
        expect(bothDisabled.analyticsConsent, isFalse);
        expect(bothDisabled.crashlyticsConsent, isFalse);

        // Crashlytics-only is allowed with Analytics false or null.
        final crashlyticsOnly = profile.withTelemetryConsent(
          analyticsConsent: false,
          crashlyticsConsent: true,
        );
        expect(crashlyticsOnly.analyticsConsent, isFalse);
        expect(crashlyticsOnly.crashlyticsConsent, isTrue);
        expect(crashlyticsOnly.hasAnsweredTelemetryConsent, isTrue);

        // clearAnalyticsConsent / clearCrashlyticsConsent reset to null.
        final reset = bothEnabled.copyWith(
          clearAnalyticsConsent: true,
          clearCrashlyticsConsent: true,
        );
        expect(reset.analyticsConsent, isNull);
        expect(reset.crashlyticsConsent, isNull);
        expect(reset.hasAnsweredTelemetryConsent, isFalse);
      },
    );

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
