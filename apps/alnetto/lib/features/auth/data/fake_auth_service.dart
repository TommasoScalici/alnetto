import 'dart:async';

import 'package:alnetto/features/auth/data/auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_exception.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Test and preview double implementing [AuthService].
final class FakeAuthService implements AuthService {
  /// Creates a [FakeAuthService] with optional [initialUser].
  FakeAuthService({GoogleAuthUser? initialUser}) : _currentUser = initialUser {
    if (initialUser != null) {
      _controller.add(initialUser);
    }
  }

  final _controller = StreamController<GoogleAuthUser?>.broadcast();
  GoogleAuthUser? _currentUser;

  /// Whether future [signInWithGoogle] invocations should simulate a failure.
  bool shouldFailOnSignIn = false;

  /// Whether future [signInWithGoogle] invocations should simulate user cancellation (`null`).
  bool shouldCancelOnSignIn = false;

  /// Whether future [ensureRecentReauthentication] invocations simulate user cancellation.
  bool shouldCancelReauthentication = false;

  /// Optional explicit exception thrown when calling [signInWithGoogle].
  Exception? errorToThrow;

  /// Optional explicit exception thrown when calling [ensureRecentReauthentication].
  Exception? reauthenticationErrorToThrow;

  /// Optional explicit exception thrown when calling [deleteAccount].
  Exception? deleteAccountErrorToThrow;

  /// Count of [signOut] invocations.
  int signOutCallCount = 0;

  /// Count of [disconnect] invocations.
  int disconnectCallCount = 0;

  /// Count of [ensureRecentReauthentication] invocations.
  int reauthenticateCallCount = 0;

  /// Count of [deleteAccount] invocations.
  int deleteAccountCallCount = 0;

  /// User returned on successful [signInWithGoogle].
  GoogleAuthUser defaultUser = const GoogleAuthUser(
    id: 'google-user-test-id',
    email: 'mario.rossi@gmail.com',
    displayName: 'Mario Rossi',
    photoUrl: 'https://lh3.googleusercontent.com/test-avatar',
  );

  @override
  Stream<GoogleAuthUser?> authStateChanges() => _controller.stream;

  @override
  GoogleAuthUser? get currentUser => _currentUser;

  @override
  Future<GoogleAuthUser?> signInWithGoogle() async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    if (shouldFailOnSignIn) {
      throw const AuthFailureException(
        reason: AuthFailureReason.network,
        code: 'simulated_failure',
        message: 'Simulated Google Sign-In failure',
      );
    }
    if (shouldCancelOnSignIn) {
      return null;
    }
    _currentUser = defaultUser;
    _controller.add(_currentUser);
    return _currentUser;
  }

  @override
  Future<bool> ensureRecentReauthentication({Clock clock = const SystemClock()}) async {
    reauthenticateCallCount++;
    if (reauthenticationErrorToThrow != null) {
      throw reauthenticationErrorToThrow!;
    }
    if (shouldCancelReauthentication) {
      return false;
    }
    return true;
  }

  @override
  Future<void> deleteAccount() async {
    deleteAccountCallCount++;
    if (deleteAccountErrorToThrow != null) {
      throw deleteAccountErrorToThrow!;
    }
    _currentUser = null;
    _controller.add(null);
  }

  @override
  Future<void> signOut() async {
    signOutCallCount++;
    _currentUser = null;
    _controller.add(null);
  }

  @override
  Future<void> disconnect() async {
    disconnectCallCount++;
    _currentUser = null;
    _controller.add(null);
  }

  /// Emits an external [GoogleAuthUser] change on [authStateChanges] (e.g. token revocation).
  void emitExternalAuthChange(GoogleAuthUser? user) {
    _currentUser = user;
    _controller.add(user);
  }

  /// Closes the internal broadcast stream controller.
  void dispose() {
    unawaited(_controller.close());
  }
}
