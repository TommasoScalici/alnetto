import 'package:flutter/foundation.dart';

/// Sealed hierarchy representing the user's authentication and session state.
@immutable
sealed class AuthState {
  const AuthState();

  /// Whether an active authenticated session is present.
  bool get isAuthenticated => this is AuthenticatedAuthState;

  /// The active [AuthUser], or `null` if unauthenticated.
  AuthUser? get user => switch (this) {
    AuthenticatedAuthState(:final user) => user,
    UnauthenticatedAuthState() => null,
  };

  /// Serializes the state to a JSON map for local storage.
  Map<String, dynamic> toJson() {
    return switch (this) {
      UnauthenticatedAuthState() => {'type': 'unauthenticated'},
      AuthenticatedAuthState(:final user) => {'type': 'authenticated', 'user': user.toJson()},
    };
  }

  /// Deserializes [json] into an [AuthState] instance.
  static AuthState fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    if (type == 'authenticated') {
      final userJson = json['user'] as Map<String, dynamic>?;
      if (userJson != null) {
        return AuthenticatedAuthState(user: AuthUser.fromJson(userJson));
      }
    }
    return const UnauthenticatedAuthState();
  }
}

/// State indicating no active user session (requires welcome / login).
@immutable
class UnauthenticatedAuthState extends AuthState {
  /// Creates an [UnauthenticatedAuthState].
  const UnauthenticatedAuthState();

  @override
  bool operator ==(Object other) => identical(this, other) || other is UnauthenticatedAuthState;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'AuthState.unauthenticated()';
}

/// State indicating an active authenticated session.
@immutable
class AuthenticatedAuthState extends AuthState {
  /// Creates an [AuthenticatedAuthState] with the given [user].
  const AuthenticatedAuthState({required this.user});

  @override
  final AuthUser user;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is AuthenticatedAuthState && user == other.user;

  @override
  int get hashCode => user.hashCode;

  @override
  String toString() => 'AuthState.authenticated(user: $user)';
}

/// Sealed hierarchy representing authenticated user identity types.
@immutable
sealed class AuthUser {
  const AuthUser();

  /// Whether this user is operating in offline-first guest mode.
  bool get isGuest => this is GuestAuthUser;

  /// Serializes the user to a JSON map.
  Map<String, dynamic> toJson();

  /// Deserializes [json] into an [AuthUser] instance.
  static AuthUser fromJson(Map<String, dynamic> json) {
    final kind = json['kind'] as String?;
    if (kind == 'google') {
      return GoogleAuthUser(
        id: json['id'] as String? ?? '',
        email: json['email'] as String? ?? '',
        displayName: json['displayName'] as String?,
        photoUrl: json['photoUrl'] as String?,
      );
    }
    return const GuestAuthUser();
  }
}

/// Represents an offline-first guest user session.
@immutable
class GuestAuthUser extends AuthUser {
  /// Creates a [GuestAuthUser] instance.
  const GuestAuthUser();

  @override
  Map<String, dynamic> toJson() => {'kind': 'guest'};

  @override
  bool operator ==(Object other) => identical(this, other) || other is GuestAuthUser;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'AuthUser.guest()';
}

/// Represents an authenticated Google Identity SSO user session.
@immutable
class GoogleAuthUser extends AuthUser {
  /// Creates a [GoogleAuthUser] instance.
  const GoogleAuthUser({required this.id, required this.email, this.displayName, this.photoUrl});

  /// The unique Google user account identifier.
  final String id;

  /// The verified user email.
  final String email;

  /// Optional user display name.
  final String? displayName;

  /// Optional avatar URL.
  final String? photoUrl;

  @override
  Map<String, dynamic> toJson() => {
    'kind': 'google',
    'id': id,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GoogleAuthUser &&
          id == other.id &&
          email == other.email &&
          displayName == other.displayName &&
          photoUrl == other.photoUrl;

  @override
  int get hashCode => Object.hash(id, email, displayName, photoUrl);

  @override
  String toString() => 'AuthUser.google(id: $id, email: $email)';
}
