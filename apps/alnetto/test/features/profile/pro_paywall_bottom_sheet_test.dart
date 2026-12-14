import 'dart:io';

import 'package:alnetto/app/app_info.dart';
import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/fake_auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto/features/profile/infrastructure/pro_waitlist_service.dart';
import 'package:alnetto/features/profile/presentation/widgets/pro_paywall_bottom_sheet.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('ProPaywallBottomSheet Widget Tests', () {
    late AlNettoDataStore store;
    late FakeClock clock;
    late FakeProWaitlistService waitlistService;
    late FakeNetworkConnectivityService connectivity;
    late FakeAuthService fakeAuth;

    setUp(() async {
      clock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: clock);
      waitlistService = FakeProWaitlistService(clock: clock);
      connectivity = FakeNetworkConnectivityService();
      fakeAuth = FakeAuthService()
        ..defaultUser = const GoogleAuthUser(
          id: 'uid-mario',
          email: 'mario.rossi@gmail.com',
          displayName: 'Mario Rossi',
        );
      await ensureDefaultCategoriesSeeded(store.categories);
      await ensureDefaultProfileSeeded(store.userProfiles, clock: clock);

      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.platformDispatcher.views.first.physicalSize = const Size(1080, 2400);
      binding.platformDispatcher.views.first.devicePixelRatio = 2.0;
    });

    tearDown(() async {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.platformDispatcher.views.first.resetPhysicalSize();
      binding.platformDispatcher.views.first.resetDevicePixelRatio();
      fakeAuth.dispose();
      await connectivity.dispose();
      await store.close();
    });

    Future<void> seedLinkedProfile({required SubscriptionTier tier}) async {
      final current = await store.userProfiles.getProfile();
      await store.userProfiles.saveProfile(
        current!.copyWith(
          id: const UserProfileId('uid-mario'),
          email: 'mario.rossi@gmail.com',
          displayName: 'Mario Rossi',
          isGuest: false,
          tier: tier,
          cloudSyncEnabled: tier.isPro,
        ),
      );
    }

    testWidgets('opening sheet tracks pro_paywall_viewed once for source', (tester) async {
      await tester.pumpAlNetto(
        store: store,
        clock: clock,
        connectivityService: connectivity,
        overrides: [proWaitlistServiceProvider.overrideWithValue(waitlistService)],
        child: const Scaffold(body: ProPaywallBottomSheet(source: ProPaywallSource.cloudSyncGate)),
      );

      expect(waitlistService.viewedSources, equals([ProPaywallSource.cloudSyncGate]));
      expect(find.text('In arrivo • Accesso anticipato'), findsOneWidget);
      expect(find.text('Avvisami al lancio PRO'), findsOneWidget);
    });

    testWidgets(
      'Guest links Google via SSO, writes waitlist, logs event, updates UI, and shows SnackBar',
      (tester) async {
        await tester.pumpAlNetto(
          store: store,
          clock: clock,
          connectivityService: connectivity,
          overrides: [
            authServiceProvider.overrideWithValue(fakeAuth),
            proWaitlistServiceProvider.overrideWithValue(waitlistService),
          ],
          child: const Scaffold(body: ProPaywallBottomSheet(source: ProPaywallSource.profileMenu)),
        );

        await tester.tap(find.text('Avvisami al lancio PRO'));
        await tester.pumpAndSettle();

        expect(waitlistService.entries.containsKey('uid-mario'), isTrue);
        expect(waitlistService.entries['uid-mario']!.email, 'mario.rossi@gmail.com');
        expect(waitlistService.entries['uid-mario']!.sources, equals(['profile_menu']));
        expect(waitlistService.joinedSources, equals([ProPaywallSource.profileMenu]));
        expect(find.text("Sei in lista d'attesa"), findsOneWidget);
        expect(
          find.text('Ti avviseremo su mario.rossi@gmail.com appena AlNetto PRO sarà disponibile.'),
          findsOneWidget,
        );
        expect(
          find.text('Iscrizione completata! Ti avviseremo al lancio di AlNetto PRO.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('Guest canceling Google SSO stays on paywall with zero waitlist writes', (
      tester,
    ) async {
      fakeAuth.shouldCancelOnSignIn = true;

      await tester.pumpAlNetto(
        store: store,
        clock: clock,
        connectivityService: connectivity,
        overrides: [
          authServiceProvider.overrideWithValue(fakeAuth),
          proWaitlistServiceProvider.overrideWithValue(waitlistService),
        ],
        child: const Scaffold(body: ProPaywallBottomSheet(source: ProPaywallSource.profileMenu)),
      );

      await tester.tap(find.text('Avvisami al lancio PRO'));
      await tester.pumpAndSettle();

      expect(waitlistService.entries, isEmpty);
      expect(waitlistService.joinedSources, isEmpty);
      expect(find.text('Avvisami al lancio PRO'), findsOneWidget);
      expect((await store.userProfiles.getProfile())?.isGuest, isTrue);
    });

    testWidgets('Google Free user joins waitlist directly without re-running Google SSO', (
      tester,
    ) async {
      await seedLinkedProfile(tier: SubscriptionTier.free);
      fakeAuth.shouldFailOnSignIn = true;

      await tester.pumpAlNetto(
        store: store,
        clock: clock,
        initialAuthState: const AuthenticatedAuthState(
          user: GoogleAuthUser(
            id: 'uid-mario',
            email: 'mario.rossi@gmail.com',
            displayName: 'Mario Rossi',
          ),
        ),
        connectivityService: connectivity,
        overrides: [
          authServiceProvider.overrideWithValue(fakeAuth),
          proWaitlistServiceProvider.overrideWithValue(waitlistService),
        ],
        child: const Scaffold(body: ProPaywallBottomSheet(source: ProPaywallSource.aiImportGate)),
      );

      await tester.tap(find.text('Avvisami al lancio PRO'));
      await tester.pumpAndSettle();

      expect(waitlistService.entries['uid-mario']!.sources, equals(['ai_import_gate']));
      expect(waitlistService.joinedSources, equals([ProPaywallSource.aiImportGate]));
      expect(find.text("Sei in lista d'attesa"), findsOneWidget);
    });

    testWidgets('already-joined Google Free user opens directly in waitlist confirmation state', (
      tester,
    ) async {
      await seedLinkedProfile(tier: SubscriptionTier.free);
      waitlistService = FakeProWaitlistService(
        clock: clock,
        initialEntries: {
          'uid-mario': ProWaitlistEntry(
            userId: 'uid-mario',
            email: 'mario.rossi@gmail.com',
            sources: const ['profile_menu'],
            lastSource: 'profile_menu',
            locale: 'it',
            appVersion: AppInfo.version,
            createdAt: kFixtureReferenceDate,
            updatedAt: kFixtureReferenceDate,
          ),
        },
      );

      await tester.pumpAlNetto(
        store: store,
        clock: clock,
        initialAuthState: const AuthenticatedAuthState(
          user: GoogleAuthUser(id: 'uid-mario', email: 'mario.rossi@gmail.com'),
        ),
        connectivityService: connectivity,
        overrides: [proWaitlistServiceProvider.overrideWithValue(waitlistService)],
        child: const Scaffold(body: ProPaywallBottomSheet(source: ProPaywallSource.profileMenu)),
      );

      expect(find.text("Sei in lista d'attesa"), findsOneWidget);
      expect(find.text('Chiudi'), findsOneWidget);
      expect(find.text('Avvisami al lancio PRO'), findsNothing);
    });

    testWidgets('active PRO user sees PRO Active state without waitlist join CTA', (tester) async {
      await seedLinkedProfile(tier: SubscriptionTier.pro);

      await tester.pumpAlNetto(
        store: store,
        clock: clock,
        initialAuthState: const AuthenticatedAuthState(
          user: GoogleAuthUser(id: 'uid-mario', email: 'mario.rossi@gmail.com'),
        ),
        connectivityService: connectivity,
        overrides: [proWaitlistServiceProvider.overrideWithValue(waitlistService)],
        child: const Scaffold(body: ProPaywallBottomSheet(source: ProPaywallSource.profileMenu)),
      );

      expect(find.text('Piano PRO attivo'), findsOneWidget);
      expect(find.text('Accesso PRO già attivo'), findsOneWidget);
      expect(find.text('Avvisami al lancio PRO'), findsNothing);
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(3));
      expect(waitlistService.viewedSources, isEmpty);
    });

    testWidgets('offline device and transient join errors show inline banner and allow retry', (
      tester,
    ) async {
      await seedLinkedProfile(tier: SubscriptionTier.free);
      connectivity.setConnected(isConnected: false);

      await tester.pumpAlNetto(
        store: store,
        clock: clock,
        initialAuthState: const AuthenticatedAuthState(
          user: GoogleAuthUser(id: 'uid-mario', email: 'mario.rossi@gmail.com'),
        ),
        connectivityService: connectivity,
        overrides: [
          authServiceProvider.overrideWithValue(fakeAuth),
          proWaitlistServiceProvider.overrideWithValue(waitlistService),
        ],
        child: const Scaffold(body: ProPaywallBottomSheet(source: ProPaywallSource.cloudSyncGate)),
      );

      await tester.tap(find.text('Avvisami al lancio PRO'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          "Connessione Internet necessaria per iscriverti alla lista d'attesa. Riprova quando sei online.",
        ),
        findsOneWidget,
      );
      expect(waitlistService.entries, isEmpty);

      // Come online, inject transient Firestore failure, then clear and retry successfully.
      connectivity.setConnected(isConnected: true);
      waitlistService.joinError = const SocketException('Transient network drop');

      await tester.tap(find.text('Avvisami al lancio PRO'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          "Connessione Internet necessaria per iscriverti alla lista d'attesa. Riprova quando sei online.",
        ),
        findsOneWidget,
      );
      expect(waitlistService.entries, isEmpty);

      waitlistService.joinError = null;
      await tester.tap(find.text('Avvisami al lancio PRO'));
      await tester.pumpAndSettle();
      expect(waitlistService.entries.containsKey('uid-mario'), isTrue);
      expect(find.text("Sei in lista d'attesa"), findsOneWidget);
    });

    testWidgets(
      'renders cleanly at 200% text scale without overflow and preserves >= 48dp touch targets',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpAlNetto(
          store: store,
          clock: clock,
          connectivityService: connectivity,
          overrides: [proWaitlistServiceProvider.overrideWithValue(waitlistService)],
          child: const Scaffold(body: ProPaywallBottomSheet(source: ProPaywallSource.profileMenu)),
        );

        expect(tester.takeException(), isNull);

        final closeFinder = find.ancestor(
          of: find.byIcon(Icons.close_rounded),
          matching: find.byType(IconButton),
        );
        final closeSize = tester.getSize(closeFinder);
        expect(closeSize.width, greaterThanOrEqualTo(48));
        expect(closeSize.height, greaterThanOrEqualTo(48));

        final ctaFinder = find.ancestor(
          of: find.text('Avvisami al lancio PRO'),
          matching: find.byType(FilledButton),
        );
        final ctaSize = tester.getSize(ctaFinder);
        expect(ctaSize.width, greaterThanOrEqualTo(48));
        expect(ctaSize.height, greaterThanOrEqualTo(48));
      },
    );

    testWidgets('joined user can leave waitlist and handles offline error cleanly', (tester) async {
      await seedLinkedProfile(tier: SubscriptionTier.free);
      final joinedService = FakeProWaitlistService(
        clock: clock,
        initialEntries: {
          'uid-mario': ProWaitlistEntry(
            userId: 'uid-mario',
            email: 'mario.rossi@gmail.com',
            sources: const ['profile_menu'],
            lastSource: 'profile_menu',
            locale: 'it',
            appVersion: AppInfo.version,
            createdAt: clock.now(),
            updatedAt: clock.now(),
          ),
        },
      );

      await tester.pumpAlNetto(
        store: store,
        clock: clock,
        initialAuthState: const AuthenticatedAuthState(
          user: GoogleAuthUser(id: 'uid-mario', email: 'mario.rossi@gmail.com'),
        ),
        connectivityService: connectivity,
        overrides: [proWaitlistServiceProvider.overrideWithValue(joinedService)],
        child: const Scaffold(body: ProPaywallBottomSheet(source: ProPaywallSource.profileMenu)),
      );

      final leaveButton = find.byKey(const Key('pro_paywall_leave_waitlist_button'));
      expect(leaveButton, findsOneWidget);

      connectivity.setConnected(isConnected: false);
      await tester.ensureVisible(leaveButton);
      await tester.tap(leaveButton);
      await tester.pumpAndSettle();

      expect(joinedService.entries.containsKey('uid-mario'), isTrue);
      expect(
        find.text(
          "Connessione Internet necessaria per iscriverti alla lista d'attesa. Riprova quando sei online.",
        ),
        findsOneWidget,
      );

      connectivity.setConnected(isConnected: true);
      await tester.tap(leaveButton);
      await tester.pumpAndSettle();

      expect(joinedService.entries, isEmpty);
      expect(find.text("Iscrizione alla lista d'attesa PRO annullata."), findsOneWidget);
      expect(find.text('Avvisami al lancio PRO'), findsOneWidget);
    });
  });
}
