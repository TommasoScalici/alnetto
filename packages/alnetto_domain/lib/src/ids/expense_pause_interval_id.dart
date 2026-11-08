import 'package:meta/meta.dart';

/// Strongly-typed identifier for an expense pause interval entity.
@immutable
final class ExpensePauseIntervalId implements Comparable<ExpensePauseIntervalId> {
  /// Creates a validated [ExpensePauseIntervalId].
  ///
  /// Throws an [ArgumentError] if [value] is empty or whitespace only.
  new(this.value) {
    if (value.trim().isEmpty) {
      throw ArgumentError.value(value, 'value', 'ExpensePauseIntervalId cannot be empty.');
    }
  }

  /// Creates an [ExpensePauseIntervalId] without runtime validation.
  /// Intended for compile-time constants (e.g. test fixtures).
  const new fromTrusted(this.value)
    : assert(value != '', 'ExpensePauseIntervalId cannot be empty.');

  /// The underlying string value of the identifier.
  final String value;

  @override
  int compareTo(ExpensePauseIntervalId other) => value.compareTo(other.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpensePauseIntervalId && runtimeType == other.runtimeType && value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'ExpensePauseIntervalId($value)';
}
