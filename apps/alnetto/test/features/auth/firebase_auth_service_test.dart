import 'package:alnetto/features/auth/data/firebase_auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_exception.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';

class _FakeGoogleSignInAuthentication extends Fake implements GoogleSignInAuthentication {
  _FakeGoogleSignInAuthentication(this.idToken);

  @override
  final String? idToken;
}

class _FakeGoogleSignInAccount extends Fake implements GoogleSignInAccount {
  _FakeGoogleSignInAccount({String? idToken = 'valid-id-token'})
    : _auth = _FakeGoogleSignInAuthentication(idToken);

  final GoogleSignInAuthentication _auth;

  @override
  GoogleSignInAuthentication get authentication => _auth;
}

class _FakeUser extends Fake implements User {
  _FakeUser({required this.uid, this.email, this.displayName, this.photoURL});

  @override
  final String uid;

  @override
  final String? email;

  @override
  final String? displayName;

  @override
  final String? photoURL;
}

class _FakeUserCredential extends Fake implements UserCredential {
  _FakeUserCredential(this.user);

  @override
  final User? user;
}

class _FakeFirebaseAuth extends Fake implements FirebaseAuth {
  User? returnedUser = _FakeUser(
    uid: 'firebase-uid-1',
    email: 'mario.rossi@gmail.com',
    displayName: 'Mario Rossi',
    photoURL: 'https://example.com/photo.png',
  );
  FirebaseAuthException? signInError;
  int signOutCalls = 0;

  @override
  Stream<User?> authStateChanges() => const Stream<User?>.empty();

  @override
  User? get currentUser => null;

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    if (signInError != null) {
      throw signInError!;
    }
    return _FakeUserCredential(returnedUser);
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

class _FakeGoogleSignIn extends Fake implements GoogleSignIn;

void main() {
  group('FirebaseAuthService Unit Tests', () {
    test(
      'initializes once per instance across multiple sign-ins and retries after init failure',
      () async {
        final fakeFirebaseAuth = _FakeFirebaseAuth();
        var initCalls = 0;
        var shouldFailInit = true;

        final service = FirebaseAuthService(
          firebaseAuth: fakeFirebaseAuth,
          googleSignIn: _FakeGoogleSignIn(),
          googleHooks: GoogleSignInTestHooks(
            initialize: () async {
              initCalls++;
              if (shouldFailInit) {
                throw const GoogleSignInException(
                  code: GoogleSignInExceptionCode.interrupted,
                  description: 'Init network error',
                );
              }
            },
            supportsAuthenticate: () => true,
            authenticate: () async => _FakeGoogleSignInAccount(),
          ),
        );

        await expectLater(
          service.signInWithGoogle(),
          throwsA(
            isA<AuthFailureException>().having(
              (e) => e.reason,
              'reason',
              AuthFailureReason.network,
            ),
          ),
        );
        expect(initCalls, equals(1));

        // Retrying after init failure executes initialize again, then caches completion.
        shouldFailInit = false;
        final firstUser = await service.signInWithGoogle();
        final secondUser = await service.signInWithGoogle();

        expect(initCalls, equals(2));
        expect(firstUser?.id, equals('firebase-uid-1'));
        expect(secondUser?.email, equals('mario.rossi@gmail.com'));
      },
    );

    test('returns null on GoogleSignInExceptionCode.canceled', () async {
      final service = FirebaseAuthService(
        firebaseAuth: _FakeFirebaseAuth(),
        googleSignIn: _FakeGoogleSignIn(),
        googleHooks: GoogleSignInTestHooks(
          initialize: () async {},
          supportsAuthenticate: () => true,
          authenticate: () async =>
              throw const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
        ),
      );

      final result = await service.signInWithGoogle();
      expect(result, isNull);
    });

    test(
      'retries authenticate once after signOut on GoogleSignInExceptionCode.userMismatch',
      () async {
        var authAttempt = 0;
        var googleSignOutCalls = 0;

        final service = FirebaseAuthService(
          firebaseAuth: _FakeFirebaseAuth(),
          googleSignIn: _FakeGoogleSignIn(),
          googleHooks: GoogleSignInTestHooks(
            initialize: () async {},
            supportsAuthenticate: () => true,
            signOut: () async {
              googleSignOutCalls++;
            },
            authenticate: () async {
              authAttempt++;
              if (authAttempt == 1) {
                throw const GoogleSignInException(code: GoogleSignInExceptionCode.userMismatch);
              }
              return _FakeGoogleSignInAccount();
            },
          ),
        );

        final user = await service.signInWithGoogle();
        expect(googleSignOutCalls, equals(1));
        expect(authAttempt, equals(2));
        expect(user?.id, equals('firebase-uid-1'));
      },
    );

    test(
      'throws AuthFailureException when idToken is missing or supportsAuthenticate is false',
      () async {
        final unsupportedService = FirebaseAuthService(
          firebaseAuth: _FakeFirebaseAuth(),
          googleSignIn: _FakeGoogleSignIn(),
          googleHooks: GoogleSignInTestHooks(
            initialize: () async {},
            supportsAuthenticate: () => false,
          ),
        );

        await expectLater(
          unsupportedService.signInWithGoogle(),
          throwsA(
            isA<AuthFailureException>().having(
              (e) => e.reason,
              'reason',
              AuthFailureReason.configuration,
            ),
          ),
        );

        final missingTokenService = FirebaseAuthService(
          firebaseAuth: _FakeFirebaseAuth(),
          googleSignIn: _FakeGoogleSignIn(),
          googleHooks: GoogleSignInTestHooks(
            initialize: () async {},
            supportsAuthenticate: () => true,
            authenticate: () async => _FakeGoogleSignInAccount(idToken: null),
          ),
        );

        await expectLater(
          missingTokenService.signInWithGoogle(),
          throwsA(isA<AuthFailureException>().having((e) => e.code, 'code', 'missing_id_token')),
        );
      },
    );

    test('maps GoogleSignInException and FirebaseAuthException codes to typed reasons', () async {
      final fakeFirebaseAuth = _FakeFirebaseAuth()
        ..signInError = FirebaseAuthException(code: 'user-disabled', message: 'Disabled');

      final disabledService = FirebaseAuthService(
        firebaseAuth: fakeFirebaseAuth,
        googleSignIn: _FakeGoogleSignIn(),
        googleHooks: GoogleSignInTestHooks(
          initialize: () async {},
          supportsAuthenticate: () => true,
          authenticate: () async => _FakeGoogleSignInAccount(),
        ),
      );

      await expectLater(
        disabledService.signInWithGoogle(),
        throwsA(
          isA<AuthFailureException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.accountUnavailable,
          ),
        ),
      );

      final configService = FirebaseAuthService(
        firebaseAuth: _FakeFirebaseAuth(),
        googleSignIn: _FakeGoogleSignIn(),
        googleHooks: GoogleSignInTestHooks(
          initialize: () async {},
          supportsAuthenticate: () => true,
          authenticate: () async => throw const GoogleSignInException(
            code: GoogleSignInExceptionCode.clientConfigurationError,
          ),
        ),
      );

      await expectLater(
        configService.signInWithGoogle(),
        throwsA(
          isA<AuthFailureException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.configuration,
          ),
        ),
      );
    });

    test(
      'signOut and disconnect still sign out FirebaseAuth even if Google sign-out throws',
      () async {
        final fakeFirebaseAuth = _FakeFirebaseAuth();
        final service = FirebaseAuthService(
          firebaseAuth: fakeFirebaseAuth,
          googleSignIn: _FakeGoogleSignIn(),
          googleHooks: GoogleSignInTestHooks(
            initialize: () async {},
            signOut: () async => throw Exception('Platform Google signOut failure'),
            disconnect: () async => throw Exception('Platform Google disconnect failure'),
          ),
        );

        await service.signOut();
        await service.disconnect();

        expect(fakeFirebaseAuth.signOutCalls, equals(2));
      },
    );

    test('forwards explicit serverClientId to GoogleSignIn initialization', () async {
      String? capturedServerClientId;
      final service = FirebaseAuthService(
        firebaseAuth: _FakeFirebaseAuth(),
        googleSignIn: _FakeGoogleSignIn(),
        serverClientId: '482883210375-webclient.apps.googleusercontent.com',
        googleHooks: GoogleSignInTestHooks(
          initializeWithServerClientId: (serverClientId) async {
            capturedServerClientId = serverClientId;
          },
          supportsAuthenticate: () => true,
          authenticate: () async => _FakeGoogleSignInAccount(),
        ),
      );

      final user = await service.signInWithGoogle();
      expect(user?.id, equals('firebase-uid-1'));
      expect(capturedServerClientId, equals('482883210375-webclient.apps.googleusercontent.com'));
    });
  });
}
