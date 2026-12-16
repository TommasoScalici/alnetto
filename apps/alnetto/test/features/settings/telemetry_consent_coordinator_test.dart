import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/settings/application/telemetry_consent_coordinator.dart';
import 'package:alnetto/features/settings/infrastructure/telemetry_consent_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('TelemetryConsentCoordinator', () {
    late FakeClock clock;
    late AlNettoDataStore store;
    late FakeTelemetryConsentService fakeService;
    late ProviderContainer container;

    setUp(() {
      clock = FakeClock(DateTime.utc(2026, 11, 26, 12));
      store = AlNettoDataStore.inMemory(clock: clock);
      fakeService = FakeTelemetryConsentService();
      container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          telemetryConsentServiceProvider.overrideWithValue(fakeService),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await store.close();
    });

    testWidgets('applies persisted consent flags at startup when profile loads', (tester) async {
      final profile = UserProfile.guest(
        id: const UserProfileId('usr-1'),
        now: clock.now(),
        analyticsConsent: true,
        crashlyticsConsent: true,
      );
      await store.userProfiles.saveProfile(profile);

      await tester.pumpAlNetto(
        store: store,
        clock: clock,
        overrides: [telemetryConsentServiceProvider.overrideWithValue(fakeService)],
      );

      expect(fakeService.crashlyticsEnabled, isTrue);
      expect(fakeService.analyticsEnabled, isTrue);
    });

    test('enforces Analytics => Crashlytics invariant on saveConsent and toggles', () async {
      final profile = UserProfile.guest(id: const UserProfileId('usr-1'), now: clock.now());
      await store.userProfiles.saveProfile(profile);
      final notifier = container.read(telemetryConsentCoordinatorProvider.notifier);

      // Enabling Analytics automatically enables Crashlytics.
      await notifier.setAnalyticsConsent(enabled: true);
      var saved = await store.userProfiles.getProfile();
      expect(saved?.analyticsConsent, isTrue);
      expect(saved?.crashlyticsConsent, isTrue);
      expect(fakeService.analyticsEnabled, isTrue);
      expect(fakeService.crashlyticsEnabled, isTrue);

      // Disabling Crashlytics automatically disables Analytics.
      await notifier.setCrashlyticsConsent(enabled: false);
      saved = await store.userProfiles.getProfile();
      expect(saved?.analyticsConsent, isFalse);
      expect(saved?.crashlyticsConsent, isFalse);
      expect(fakeService.analyticsEnabled, isFalse);
      expect(fakeService.crashlyticsEnabled, isFalse);

      // Crashlytics-only leaves Analytics disabled.
      await notifier.setCrashlyticsConsent(enabled: true);
      saved = await store.userProfiles.getProfile();
      expect(saved?.crashlyticsConsent, isTrue);
      expect(saved?.analyticsConsent, isFalse);
      expect(fakeService.crashlyticsEnabled, isTrue);
      expect(fakeService.analyticsEnabled, isFalse);

      // saveConsent persists both explicitly.
      await notifier.saveConsent(crashlyticsEnabled: false, analyticsEnabled: false);
      saved = await store.userProfiles.getProfile();
      expect(saved?.hasAnsweredTelemetryConsent, isTrue);
      expect(saved?.crashlyticsConsent, isFalse);
      expect(saved?.analyticsConsent, isFalse);
    });
  });
}
