import 'dart:async';

import 'package:alnetto/features/auth/data/auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';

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
    if (shouldFailOnSignIn) {
      throw Exception('Simulated Google Sign-In network failure');
    }
    _currentUser = defaultUser;
    _controller.add(_currentUser);
    return _currentUser;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }

  /// Closes the internal broadcast stream controller.
  void dispose() {
    unawaited(_controller.close());
  }
}
