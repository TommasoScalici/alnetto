import 'package:meta/meta.dart';

/// Strongly-typed identifier for a user profile entity.
@immutable
final class UserProfileId {
  /// Creates a [UserProfileId] from a non-empty string [value].
  const UserProfileId(this.value);

  /// Creates a [UserProfileId] from a trusted string without redundant runtime checks.
  factory UserProfileId.fromTrusted(String raw) => UserProfileId(raw);

  /// The underlying string value.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is UserProfileId && value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'UserProfileId($value)';
}
