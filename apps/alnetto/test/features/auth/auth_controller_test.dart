import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/data/fake_auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthController Tests', () {
    late InMemoryAuthStorage storage;

    setUp(() {
      storage = InMemoryAuthStorage();
    });

    test('initial state defaults to unauthenticated', () {
      final container = ProviderContainer(
        overrides: [authStorageProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);

      final state = container.read(authControllerProvider);
      expect(state, const UnauthenticatedAuthState());
      expect(state.isAuthenticated, isFalse);
      expect(state.user, isNull);
    });

    test('signInAsGuest authenticates user and persists session', () async {
      final container = ProviderContainer(
        overrides: [authStorageProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);

      await container.read(authControllerProvider.notifier).signInAsGuest();

      final state = container.read(authControllerProvider);
      expect(state.isAuthenticated, isTrue);
      expect(state.user, const GuestAuthUser());
      expect(state.user?.isGuest, isTrue);

      final persisted = await storage.loadSession();
      expect(persisted, state);
    });

    test('signOut clears authenticated session and returns to unauthenticated', () async {
      final container = ProviderContainer(
        overrides: [
          authStorageProvider.overrideWithValue(storage),
          initialAuthStateProvider.overrideWithValue(
            const AuthenticatedAuthState(user: GuestAuthUser()),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(authControllerProvider).isAuthenticated, isTrue);

      await container.read(authControllerProvider.notifier).signOut();

      final state = container.read(authControllerProvider);
      expect(state.isAuthenticated, isFalse);
      expect(state, const UnauthenticatedAuthState());

      final persisted = await storage.loadSession();
      expect(persisted, const UnauthenticatedAuthState());
    });

    test(
      'syncSessionState persists GoogleAuthUser and clears on UnauthenticatedAuthState',
      () async {
        final container = ProviderContainer(
          overrides: [authStorageProvider.overrideWithValue(storage)],
        );
        addTearDown(container.dispose);

        const googleState = AuthenticatedAuthState(
          user: GoogleAuthUser(id: 'goog-1', email: 'mario.rossi@gmail.com'),
        );
        await container.read(authControllerProvider.notifier).syncSessionState(googleState);

        expect(container.read(authControllerProvider), equals(googleState));
        expect(await storage.loadSession(), equals(googleState));

        await container
            .read(authControllerProvider.notifier)
            .syncSessionState(const UnauthenticatedAuthState());
        expect(container.read(authControllerProvider), const UnauthenticatedAuthState());
        expect(await storage.loadSession(), const UnauthenticatedAuthState());
      },
    );

    test(
      'external Firebase session revocation downgrades Google session to GuestAuthUser',
      () async {
        const googleUser = GoogleAuthUser(
          id: 'goog-123',
          email: 'user@example.com',
          displayName: 'User',
        );
        final fakeAuthService = FakeAuthService(initialUser: googleUser);
        addTearDown(fakeAuthService.dispose);

        final container = ProviderContainer(
          overrides: [
            authStorageProvider.overrideWithValue(storage),
            authServiceProvider.overrideWithValue(fakeAuthService),
            initialAuthStateProvider.overrideWithValue(
              const AuthenticatedAuthState(user: googleUser),
            ),
          ],
        );
        addTearDown(container.dispose);

        expect(container.read(authControllerProvider).user, equals(googleUser));

        // Simulate external token revocation while transition guard is inactive
        fakeAuthService.emitExternalAuthChange(null);
        await pumpEventQueue();

        expect(
          container.read(authControllerProvider),
          const AuthenticatedAuthState(user: GuestAuthUser()),
        );
      },
    );

    test(
      'transition guard suppresses authStateChanges reconciliation during explicit transition',
      () async {
        const googleUser = GoogleAuthUser(
          id: 'goog-123',
          email: 'user@example.com',
          displayName: 'User',
        );
        final fakeAuthService = FakeAuthService(initialUser: googleUser);
        addTearDown(fakeAuthService.dispose);

        final container = ProviderContainer(
          overrides: [
            authStorageProvider.overrideWithValue(storage),
            authServiceProvider.overrideWithValue(fakeAuthService),
            initialAuthStateProvider.overrideWithValue(
              const AuthenticatedAuthState(user: googleUser),
            ),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(authControllerProvider.notifier)..beginAuthTransition();
        fakeAuthService.emitExternalAuthChange(null);
        await pumpEventQueue();

        expect(container.read(authControllerProvider).user, equals(googleUser));
        notifier.endAuthTransition();
      },
    );

    test('AuthState JSON serialization supports round-trip', () {
      const guestState = AuthenticatedAuthState(user: GuestAuthUser());
      final guestJson = guestState.toJson();
      expect(AuthState.fromJson(guestJson), guestState);

      const unauthState = UnauthenticatedAuthState();
      final unauthJson = unauthState.toJson();
      expect(AuthState.fromJson(unauthJson), unauthState);

      const googleUser = GoogleAuthUser(
        id: 'goog-123',
        email: 'user@example.com',
        displayName: 'John Doe',
        photoUrl: 'https://example.com/avatar.png',
      );
      const googleState = AuthenticatedAuthState(user: googleUser);
      final googleJson = googleState.toJson();
      expect(AuthState.fromJson(googleJson), googleState);
    });
  });
}
