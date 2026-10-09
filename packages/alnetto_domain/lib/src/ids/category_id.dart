import 'package:meta/meta.dart';

/// Strongly-typed identifier for a Category entity.
@immutable
final class CategoryId implements Comparable<CategoryId> {
  /// Creates a validated [CategoryId].
  ///
  /// Throws an [ArgumentError] if [value] is empty or whitespace only.
  new(this.value) {
    if (value.trim().isEmpty) {
      throw ArgumentError.value(value, 'value', 'CategoryId cannot be empty.');
    }
  }

  /// Creates a [CategoryId] without runtime validation.
  /// Intended for compile-time constants (e.g. test fixtures).
  const new fromTrusted(this.value)
    : assert(value != '', 'CategoryId cannot be empty.');

  /// The underlying string value of the identifier.
  final String value;

  @override
  int compareTo(CategoryId other) => value.compareTo(other.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryId &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'CategoryId($value)';
}
