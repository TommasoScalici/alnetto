import 'package:flutter/foundation.dart';

/// Categorized failure reasons for Google and Firebase authentication operations.
enum AuthFailureReason {
  /// The user cancelled the authentication prompt.
  canceled,

  /// A transient network or connectivity error interrupted authentication.
  network,

  /// Client or server configuration (e.g., missing web client ID or SHA-1) failed.
  configuration,

  /// The requested account is disabled, missing, or its credentials are invalid.
  accountUnavailable,

  /// Firebase requires a fresh authentication before completing a sensitive action.
  requiresRecentLogin,

  /// An unexpected authentication error occurred.
  unknown,
}

/// Typed authentication exception mapped from Google Sign-In and Firebase Auth SDKs.
@immutable
final class AuthFailureException implements Exception {
  /// Creates an [AuthFailureException].
  const AuthFailureException({required this.reason, this.code, this.message});

  /// High-level reason used to drive user-facing recovery feedback.
  final AuthFailureReason reason;

  /// Optional platform or SDK error code for diagnostics.
  final String? code;

  /// Optional diagnostic detail message.
  final String? message;

  @override
  String toString() => 'AuthFailureException(reason: $reason, code: $code, message: $message)';
}
