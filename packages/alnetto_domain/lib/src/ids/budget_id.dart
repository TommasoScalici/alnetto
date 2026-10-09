import 'package:meta/meta.dart';

/// Strongly-typed identifier for a Budget entity.
@immutable
final class BudgetId implements Comparable<BudgetId> {
  /// Creates a validated [BudgetId].
  ///
  /// Throws an [ArgumentError] if [value] is empty or whitespace only.
  new(this.value) {
    if (value.trim().isEmpty) {
      throw ArgumentError.value(value, 'value', 'BudgetId cannot be empty.');
    }
  }

  /// Creates a [BudgetId] without runtime validation.
  /// Intended for compile-time constants (e.g. test fixtures).
  const new fromTrusted(this.value)
    : assert(value != '', 'BudgetId cannot be empty.');

  /// The underlying string value of the identifier.
  final String value;

  @override
  int compareTo(BudgetId other) => value.compareTo(other.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BudgetId &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'BudgetId($value)';
}
