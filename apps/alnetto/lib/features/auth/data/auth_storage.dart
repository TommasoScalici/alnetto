import 'dart:convert';
import 'dart:io';

import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Identifies the last Google account whose local data remained on device after sign-out.
@immutable
final class PreviousGoogleAccountHint {
  /// Creates a [PreviousGoogleAccountHint].
  const PreviousGoogleAccountHint({required this.id, required this.email});

  /// Restores a [PreviousGoogleAccountHint] from JSON, or returns `null` if invalid.
  static PreviousGoogleAccountHint? tryFromJson(Map<String, dynamic> json) {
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
  Map<String, dynamic> toJson() => {'id': id, 'email': email};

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

/// File-backed persistent implementation of [AuthStorage] using local app storage.
class FileAuthStorage implements AuthStorage {
  /// Creates a [FileAuthStorage] instance.
  const FileAuthStorage();

  static const String _fileName = 'alnetto_auth_session.json';
  static const String _hintFileName = 'alnetto_last_google_account.json';

  Future<File> _getFile(String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$fileName');
  }

  @override
  Future<AuthState> loadSession() async {
    try {
      final file = await _getFile(_fileName);
      if (!file.existsSync()) {
        return const UnauthenticatedAuthState();
      }
      final contents = await file.readAsString();
      if (contents.trim().isEmpty) {
        return const UnauthenticatedAuthState();
      }
      final decoded = jsonDecode(contents) as Map<String, dynamic>;
      return AuthState.fromJson(decoded);
    } on Object catch (_) {
      return const UnauthenticatedAuthState();
    }
  }

  @override
  Future<void> saveSession(AuthState state) async {
    try {
      final file = await _getFile(_fileName);
      final contents = jsonEncode(state.toJson());
      await file.writeAsString(contents, flush: true);
    } on Object catch (_) {
      // Ignored: failure to write session leaves state unchanged.
    }
  }

  @override
  Future<void> clearSession() async {
    try {
      final file = await _getFile(_fileName);
      if (file.existsSync()) {
        await file.delete();
      }
    } on Object catch (_) {
      // Ignored: file removal is idempotent.
    }
  }

  @override
  Future<PreviousGoogleAccountHint?> loadLastGoogleAccountHint() async {
    try {
      final file = await _getFile(_hintFileName);
      if (!file.existsSync()) {
        return null;
      }
      final contents = await file.readAsString();
      if (contents.trim().isEmpty) {
        return null;
      }
      final decoded = jsonDecode(contents) as Map<String, dynamic>;
      return PreviousGoogleAccountHint.tryFromJson(decoded);
    } on Object catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveLastGoogleAccountHint(PreviousGoogleAccountHint hint) async {
    try {
      final file = await _getFile(_hintFileName);
      await file.writeAsString(jsonEncode(hint.toJson()), flush: true);
    } on Object catch (_) {
      // Ignored: non-critical hint persistence failure.
    }
  }

  @override
  Future<void> clearLastGoogleAccountHint() async {
    try {
      final file = await _getFile(_hintFileName);
      if (file.existsSync()) {
        await file.delete();
      }
    } on Object catch (_) {
      // Ignored: file removal is idempotent.
    }
  }
}
