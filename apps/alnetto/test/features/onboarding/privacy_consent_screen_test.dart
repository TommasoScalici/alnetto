import 'package:alnetto/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:alnetto/features/onboarding/application/privacy_consent_form_controller.dart';
import 'package:alnetto/features/onboarding/presentation/screens/privacy_consent_screen.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_privacy_card.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('PrivacyConsentFormController', () {
    test('enforces Analytics => Crashlytics coupling in draft state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(privacyConsentFormControllerProvider.notifier);
      expect(
        container.read(privacyConsentFormControllerProvider),
        equals((crashlyticsEnabled: false, analyticsEnabled: false)),
      );

      // Enabling Analytics automatically enables Crashlytics.
      notifier.setAnalytics(enabled: true);
      expect(
        container.read(privacyConsentFormControllerProvider),
        equals((crashlyticsEnabled: true, analyticsEnabled: true)),
      );

      // Disabling Crashlytics automatically disables Analytics.
      notifier.setCrashlytics(enabled: false);
      expect(
        container.read(privacyConsentFormControllerProvider),
        equals((crashlyticsEnabled: false, analyticsEnabled: false)),
      );

      // Enabling Crashlytics alone leaves Analytics false.
      notifier.setCrashlytics(enabled: true);
      expect(
        container.read(privacyConsentFormControllerProvider),
        equals((crashlyticsEnabled: true, analyticsEnabled: false)),
      );
    });
  });

  group('PrivacyConsentScreen & GoRouter declarative gate', () {
    testWidgets('both checkboxes start unchecked and enforce coupling on tap', (tester) async {
      await tester.pumpAlNetto(child: const PrivacyConsentScreen());

      final crashFinder = find.byKey(const Key('telemetry_consent_crashlytics_checkbox'));
      final analyticsFinder = find.byKey(const Key('telemetry_consent_analytics_checkbox'));

      expect(tester.widget<CheckboxListTile>(crashFinder).value, isFalse);
      expect(tester.widget<CheckboxListTile>(analyticsFinder).value, isFalse);

      // Checking Analytics checks Crashlytics too.
      await tester.tap(analyticsFinder);
      await tester.pump();
      expect(tester.widget<CheckboxListTile>(analyticsFinder).value, isTrue);
      expect(tester.widget<CheckboxListTile>(crashFinder).value, isTrue);

      // Unchecking Crashlytics unchecks Analytics too.
      await tester.tap(crashFinder);
      await tester.pump();
      expect(tester.widget<CheckboxListTile>(crashFinder).value, isFalse);
      expect(tester.widget<CheckboxListTile>(analyticsFinder).value, isFalse);
    });

    testWidgets(
      'GoRouter redirects Guest with null consents to /privacy-consent and then /dashboard',
      (tester) async {
        final clock = FakeClock(DateTime.utc(2026, 11, 26, 13));
        final store = AlNettoDataStore.inMemory(clock: clock);
        addTearDown(store.close);

        await store.userProfiles.saveProfile(
          UserProfile.guest(id: const UserProfileId('usr-guest'), now: clock.now()),
        );

        await tester.pumpAlNetto(store: store, clock: clock);

        expect(find.byType(PrivacyConsentScreen), findsOneWidget);
        expect(find.byType(DashboardScreen), findsNothing);

        await tester.tap(find.byKey(const Key('telemetry_consent_crashlytics_checkbox')));
        await tester.pump();
        final confirmButton = find.byKey(const Key('telemetry_consent_confirm_button'));
        await tester.ensureVisible(confirmButton);
        await tester.tap(confirmButton);
        await tester.pumpAndSettle();

        expect(find.byType(PrivacyConsentScreen), findsNothing);
        expect(find.byType(DashboardScreen), findsOneWidget);

        final saved = await store.userProfiles.getProfile();
        expect(saved?.crashlyticsConsent, isTrue);
        expect(saved?.analyticsConsent, isFalse);
        expect(saved?.hasAnsweredTelemetryConsent, isTrue);
      },
    );

    testWidgets('GoRouter decline button persists false/false and redirects to /dashboard', (
      tester,
    ) async {
      final clock = FakeClock(DateTime.utc(2026, 11, 26, 13));
      final store = AlNettoDataStore.inMemory(clock: clock);
      addTearDown(store.close);

      await store.userProfiles.saveProfile(
        UserProfile.guest(id: const UserProfileId('usr-guest'), now: clock.now()),
      );

      await tester.pumpAlNetto(store: store, clock: clock);

      expect(find.byType(PrivacyConsentScreen), findsOneWidget);

      await tester.tap(find.byKey(const Key('telemetry_consent_analytics_checkbox')));
      await tester.pump();
      final declineButton = find.byKey(const Key('telemetry_consent_decline_button'));
      await tester.ensureVisible(declineButton);
      await tester.tap(declineButton);
      await tester.pumpAndSettle();

      expect(find.byType(PrivacyConsentScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsOneWidget);

      final saved = await store.userProfiles.getProfile();
      expect(saved?.crashlyticsConsent, isFalse);
      expect(saved?.analyticsConsent, isFalse);
      expect(saved?.hasAnsweredTelemetryConsent, isTrue);
    });

    testWidgets('PrivacyConsentScreen and SettingsPrivacyCard meet accessibility guidelines', (
      tester,
    ) async {
      await tester.pumpAlNetto(
        child: Scaffold(
          body: SingleChildScrollView(
            child: SettingsPrivacyCard(
              crashlyticsEnabled: true,
              analyticsEnabled: false,
              onCrashlyticsChanged: (_) {},
              onAnalyticsChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.expectMeetsAccessibilityGuidelines();

      await tester.pumpAlNetto(child: const PrivacyConsentScreen());
      await tester.expectMeetsAccessibilityGuidelines();
    });
  });
}
