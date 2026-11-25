import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/data/fake_auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto/features/settings/presentation/screens/settings_screen.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('AuthController & ProfileController Synchronization', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;
    late InMemoryAuthStorage authStorage;
    late FakeNetworkConnectivityService fakeConnectivity;

    setUp(() async {
      fakeClock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      authStorage = InMemoryAuthStorage(
        initial: const AuthenticatedAuthState(user: GuestAuthUser()),
      );
      fakeConnectivity = FakeNetworkConnectivityService();
      await ensureDefaultCategoriesSeeded(store.categories);
      await ensureDefaultProfileSeeded(store.userProfiles, clock: fakeClock);
    });

    tearDown(() async {
      await fakeConnectivity.dispose();
      await store.close();
    });

    test('ProfileController link, unlink, and delete keep AuthController in sync', () async {
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(fakeClock),
          dataStoreProvider.overrideWithValue(store),
          authStorageProvider.overrideWithValue(authStorage),
          initialAuthStateProvider.overrideWithValue(
            const AuthenticatedAuthState(user: GuestAuthUser()),
          ),
          networkConnectivityServiceProvider.overrideWithValue(fakeConnectivity),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(profileControllerProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(profileControllerProvider.future);

      final profileNotifier = container.read(profileControllerProvider.notifier);

      // Link Google account -> updates BOTH ProfileController and AuthController
      final linked = await profileNotifier.signInAndLinkGoogleAccount();
      expect(linked, isTrue);
      await pumpEventQueue();

      final authLinked = container.read(authControllerProvider);
      expect(authLinked.user, isA<GoogleAuthUser>());
      expect((authLinked.user! as GoogleAuthUser).email, equals('mario.rossi@gmail.com'));
      expect(await authStorage.loadSession(), equals(authLinked));

      // Unlink Google account -> reverts BOTH ProfileController and AuthController to Guest
      await profileNotifier.unlinkGoogleAccount();
      await pumpEventQueue();

      final authUnlinked = container.read(authControllerProvider);
      expect(authUnlinked, const AuthenticatedAuthState(user: GuestAuthUser()));
      expect(await authStorage.loadSession(), equals(authUnlinked));
      expect(container.read(profileControllerProvider).value!.isGuest, isTrue);

      // Link again, then delete account & data -> resets session to Unauthenticated (WelcomeScreen)
      await profileNotifier.signInAndLinkGoogleAccount();
      await pumpEventQueue();
      expect(container.read(authControllerProvider).user, isA<GoogleAuthUser>());

      await profileNotifier.deleteAccountAndData(clearLocalData: true);
      await pumpEventQueue();

      final authAfterDelete = container.read(authControllerProvider);
      expect(authAfterDelete, const UnauthenticatedAuthState());
      expect(await authStorage.loadSession(), equals(authAfterDelete));
      expect(container.read(profileControllerProvider).value!.isGuest, isTrue);
    });

    testWidgets('SettingsScreen Google link and sign out synchronize UserProfile and AuthState', (
      tester,
    ) async {
      final fakeAuthService = FakeAuthService()
        ..defaultUser = const GoogleAuthUser(
          id: 'google-user-test-id',
          email: 'mario.rossi@gmail.com',
          displayName: 'Mario Rossi',
        );
      addTearDown(fakeAuthService.dispose);

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [authServiceProvider.overrideWithValue(fakeAuthService)],
        child: const SettingsScreen(),
      );

      final linkFinder = find.text('Collega account Google');
      await tester.scrollUntilVisible(linkFinder, 100);
      await tester.tap(linkFinder);
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(tester.element(find.byType(SettingsScreen)));

      // SettingsScreen now renders the Google user AND SQLite UserProfile + AuthController are updated
      expect(find.text('mario.rossi@gmail.com'), findsOneWidget);
      final linkedAuth = container.read(authControllerProvider);
      expect(linkedAuth.user, isA<GoogleAuthUser>());
      expect(await container.read(authStorageProvider).loadSession(), equals(linkedAuth));
      final linkedProfile = await store.userProfiles.getProfile();
      expect(linkedProfile?.isGuest, isFalse);
      expect(linkedProfile?.email, equals('mario.rossi@gmail.com'));
      expect(linkedProfile?.tier, equals(SubscriptionTier.free));
      expect(linkedProfile?.cloudSyncEnabled, isFalse);

      // Sign out via SettingsAccountCard -> Model 1 confirmation dialog ("Scollega")
      final signOutFinder = find.text('Disconnetti');
      await tester.ensureVisible(signOutFinder);
      await tester.tap(signOutFinder);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Scollega'));
      await tester.pumpAndSettle();

      expect(find.text('Accesso come Ospite'), findsOneWidget);
      final unlinkedAuth = container.read(authControllerProvider);
      expect(unlinkedAuth, const AuthenticatedAuthState(user: GuestAuthUser()));
      expect(await container.read(authStorageProvider).loadSession(), equals(unlinkedAuth));
      final guestProfile = await store.userProfiles.getProfile();
      expect(guestProfile?.isGuest, isTrue);
      expect(guestProfile?.email, isNull);
      expect(guestProfile?.cloudSyncEnabled, isFalse);
    });

    testWidgets('WelcomeScreen Google SSO links profile and updates AuthController', (
      tester,
    ) async {
      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        initialAuthState: const UnauthenticatedAuthState(),
        child: const WelcomeScreen(),
      );

      final googleFinder = find.text('Continua con Google');
      await tester.ensureVisible(googleFinder);
      await tester.tap(googleFinder);
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(tester.element(find.byType(WelcomeScreen)));
      final profile = await store.userProfiles.getProfile();
      expect(profile?.isGuest, isFalse);
      expect(profile?.email, equals('mario.rossi@gmail.com'));
      expect(profile?.tier, equals(SubscriptionTier.free));
      expect(profile?.cloudSyncEnabled, isFalse);
      final authState = container.read(authControllerProvider);
      expect(authState.user, isA<GoogleAuthUser>());
      final persistedSession = await container.read(authStorageProvider).loadSession();
      expect(persistedSession, equals(authState));
    });
  });
}
