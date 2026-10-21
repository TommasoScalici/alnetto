import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_controller.g.dart';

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
    const newState = UnauthenticatedAuthState();
    state = newState;
    final storage = ref.read(authStorageProvider);
    await storage.clearSession();
  }

  /// Placeholder for future Google Identity SSO linking.
  ///
  /// TODO(auth): Connect with Google Sign-In SDK and cloud synchronization backend.
  Future<void> signInWithGoogle() async {
    // Intentionally left as a stub until backend cloud sync is integrated.
  }
}
