import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Contract defining authentication operations.
abstract interface class AuthService {
  /// Stream emitting changes to the current Google authenticated user.
  Stream<GoogleAuthUser?> authStateChanges();

  /// The currently authenticated user, or `null` if none.
  GoogleAuthUser? get currentUser;

  /// Triggers Google Identity SSO sign-in.
  ///
  /// Returns the authenticated [GoogleAuthUser], or `null` if the user cancelled.
  Future<GoogleAuthUser?> signInWithGoogle();

  /// Ensures the active Firebase session was authenticated recently enough for sensitive
  /// operations (such as permanent account deletion), prompting Google re-authentication
  /// if needed.
  ///
  /// Returns `true` when the session is fresh, or `false` if the user cancelled re-auth.
  Future<bool> ensureRecentReauthentication({Clock clock = const SystemClock()});

  /// Permanently deletes the active Firebase Auth user and revokes Google authorization.
  Future<void> deleteAccount();

  /// Signs the user out from both Google and Firebase.
  Future<void> signOut();

  /// Revokes Google authorization access and signs out of Firebase.
  Future<void> disconnect();
}
