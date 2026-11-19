import 'package:alnetto/features/auth/data/auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_exception.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Optional callbacks overriding platform [GoogleSignIn] calls in unit tests.
@visibleForTesting
final class GoogleSignInTestHooks {
  /// Creates a [GoogleSignInTestHooks].
  const GoogleSignInTestHooks({
    this.initialize,
    this.supportsAuthenticate,
    this.authenticate,
    this.signOut,
    this.disconnect,
  });

  /// Override for [GoogleSignIn.initialize].
  final Future<void> Function()? initialize;

  /// Override for [GoogleSignIn.supportsAuthenticate].
  final bool Function()? supportsAuthenticate;

  /// Override for [GoogleSignIn.authenticate].
  final Future<GoogleSignInAccount> Function()? authenticate;

  /// Override for [GoogleSignIn.signOut].
  final Future<void> Function()? signOut;

  /// Override for [GoogleSignIn.disconnect].
  final Future<void> Function()? disconnect;
}

/// Firebase and Google Identity SSO implementation of [AuthService].
final class FirebaseAuthService implements AuthService {
  /// Creates a [FirebaseAuthService].
  FirebaseAuthService({FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn, this.googleHooks})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  static Future<void>? _sharedGoogleSignInInit;

  /// Clears process-wide cached initialization state in tests.
  @visibleForTesting
  static void resetSharedInitializationForTest() {
    _sharedGoogleSignInInit = null;
  }

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  /// Optional Google Sign-In hooks injected in tests.
  @visibleForTesting
  final GoogleSignInTestHooks? googleHooks;

  Future<void>? _instanceInitFuture;

  @override
  Stream<GoogleAuthUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map(_mapFirebaseUser);
  }

  @override
  GoogleAuthUser? get currentUser => _mapFirebaseUser(_firebaseAuth.currentUser);

  Future<void> _ensureInitialized() {
    final customInit = googleHooks?.initialize;
    if (customInit != null) {
      return _instanceInitFuture ??= customInit().catchError((Object error, StackTrace stack) {
        _instanceInitFuture = null;
        Error.throwWithStackTrace(error, stack);
      });
    }

    return _sharedGoogleSignInInit ??= _googleSignIn.initialize().catchError((
      Object error,
      StackTrace stack,
    ) {
      _sharedGoogleSignInInit = null;
      Error.throwWithStackTrace(error, stack);
    });
  }

  Future<void> _performGoogleSignOut() => googleHooks?.signOut?.call() ?? _googleSignIn.signOut();

  Future<void> _performGoogleDisconnect() =>
      googleHooks?.disconnect?.call() ?? _googleSignIn.disconnect();

  Future<GoogleSignInAccount> _performGoogleAuthenticate() =>
      googleHooks?.authenticate?.call() ?? _googleSignIn.authenticate();

  bool _checkSupportsAuthenticate() =>
      googleHooks?.supportsAuthenticate?.call() ?? _googleSignIn.supportsAuthenticate();

  @override
  Future<GoogleAuthUser?> signInWithGoogle() async {
    try {
      await _ensureInitialized();
      if (!_checkSupportsAuthenticate()) {
        throw const AuthFailureException(
          reason: AuthFailureReason.configuration,
          code: 'unsupported_authenticate',
          message: 'Interactive Google Sign-In is not supported on this platform.',
        );
      }

      GoogleSignInAccount googleAccount;
      try {
        googleAccount = await _performGoogleAuthenticate();
      } on GoogleSignInException catch (e) {
        if (e.code == GoogleSignInExceptionCode.userMismatch) {
          await _performGoogleSignOut();
          googleAccount = await _performGoogleAuthenticate();
        } else {
          rethrow;
        }
      }

      final idToken = googleAccount.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailureException(
          reason: AuthFailureReason.unknown,
          code: 'missing_id_token',
          message: 'Google authentication completed without an ID token.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final mapped = _mapFirebaseUser(userCredential.user);
      if (mapped == null) {
        throw const AuthFailureException(
          reason: AuthFailureReason.unknown,
          code: 'missing_firebase_user',
          message: 'Firebase sign-in returned no user.',
        );
      }
      return mapped;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      throw _mapGoogleSignInException(e);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } on AuthFailureException {
      rethrow;
    } on Object catch (e) {
      throw AuthFailureException(reason: AuthFailureReason.unknown, message: e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _ensureInitialized();
      await _performGoogleSignOut();
    } on Object {
      // Proceed to clear Firebase session even if platform Google Sign-In state was already empty.
    } finally {
      await _firebaseAuth.signOut();
    }
  }

  @override
  Future<void> disconnect() async {
    try {
      await _ensureInitialized();
      await _performGoogleDisconnect();
    } on Object {
      // Proceed to clear Firebase session even if Google revocation failed.
    } finally {
      await _firebaseAuth.signOut();
    }
  }

  static AuthFailureException _mapGoogleSignInException(GoogleSignInException e) {
    final reason = switch (e.code) {
      GoogleSignInExceptionCode.canceled => AuthFailureReason.canceled,
      GoogleSignInExceptionCode.interrupted => AuthFailureReason.network,
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError ||
      GoogleSignInExceptionCode.uiUnavailable => AuthFailureReason.configuration,
      GoogleSignInExceptionCode.userMismatch ||
      GoogleSignInExceptionCode.unknownError => AuthFailureReason.unknown,
    };
    return AuthFailureException(reason: reason, code: e.code.name, message: e.description);
  }

  static AuthFailureException _mapFirebaseAuthException(FirebaseAuthException e) {
    final code = e.code.toLowerCase();
    final reason = switch (code) {
      'network-request-failed' || 'too-many-requests' => AuthFailureReason.network,
      'user-disabled' ||
      'user-not-found' ||
      'invalid-credential' ||
      'account-exists-with-different-credential' => AuthFailureReason.accountUnavailable,
      'invalid-api-key' ||
      'app-not-authorized' ||
      'operation-not-allowed' => AuthFailureReason.configuration,
      _ => AuthFailureReason.unknown,
    };
    return AuthFailureException(reason: reason, code: e.code, message: e.message);
  }

  static GoogleAuthUser? _mapFirebaseUser(User? user) {
    if (user == null) return null;
    return GoogleAuthUser(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }
}
