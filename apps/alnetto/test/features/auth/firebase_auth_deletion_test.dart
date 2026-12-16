import 'package:alnetto/features/auth/data/firebase_auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_exception.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';

class _FakeGoogleSignInAuthentication extends Fake implements GoogleSignInAuthentication {
  _FakeGoogleSignInAuthentication(this.idToken);

  @override
  final String? idToken;
}

class _FakeGoogleSignInAccount extends Fake implements GoogleSignInAccount {
  _FakeGoogleSignInAccount({String? idToken = 'fresh-id-token'})
    : _auth = _FakeGoogleSignInAuthentication(idToken);

  final GoogleSignInAuthentication _auth;

  @override
  GoogleSignInAuthentication get authentication => _auth;
}

class _FakeUserMetadata extends Fake implements UserMetadata {
  _FakeUserMetadata({this.lastSignInTime});

  @override
  final DateTime? lastSignInTime;
}

class _FakeUserCredential extends Fake implements UserCredential {
  _FakeUserCredential(this.user);

  @override
  final User? user;
}

class _DeletableFakeUser extends Fake implements User {
  _DeletableFakeUser({
    required this.uid,
    required DateTime? lastSignInTime,
    this.failFirstDeleteWithRecentLogin = false,
  }) : _metadata = _FakeUserMetadata(lastSignInTime: lastSignInTime);

  @override
  final String uid;

  final _FakeUserMetadata _metadata;
  final bool failFirstDeleteWithRecentLogin;

  int deleteCalls = 0;
  int reauthCalls = 0;

  @override
  UserMetadata get metadata => _metadata;

  @override
  Future<UserCredential> reauthenticateWithCredential(AuthCredential credential) async {
    reauthCalls++;
    return _FakeUserCredential(this);
  }

  @override
  Future<void> delete() async {
    deleteCalls++;
    if (failFirstDeleteWithRecentLogin && deleteCalls == 1) {
      throw FirebaseAuthException(code: 'requires-recent-login', message: 'Login too old');
    }
  }
}

class _FakeFirebaseAuth extends Fake implements FirebaseAuth {
  _FakeFirebaseAuth({this.activeUser});

  User? activeUser;
  int signOutCalls = 0;

  @override
  Stream<User?> authStateChanges() => const Stream<User?>.empty();

  @override
  User? get currentUser => activeUser;

  @override
  Future<void> signOut() async {
    signOutCalls++;
    activeUser = null;
  }
}

class _FakeGoogleSignIn extends Fake implements GoogleSignIn;

void main() {
  group('FirebaseAuthService Account Deletion & Re-authentication', () {
    final now = DateTime.utc(2026, 6, 15, 12);

    test(
      'ensureRecentReauthentication skips Google prompt when sign-in is < 2 minutes old',
      () async {
        final user = _DeletableFakeUser(
          uid: 'uid-recent',
          lastSignInTime: now.subtract(const Duration(minutes: 1)),
        );
        var googleAuthCalls = 0;
        final service = FirebaseAuthService(
          firebaseAuth: _FakeFirebaseAuth(activeUser: user),
          googleSignIn: _FakeGoogleSignIn(),
          googleHooks: GoogleSignInTestHooks(
            initialize: () async {},
            supportsAuthenticate: () => true,
            authenticate: () async {
              googleAuthCalls++;
              return _FakeGoogleSignInAccount();
            },
          ),
        );

        final ok = await service.ensureRecentReauthentication(clock: FixedClock(now));
        expect(ok, isTrue);
        expect(googleAuthCalls, equals(0));
        expect(user.reauthCalls, equals(0));
      },
    );

    test('ensureRecentReauthentication prompts Google re-auth when sign-in is stale', () async {
      final user = _DeletableFakeUser(
        uid: 'uid-stale',
        lastSignInTime: now.subtract(const Duration(minutes: 10)),
      );
      var googleAuthCalls = 0;
      final service = FirebaseAuthService(
        firebaseAuth: _FakeFirebaseAuth(activeUser: user),
        googleSignIn: _FakeGoogleSignIn(),
        googleHooks: GoogleSignInTestHooks(
          initialize: () async {},
          supportsAuthenticate: () => true,
          authenticate: () async {
            googleAuthCalls++;
            return _FakeGoogleSignInAccount();
          },
        ),
      );

      final ok = await service.ensureRecentReauthentication(clock: FixedClock(now));
      expect(ok, isTrue);
      expect(googleAuthCalls, equals(1));
      expect(user.reauthCalls, equals(1));
    });

    test(
      'ensureRecentReauthentication returns false silently if user cancels Google prompt',
      () async {
        final user = _DeletableFakeUser(
          uid: 'uid-cancel',
          lastSignInTime: now.subtract(const Duration(hours: 1)),
        );
        final service = FirebaseAuthService(
          firebaseAuth: _FakeFirebaseAuth(activeUser: user),
          googleSignIn: _FakeGoogleSignIn(),
          googleHooks: GoogleSignInTestHooks(
            initialize: () async {},
            supportsAuthenticate: () => true,
            authenticate: () async =>
                throw const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
          ),
        );

        final ok = await service.ensureRecentReauthentication(clock: FixedClock(now));
        expect(ok, isFalse);
        expect(user.reauthCalls, equals(0));
      },
    );

    test('deleteAccount deletes Firebase user and disconnects Google OAuth', () async {
      final user = _DeletableFakeUser(uid: 'uid-del', lastSignInTime: now);
      final fakeAuth = _FakeFirebaseAuth(activeUser: user);
      var disconnectCalls = 0;

      final service = FirebaseAuthService(
        firebaseAuth: fakeAuth,
        googleSignIn: _FakeGoogleSignIn(),
        googleHooks: GoogleSignInTestHooks(
          initialize: () async {},
          disconnect: () async => disconnectCalls++,
        ),
      );

      await service.deleteAccount();
      expect(user.deleteCalls, equals(1));
      expect(disconnectCalls, equals(1));
      expect(fakeAuth.signOutCalls, equals(1));
    });

    test(
      'deleteAccount automatically re-authenticates and retries on requires-recent-login',
      () async {
        final user = _DeletableFakeUser(
          uid: 'uid-retry',
          lastSignInTime: now,
          failFirstDeleteWithRecentLogin: true,
        );
        final fakeAuth = _FakeFirebaseAuth(activeUser: user);
        var disconnectCalls = 0;

        final service = FirebaseAuthService(
          firebaseAuth: fakeAuth,
          googleSignIn: _FakeGoogleSignIn(),
          googleHooks: GoogleSignInTestHooks(
            initialize: () async {},
            supportsAuthenticate: () => true,
            authenticate: () async => _FakeGoogleSignInAccount(),
            disconnect: () async => disconnectCalls++,
          ),
        );

        await service.deleteAccount();
        expect(user.reauthCalls, equals(1));
        expect(user.deleteCalls, equals(2));
        expect(disconnectCalls, equals(1));
      },
    );

    test('deleteAccount throws requiresRecentLogin if fallback re-auth is cancelled', () async {
      final user = _DeletableFakeUser(
        uid: 'uid-retry-cancel',
        lastSignInTime: now,
        failFirstDeleteWithRecentLogin: true,
      );
      final fakeAuth = _FakeFirebaseAuth(activeUser: user);

      final service = FirebaseAuthService(
        firebaseAuth: fakeAuth,
        googleSignIn: _FakeGoogleSignIn(),
        googleHooks: GoogleSignInTestHooks(
          initialize: () async {},
          supportsAuthenticate: () => true,
          authenticate: () async =>
              throw const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
        ),
      );

      await expectLater(
        service.deleteAccount(),
        throwsA(
          isA<AuthFailureException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.requiresRecentLogin,
          ),
        ),
      );
      expect(user.deleteCalls, equals(1));
      expect(fakeAuth.signOutCalls, equals(0));
    });

    test(
      'ensureRecentReauthentication forces interactive prompt on negative device clock skew',
      () async {
        final futureSignIn = now.add(const Duration(minutes: 5));
        final user = _DeletableFakeUser(uid: 'uid-skew', lastSignInTime: futureSignIn);
        var googleAuthCalls = 0;

        final service = FirebaseAuthService(
          firebaseAuth: _FakeFirebaseAuth(activeUser: user),
          googleSignIn: _FakeGoogleSignIn(),
          googleHooks: GoogleSignInTestHooks(
            initialize: () async {},
            supportsAuthenticate: () => true,
            authenticate: () async {
              googleAuthCalls++;
              return _FakeGoogleSignInAccount();
            },
          ),
        );

        final ok = await service.ensureRecentReauthentication(clock: FixedClock(now));
        expect(ok, isTrue);
        expect(googleAuthCalls, equals(1));
        expect(user.reauthCalls, equals(1));
      },
    );
  });
}
