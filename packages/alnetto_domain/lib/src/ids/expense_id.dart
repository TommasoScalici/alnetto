import 'package:meta/meta.dart';

/// Strongly-typed identifier for an Expense entity.
@immutable
final class ExpenseId implements Comparable<ExpenseId> {
  /// Creates a validated [ExpenseId].
  ///
  /// Throws an [ArgumentError] if [value] is empty or whitespace only.
  new(this.value) {
    if (value.trim().isEmpty) {
      throw ArgumentError.value(value, 'value', 'ExpenseId cannot be empty.');
    }
  }

  /// Creates an [ExpenseId] without runtime validation.
  /// Intended for compile-time constants (e.g. test fixtures).
  const new fromTrusted(this.value)
    : assert(value != '', 'ExpenseId cannot be empty.');

  /// The underlying string value of the identifier.
  final String value;

  @override
  int compareTo(ExpenseId other) => value.compareTo(other.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseId &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'ExpenseId($value)';
}
