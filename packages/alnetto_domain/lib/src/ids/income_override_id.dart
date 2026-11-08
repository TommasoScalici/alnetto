import 'package:meta/meta.dart';

/// Strongly-typed identifier for a MonthlyIncomeOverride entity.
@immutable
final class IncomeOverrideId implements Comparable<IncomeOverrideId> {
  /// Creates a validated [IncomeOverrideId].
  ///
  /// Throws an [ArgumentError] if [value] is empty or whitespace only.
  new(this.value) {
    if (value.trim().isEmpty) {
      throw ArgumentError.value(value, 'value', 'IncomeOverrideId cannot be empty.');
    }
  }

  /// Creates an [IncomeOverrideId] without runtime validation.
  /// Intended for compile-time constants (e.g. test fixtures).
  const new fromTrusted(this.value) : assert(value != '', 'IncomeOverrideId cannot be empty.');

  /// The underlying string value of the identifier.
  final String value;

  @override
  int compareTo(IncomeOverrideId other) => value.compareTo(other.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IncomeOverrideId && runtimeType == other.runtimeType && value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'IncomeOverrideId($value)';
}
