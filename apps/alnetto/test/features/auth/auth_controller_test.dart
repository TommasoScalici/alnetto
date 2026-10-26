import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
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

    test('signInWithGoogle authenticates user with Google provider and persists session', () async {
      final container = ProviderContainer(
        overrides: [authStorageProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);

      final user = await container.read(authControllerProvider.notifier).signInWithGoogle();

      expect(user, isNotNull);
      expect(user?.email, equals('mario.rossi@gmail.com'));
      final state = container.read(authControllerProvider);
      expect(state.isAuthenticated, isTrue);
      expect(state.user, user);

      final persisted = await storage.loadSession();
      expect(persisted, state);
    });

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
