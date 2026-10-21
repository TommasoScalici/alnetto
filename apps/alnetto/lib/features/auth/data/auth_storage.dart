import 'dart:convert';
import 'dart:io';

import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:path_provider/path_provider.dart';

/// Contract for persisting and restoring the user session state.
abstract interface class AuthStorage {
  /// Loads the persisted [AuthState] or returns [UnauthenticatedAuthState].
  Future<AuthState> loadSession();

  /// Persists the active [state].
  Future<void> saveSession(AuthState state);

  /// Clears any persisted user session.
  Future<void> clearSession();
}

/// In-memory implementation of [AuthStorage] for testing and previews.
class InMemoryAuthStorage implements AuthStorage {
  /// Creates an [InMemoryAuthStorage] with optional [initial] state.
  InMemoryAuthStorage({AuthState initial = const UnauthenticatedAuthState()}) : _state = initial;

  AuthState _state;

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
}

/// File-backed persistent implementation of [AuthStorage] using local app storage.
class FileAuthStorage implements AuthStorage {
  /// Creates a [FileAuthStorage] instance.
  const FileAuthStorage();

  static const String _fileName = 'alnetto_auth_session.json';

  Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  @override
  Future<AuthState> loadSession() async {
    try {
      final file = await _getFile();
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
      final file = await _getFile();
      final contents = jsonEncode(state.toJson());
      await file.writeAsString(contents, flush: true);
    } on Object catch (_) {
      // Ignored: failure to write session leaves state unchanged.
    }
  }

  @override
  Future<void> clearSession() async {
    try {
      final file = await _getFile();
      if (file.existsSync()) {
        await file.delete();
      }
    } on Object catch (_) {
      // Ignored: file removal is idempotent.
    }
  }
}
