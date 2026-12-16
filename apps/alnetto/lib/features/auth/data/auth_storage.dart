import 'dart:convert';

import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Identifies the last Google account whose local data remained on device after sign-out.
@immutable
final class PreviousGoogleAccountHint {
  /// Creates a [PreviousGoogleAccountHint].
  const PreviousGoogleAccountHint({required this.id, required this.email});

  /// Restores a [PreviousGoogleAccountHint] from JSON, or returns `null` if invalid.
  static PreviousGoogleAccountHint? tryFromJson(Map<String, Object?> json) {
    final id = json['id'] as String?;
    final email = json['email'] as String?;
    if (id == null || id.isEmpty || email == null || email.isEmpty) {
      return null;
    }
    return PreviousGoogleAccountHint(id: id, email: email);
  }

  /// Unique Google/Firebase UID of the previously linked account.
  final String id;

  /// Email address of the previously linked account.
  final String email;

  /// Serializes this hint to a JSON map.
  Map<String, Object?> toJson() => {'id': id, 'email': email};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PreviousGoogleAccountHint && id == other.id && email == other.email;

  @override
  int get hashCode => Object.hash(id, email);
}

/// Contract for persisting and restoring the user session state.
abstract interface class AuthStorage {
  /// Loads the persisted [AuthState] or returns [UnauthenticatedAuthState].
  Future<AuthState> loadSession();

  /// Persists the active [state].
  Future<void> saveSession(AuthState state);

  /// Clears any persisted user session.
  Future<void> clearSession();

  /// Loads the last linked Google account hint associated with local data, if any.
  Future<PreviousGoogleAccountHint?> loadLastGoogleAccountHint();

  /// Saves the [hint] for the Google account associated with local data.
  Future<void> saveLastGoogleAccountHint(PreviousGoogleAccountHint hint);

  /// Clears the stored Google account hint (e.g. after wiping local data).
  Future<void> clearLastGoogleAccountHint();
}

/// In-memory implementation of [AuthStorage] for testing and previews.
class InMemoryAuthStorage implements AuthStorage {
  /// Creates an [InMemoryAuthStorage] with optional [initial] state.
  InMemoryAuthStorage({
    AuthState initial = const UnauthenticatedAuthState(),
    PreviousGoogleAccountHint? initialHint,
  }) : _state = initial,
       _hint = initialHint;

  AuthState _state;
  PreviousGoogleAccountHint? _hint;

  @override
  Future<AuthState> loadSession() async => _state;

  @override
  Future<void> saveSession(AuthState state) async {
    _state = state;
  }

  @override
  Future<void> clearSession() async {
    _state = const UnauthenticatedAuthState();
  }

  @override
  Future<PreviousGoogleAccountHint?> loadLastGoogleAccountHint() async => _hint;

  @override
  Future<void> saveLastGoogleAccountHint(PreviousGoogleAccountHint hint) async {
    _hint = hint;
  }

  @override
  Future<void> clearLastGoogleAccountHint() async {
    _hint = null;
  }
}

/// Encrypted persistent implementation of [AuthStorage] backed by [FlutterSecureStorage].
class SecureAuthStorage implements AuthStorage {
  /// Creates a [SecureAuthStorage] instance.
  const SecureAuthStorage({this.storage});

  static const String _sessionKey = 'alnetto_auth_session_v1';
  static const String _hintKey = 'alnetto_last_google_account_hint_v1';
  static const FlutterSecureStorage _defaultStorage = FlutterSecureStorage();

  /// Optional [FlutterSecureStorage] override for testing.
  final FlutterSecureStorage? storage;

  FlutterSecureStorage get _effectiveStorage => storage ?? _defaultStorage;

  @override
  Future<AuthState> loadSession() async {
    try {
      final contents = await _effectiveStorage.read(key: _sessionKey);
      if (contents == null || contents.trim().isEmpty) {
        return const UnauthenticatedAuthState();
      }
      final decoded = jsonDecode(contents);
      if (decoded is! Map<String, Object?>) {
        return const UnauthenticatedAuthState();
      }
      return AuthState.fromJson(decoded);
    } on Object {
      return const UnauthenticatedAuthState();
    }
  }

  @override
  Future<void> saveSession(AuthState state) async {
    try {
      await _effectiveStorage.write(key: _sessionKey, value: jsonEncode(state.toJson()));
    } on Object {
      // Ignored: failure to write session leaves state unchanged.
    }
  }

  @override
  Future<void> clearSession() async {
    try {
      await _effectiveStorage.delete(key: _sessionKey);
    } on Object {
      // Ignored: key removal is idempotent.
    }
  }

  @override
  Future<PreviousGoogleAccountHint?> loadLastGoogleAccountHint() async {
    try {
      final contents = await _effectiveStorage.read(key: _hintKey);
      if (contents == null || contents.trim().isEmpty) {
        return null;
      }
      final decoded = jsonDecode(contents);
      if (decoded is! Map<String, Object?>) {
        return null;
      }
      return PreviousGoogleAccountHint.tryFromJson(decoded);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> saveLastGoogleAccountHint(PreviousGoogleAccountHint hint) async {
    try {
      await _effectiveStorage.write(key: _hintKey, value: jsonEncode(hint.toJson()));
    } on Object {
      // Ignored: non-critical hint persistence failure.
    }
  }

  @override
  Future<void> clearLastGoogleAccountHint() async {
    try {
      await _effectiveStorage.delete(key: _hintKey);
    } on Object {
      // Ignored: key removal is idempotent.
    }
  }
}
