import 'package:alnetto/features/auth/data/auth_service.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/data/fake_auth_service.dart';
import 'package:alnetto/features/auth/data/firebase_auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_controller.g.dart';

/// Provider exposing the active [AuthService].
///
/// In tests or preview environments where Firebase is not initialized,
/// automatically provides [FakeAuthService].
@Riverpod(keepAlive: true)
AuthService authService(Ref ref) {
  if (Firebase.apps.isEmpty) {
    return FakeAuthService();
  }
  return FirebaseAuthService();
}

/// Provider exposing the persistent storage instance for authentication sessions.
@Riverpod(keepAlive: true)
AuthStorage authStorage(Ref ref) {
  return const FileAuthStorage();
}

/// Provider supplying the pre-loaded initial authentication state upon app launch.
@Riverpod(keepAlive: true)
AuthState initialAuthState(Ref ref) {
  return const UnauthenticatedAuthState();
}

/// Controller managing user authentication state, guest mode, and sign-out.
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  AuthState build() {
    return ref.watch(initialAuthStateProvider);
  }

  /// Authenticates the user in local offline guest mode.
  Future<void> signInAsGuest() async {
    const newState = AuthenticatedAuthState(user: GuestAuthUser());
    state = newState;
    final storage = ref.read(authStorageProvider);
    await storage.saveSession(newState);
  }

  /// Clears the active session and logs out to the welcome screen.
  Future<void> signOut() async {
    final authService = ref.read(authServiceProvider);
    await authService.signOut();
    const newState = UnauthenticatedAuthState();
    state = newState;
    final storage = ref.read(authStorageProvider);
    await storage.clearSession();
  }

  /// Authenticates the user using Google Identity SSO.
  Future<GoogleAuthUser?> signInWithGoogle() async {
    final authService = ref.read(authServiceProvider);
    final user = await authService.signInWithGoogle();
    if (user != null) {
      final newState = AuthenticatedAuthState(user: user);
      state = newState;
      final storage = ref.read(authStorageProvider);
      await storage.saveSession(newState);
    }
    return user;
  }

  /// Synchronizes in-memory session state and [AuthStorage] without re-invoking SSO flows.
  Future<void> syncSessionState(AuthState newState) async {
    state = newState;
    final storage = ref.read(authStorageProvider);
    if (newState is UnauthenticatedAuthState) {
      await storage.clearSession();
    } else {
      await storage.saveSession(newState);
    }
  }
}
