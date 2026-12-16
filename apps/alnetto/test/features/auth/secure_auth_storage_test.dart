import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeFlutterSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> _values = {};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _values.remove(key);
  }
}

void main() {
  group('SecureAuthStorage', () {
    late _FakeFlutterSecureStorage fakeStorage;
    late SecureAuthStorage authStorage;

    setUp(() {
      fakeStorage = _FakeFlutterSecureStorage();
      authStorage = SecureAuthStorage(storage: fakeStorage);
    });

    test('returns UnauthenticatedAuthState when empty and round-trips sessions', () async {
      expect(await authStorage.loadSession(), const UnauthenticatedAuthState());

      const guest = AuthenticatedAuthState(user: GuestAuthUser());
      await authStorage.saveSession(guest);
      expect(await authStorage.loadSession(), equals(guest));

      const google = AuthenticatedAuthState(
        user: GoogleAuthUser(
          id: 'uid-1',
          email: 'user@example.com',
          displayName: 'User',
          photoUrl: 'https://example.com/a.png',
        ),
      );
      await authStorage.saveSession(google);
      expect(await authStorage.loadSession(), equals(google));

      await authStorage.clearSession();
      expect(await authStorage.loadSession(), const UnauthenticatedAuthState());
    });

    test('round-trips PreviousGoogleAccountHint and handles clear', () async {
      expect(await authStorage.loadLastGoogleAccountHint(), isNull);

      const hint = PreviousGoogleAccountHint(id: 'uid-1', email: 'user@example.com');
      await authStorage.saveLastGoogleAccountHint(hint);
      expect(await authStorage.loadLastGoogleAccountHint(), equals(hint));

      await authStorage.clearLastGoogleAccountHint();
      expect(await authStorage.loadLastGoogleAccountHint(), isNull);
    });

    test('recovers safely from corrupted JSON payloads', () async {
      await fakeStorage.write(key: 'alnetto_auth_session_v1', value: '{not-valid-json');
      await fakeStorage.write(key: 'alnetto_last_google_account_hint_v1', value: '["not-a-map"]');

      expect(await authStorage.loadSession(), const UnauthenticatedAuthState());
      expect(await authStorage.loadLastGoogleAccountHint(), isNull);
    });
  });
}
