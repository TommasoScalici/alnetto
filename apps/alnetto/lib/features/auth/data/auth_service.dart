import 'package:alnetto/features/auth/domain/auth_state.dart';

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

  /// Signs the user out from both Google and Firebase.
  Future<void> signOut();

  /// Revokes Google authorization access and signs out of Firebase.
  Future<void> disconnect();
}
