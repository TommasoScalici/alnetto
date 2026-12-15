import 'package:alnetto/features/auth/data/auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_exception.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Optional callbacks overriding platform [GoogleSignIn] calls in unit tests.
@visibleForTesting
final class GoogleSignInTestHooks {
  /// Creates a [GoogleSignInTestHooks].
  const GoogleSignInTestHooks({
    this.initialize,
    this.initializeWithServerClientId,
    this.supportsAuthenticate,
    this.authenticate,
    this.signOut,
    this.disconnect,
  });

  /// Override for [GoogleSignIn.initialize].
  final Future<void> Function()? initialize;

  /// Override for [GoogleSignIn.initialize] receiving the resolved `serverClientId`.
  final Future<void> Function(String? serverClientId)? initializeWithServerClientId;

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
  FirebaseAuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    this.serverClientId,
    this.googleHooks,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  /// Optional compile-time Web OAuth client ID injected via `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`.
  static const String defaultServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  static const Duration _recentAuthThreshold = Duration(minutes: 2);
  static Future<void>? _sharedGoogleSignInInit;

  /// Clears process-wide cached initialization state in tests.
  @visibleForTesting
  static void resetSharedInitializationForTest() {
    _sharedGoogleSignInInit = null;
  }

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  /// Optional explicit Web OAuth client ID overriding [defaultServerClientId].
  final String? serverClientId;

  /// Optional Google Sign-In hooks injected in tests.
  @visibleForTesting
  final GoogleSignInTestHooks? googleHooks;

  Future<void>? _instanceInitFuture;

  String? get _effectiveServerClientId {
    final explicit = serverClientId?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    final fromEnv = defaultServerClientId.trim();
    return fromEnv.isNotEmpty ? fromEnv : null;
  }

  @override
  Stream<GoogleAuthUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map(_mapFirebaseUser);
  }

  @override
  GoogleAuthUser? get currentUser => _mapFirebaseUser(_firebaseAuth.currentUser);

  Future<void> _ensureInitialized() {
    final resolvedServerClientId = _effectiveServerClientId;
    final customInitWithId = googleHooks?.initializeWithServerClientId;
    if (customInitWithId != null) {
      return _instanceInitFuture ??= customInitWithId(resolvedServerClientId)
          .catchError((Object error, StackTrace stack) {
            _instanceInitFuture = null;
            Error.throwWithStackTrace(error, stack);
          });
    }

    final customInit = googleHooks?.initialize;
    if (customInit != null) {
      return _instanceInitFuture ??= customInit().catchError((Object error, StackTrace stack) {
        _instanceInitFuture = null;
        Error.throwWithStackTrace(error, stack);
      });
    }

    return _sharedGoogleSignInInit ??= _googleSignIn
        .initialize(serverClientId: resolvedServerClientId)
        .catchError((Object error, StackTrace stack) {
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

  Future<AuthCredential?> _obtainGoogleCredential() async {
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
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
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
    return GoogleAuthProvider.credential(idToken: idToken);
  }

  @override
  Future<GoogleAuthUser?> signInWithGoogle() async {
    try {
      final credential = await _obtainGoogleCredential();
      if (credential == null) return null;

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
  Future<bool> ensureRecentReauthentication({Clock clock = const SystemClock()}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return true;

    final lastSignIn = user.metadata.lastSignInTime;
    if (lastSignIn != null) {
      final elapsed = clock.now().toUtc().difference(lastSignIn.toUtc());
      if (!elapsed.isNegative && elapsed < _recentAuthThreshold) {
        return true;
      }
    }

    return await _reauthenticateUser(user);
  }

  Future<bool> _reauthenticateUser(User user) async {
    try {
      final credential = await _obtainGoogleCredential();
      if (credential == null) return false;
      await user.reauthenticateWithCredential(credential);
      return true;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return false;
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
  Future<void> deleteAccount() async {
    final user = _firebaseAuth.currentUser;
    if (user != null) {
      try {
        await user.delete();
      } on FirebaseAuthException catch (e) {
        if (e.code.toLowerCase() == 'requires-recent-login') {
          final reauthed = await _reauthenticateUser(user);
          if (!reauthed) {
            throw const AuthFailureException(
              reason: AuthFailureReason.requiresRecentLogin,
              code: 'requires-recent-login',
              message: 'Recent Google re-authentication is required to delete this account.',
            );
          }
          try {
            await user.delete();
          } on FirebaseAuthException catch (retryError) {
            throw _mapFirebaseAuthException(retryError);
          }
        } else {
          throw _mapFirebaseAuthException(e);
        }
      }
    }

    await disconnect();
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
      'requires-recent-login' => AuthFailureReason.requiresRecentLogin,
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
