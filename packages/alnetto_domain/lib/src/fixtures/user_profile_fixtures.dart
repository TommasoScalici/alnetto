import 'package:alnetto_domain/src/entities/user_profile.dart';
import 'package:alnetto_domain/src/fixtures/reference_fixtures.dart';
import 'package:alnetto_domain/src/ids/user_profile_id.dart';

// ============================================================================
// USER PROFILE FIXTURES
// ============================================================================

/// Default guest user profile fixture.
final UserProfile kFixtureUserProfileGuest = UserProfile.guest(
  id: const UserProfileId('usr_guest_fixture'),
  now: kFixtureReferenceDate,
  notificationsEnabled: true,
  analyticsConsent: false,
  crashlyticsConsent: true,
);

/// Pro subscribed user profile fixture with custom notification settings.
final UserProfile kFixtureUserProfilePro = UserProfile(
  id: const UserProfileId('usr_pro_fixture'),
  email: 'alex.rossi@example.com',
  displayName: 'Alex Rossi',
  isGuest: false,
  tier: SubscriptionTier.pro,
  themeMode: ProfileThemeMode.system,
  cloudSyncEnabled: true,
  notificationsEnabled: true,
  reminderDaysBefore: 3,
  reminderHour: 10,
  reminderMinute: 30,
  analyticsConsent: false,
  crashlyticsConsent: true,
  createdAt: DateTime(2026),
  updatedAt: kFixtureReferenceDate,
);
