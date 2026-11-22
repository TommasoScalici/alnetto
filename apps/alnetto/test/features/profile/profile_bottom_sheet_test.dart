import 'package:alnetto/app/app_info.dart';
import 'package:alnetto/app/legal/external_url_launcher.dart';
import 'package:alnetto/app/legal/legal_links.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/engagement/infrastructure/fake_in_app_review_service.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/infrastructure/pro_waitlist_service.dart';
import 'package:alnetto/features/profile/presentation/widgets/pro_paywall_bottom_sheet.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_bottom_sheet.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_hero_card.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../helpers/pump_alnetto.dart';

class _FakeProfileController extends ProfileController {
  _FakeProfileController(this._state);
  ProfileState _state;
  int clearLocalDataCallCount = 0;
  int deleteAccountCallCount = 0;

  @override
  Stream<ProfileState> build() => Stream.value(_state);

  @override
  Future<void> toggleCloudSync() async {
    _state = _state.copyWith(
      profile: _state.profile.copyWith(cloudSyncEnabled: !_state.isCloudSyncEnabled),
    );
  }

  @override
  Future<void> clearLocalData() async {
    clearLocalDataCallCount++;
  }

  @override
  Future<bool> deleteAccountAndData({bool clearLocalData = false}) async {
    deleteAccountCallCount++;
    return true;
  }
}

void main() {
  final guestProfile = UserProfile(
    id: const UserProfileId('usr_guest_test'),
    isGuest: true,
    tier: SubscriptionTier.free,
    themeMode: ProfileThemeMode.system,
    cloudSyncEnabled: false,
    createdAt: kFixtureReferenceDate,
    updatedAt: kFixtureReferenceDate,
  );

  final googleProfile = UserProfile(
    id: const UserProfileId('google_123'),
    email: 'mario.rossi@gmail.com',
    displayName: 'Mario Rossi',
    isGuest: false,
    tier: SubscriptionTier.pro,
    themeMode: ProfileThemeMode.system,
    cloudSyncEnabled: true,
    lastSyncedAt: kFixtureReferenceDate,
    createdAt: kFixtureReferenceDate,
    updatedAt: kFixtureReferenceDate,
  );

  group('ProfileBottomSheet Widget Tests', () {
    Future<_FakeProfileController> pumpSheet(
      WidgetTester tester, {
      UserProfile? profile,
      int totalExpensesCount = 0,
      ExternalUrlLauncher? urlLauncher,
      List<Override> overrides = const [],
      bool wrapInScaffold = true,
    }) async {
      final controller = _FakeProfileController(
        ProfileState(profile: profile ?? guestProfile, totalExpensesCount: totalExpensesCount),
      );
      await tester.pumpAlNetto(
        urlLauncher: urlLauncher,
        overrides: [profileControllerProvider.overrideWith(() => controller), ...overrides],
        child: wrapInScaffold
            ? const Scaffold(body: ProfileBottomSheet())
            : const ProfileBottomSheet(),
      );
      return controller;
    }

    setUp(() {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.platformDispatcher.views.first.physicalSize = const Size(1080, 2400);
      binding.platformDispatcher.views.first.devicePixelRatio = 2.0;
    });

    tearDown(() {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.platformDispatcher.views.first.resetPhysicalSize();
      binding.platformDispatcher.views.first.resetDevicePixelRatio();
    });
    testWidgets('renders local guest state correctly', (tester) async {
      await pumpSheet(tester, totalExpensesCount: 5, wrapInScaffold: false);

      expect(find.text('Profilo e impostazioni'), findsOneWidget);
      expect(find.text('Ospite'), findsOneWidget);
      expect(find.text('Ospite locale'), findsOneWidget);
      expect(find.text('Dati salvati in locale su questo dispositivo'), findsOneWidget);
      expect(find.text('Sincronizzazione disattivata'), findsOneWidget);
      expect(find.text('5 spese in locale'), findsOneWidget);
      expect(find.text('Collega account Google', skipOffstage: false), findsOneWidget);
      expect(find.text('Azzera dati locali', skipOffstage: false), findsOneWidget);
    });

    testWidgets('renders linked Google account state correctly', (tester) async {
      await pumpSheet(
        tester,
        profile: googleProfile,
        totalExpensesCount: 12,
        wrapInScaffold: false,
      );

      expect(find.text('Mario Rossi'), findsOneWidget);
      expect(find.text('Account Google'), findsOneWidget);
      expect(find.text('mario.rossi@gmail.com'), findsOneWidget);
      expect(find.text('Sincronizzazione attiva'), findsOneWidget);
      expect(find.text('12 spese sincronizzate'), findsOneWidget);
      expect(find.text('Esci', skipOffstage: false), findsOneWidget);
      expect(
        find.text('Scollega il profilo Google da questo dispositivo', skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('tapping sync toggle on guest opens ProPaywallBottomSheet', (tester) async {
      final fakeWaitlist = FakeProWaitlistService();
      await pumpSheet(
        tester,
        totalExpensesCount: 2,
        overrides: [proWaitlistServiceProvider.overrideWithValue(fakeWaitlist)],
      );

      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProPaywallBottomSheet), findsOneWidget);
      expect(find.text('Avvisami al lancio PRO'), findsOneWidget);
      expect(fakeWaitlist.viewedSources, equals([ProPaywallSource.cloudSyncGate]));
    });

    testWidgets('tapping AlNetto PRO item opens ProPaywallBottomSheet', (tester) async {
      final fakeWaitlist = FakeProWaitlistService();
      await pumpSheet(
        tester,
        totalExpensesCount: 2,
        overrides: [proWaitlistServiceProvider.overrideWithValue(fakeWaitlist)],
      );

      await tester.tap(find.text('AlNetto PRO'));
      await tester.pumpAndSettle();

      expect(find.byType(ProPaywallBottomSheet), findsOneWidget);
      expect(fakeWaitlist.viewedSources, equals([ProPaywallSource.profileMenu]));
    });

    testWidgets('tapping Sign Out opens confirmation dialog', (tester) async {
      await pumpSheet(tester, profile: googleProfile, totalExpensesCount: 12);

      final signOutFinder = find.text('Esci');
      await tester.scrollUntilVisible(signOutFinder, 50, scrollable: find.byType(Scrollable).first);
      await tester.tap(signOutFinder);
      await tester.pumpAndSettle();

      expect(find.text("Scollegare l'account Google?"), findsOneWidget);
      expect(find.text('Annulla'), findsOneWidget);
      expect(find.text('Scollega'), findsOneWidget);
    });

    testWidgets(
      'Reset Local Data waits 5s countdown, wipes data, closes sheet, and shows snackbar',
      (tester) async {
        final fakeController = _FakeProfileController(
          ProfileState(profile: guestProfile, totalExpensesCount: 2),
        );

        await tester.pumpAlNetto(
          overrides: [profileControllerProvider.overrideWith(() => fakeController)],
          child: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ProfileBottomSheet.show(context),
                child: const Text('Open Profile'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Profile'));
        await tester.pumpAndSettle();

        final resetFinder = find.text('Azzera dati locali');
        await tester.scrollUntilVisible(resetFinder, 50, scrollable: find.byType(Scrollable).first);
        await tester.tap(resetFinder);
        await tester.pumpAndSettle();

        expect(find.text('Azzerare tutti i dati locali?'), findsOneWidget);
        expect(find.text('Annulla'), findsOneWidget);
        expect(find.text('Azzera dati (5s)'), findsOneWidget);

        final disabledButton = tester.widget<FilledButton>(find.byType(FilledButton));
        expect(disabledButton.onPressed, isNull);
        await tester.tap(find.text('Azzera dati (5s)'));
        await tester.pump();
        expect(fakeController.clearLocalDataCallCount, equals(0));

        for (var remaining = 4; remaining >= 1; remaining--) {
          await tester.pump(const Duration(seconds: 1));
          expect(find.text('Azzera dati (${remaining}s)'), findsOneWidget);
        }

        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Azzera dati'), findsOneWidget);

        await tester.tap(find.text('Azzera dati'));
        await tester.pumpAndSettle();

        expect(fakeController.clearLocalDataCallCount, equals(1));
        expect(find.byType(ProfileBottomSheet), findsNothing);
        expect(find.text('Tutti i dati locali sono stati azzerati.'), findsOneWidget);
      },
    );

    testWidgets(
      'Delete Account enforces 5s safety countdown before invoking deleteAccountAndData',
      (tester) async {
        final fakeController = _FakeProfileController(
          ProfileState(profile: googleProfile, totalExpensesCount: 12),
        );

        await tester.pumpAlNetto(
          overrides: [profileControllerProvider.overrideWith(() => fakeController)],
          child: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ProfileBottomSheet.show(context),
                child: const Text('Open Profile'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Profile'));
        await tester.pumpAndSettle();

        final deleteFinder = find.text('Elimina Account e Dati');
        await tester.scrollUntilVisible(
          deleteFinder,
          50,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(deleteFinder);
        await tester.pumpAndSettle();

        expect(find.text("Eliminare l'account e tutti i dati?"), findsOneWidget);
        expect(find.text('Annulla'), findsOneWidget);
        expect(find.text('Elimina tutto definitivamente (5s)'), findsOneWidget);

        final disabledButton = tester.widget<FilledButton>(find.byType(FilledButton));
        expect(disabledButton.onPressed, isNull);

        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(seconds: 1));
        }

        expect(find.text('Elimina tutto definitivamente'), findsOneWidget);
        await tester.tap(find.text('Elimina tutto definitivamente'));
        await tester.pumpAndSettle();

        expect(fakeController.deleteAccountCallCount, equals(1));
        expect(find.byType(ProfileBottomSheet), findsNothing);
      },
    );

    testWidgets('renders cleanly in 200% text scale without overflow', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final fakeController = _FakeProfileController(
        ProfileState(profile: googleProfile, totalExpensesCount: 12),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800), textScaler: TextScaler.linear(2)),
            child: Material(
              child: ProfileHeroCard(state: fakeController._state, onToggleSync: () {}),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('interactive close button satisfies >= 48x48dp touch target', (tester) async {
      await pumpSheet(tester, wrapInScaffold: false);

      final closeButtonFinder = find.ancestor(
        of: find.byIcon(Icons.close_rounded),
        matching: find.byType(IconButton),
      );
      final size = tester.getSize(closeButtonFinder);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('tapping rate app invokes InAppReviewService.openStoreListing', (tester) async {
      final fakeReview = FakeInAppReviewService();
      await pumpSheet(
        tester,
        totalExpensesCount: 5,
        wrapInScaffold: false,
        overrides: [inAppReviewServiceProvider.overrideWithValue(fakeReview)],
      );

      final rateFinder = find.text('Valuta sul Play Store');
      await tester.scrollUntilVisible(rateFinder, 50, scrollable: find.byType(Scrollable).first);
      await tester.tap(rateFinder);
      await tester.pumpAndSettle();

      expect(fakeReview.openStoreListingCallCount, equals(1));
      expect(fakeReview.metrics.hasManuallyRated, isTrue);
    });

    testWidgets('renders current app version from AppInfo.version', (tester) async {
      await pumpSheet(tester, wrapInScaffold: false);

      expect(find.text('Versione ${AppInfo.version}'), findsOneWidget);
    });

    testWidgets('opens privacy, terms, and data deletion URLs from legal section', (tester) async {
      final fakeLauncher = FakeExternalUrlLauncher();
      await pumpSheet(tester, urlLauncher: fakeLauncher);

      for (final label in const [
        'Informativa Privacy',
        'Termini di Servizio',
        'Eliminazione dati e account',
      ]) {
        final itemFinder = find.text(label);
        await tester.scrollUntilVisible(itemFinder, 50, scrollable: find.byType(Scrollable).first);
        await tester.tap(itemFinder);
        await tester.pumpAndSettle();
      }

      expect(
        fakeLauncher.openedUrls,
        equals([
          LegalLinks.privacyPolicyUri,
          LegalLinks.termsOfServiceUri,
          LegalLinks.dataDeletionUri,
        ]),
      );
    });

    testWidgets('shows localized error snackbar when opening legal link fails', (tester) async {
      final fakeLauncher = FakeExternalUrlLauncher(shouldSucceed: false);
      await pumpSheet(tester, urlLauncher: fakeLauncher);

      final itemFinder = find.text('Informativa Privacy');
      await tester.scrollUntilVisible(itemFinder, 50, scrollable: find.byType(Scrollable).first);
      await tester.tap(itemFinder);
      await tester.pumpAndSettle();

      expect(
        find.text('Impossibile aprire il link. Verifica la connessione o il browser predefinito.'),
        findsOneWidget,
      );
    });
  });
}
