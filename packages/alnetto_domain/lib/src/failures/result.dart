import 'package:alnetto_domain/src/failures/app_failure.dart';
import 'package:meta/meta.dart';

/// Sealed algebraic container representing either a successful outcome ([Success])
/// with data [T], or a failure outcome ([Failure]) with an [AppFailure].
@immutable
sealed class Result<T> {
  const new();

  /// Creates a successful [Result] containing [value].
  const factory success(T value) = Success<T>;

  /// Creates a failed [Result] containing [failure].
  const factory failure(AppFailure failure) = Failure<T>;

  /// Returns `true` if this result represents a [Success].
  bool get isSuccess => this is Success<T>;

  /// Returns `true` if this result represents a [Failure].
  bool get isFailure => this is Failure<T>;

  /// Returns the underlying data if successful, or `null` otherwise.
  T? get dataOrNull => switch (this) {
    Success(:final value) => value,
    Failure() => null,
  };

  /// Returns the underlying failure if failed, or `null` otherwise.
  AppFailure? get failureOrNull => switch (this) {
    Success() => null,
    Failure(:final failure) => failure,
  };

  /// Transforms the successful value with [transform] if this is a [Success],
  /// preserving the [Failure] otherwise.
  Result<R> map<R>(R Function(T value) transform) {
    return switch (this) {
      Success(:final value) => Result.success(transform(value)),
      Failure(:final failure) => Result.failure(failure),
    };
  }

  /// Transforms the successful value with [transform] which returns a new [Result<R>],
  /// preserving the [Failure] otherwise.
  Result<R> flatMap<R>(Result<R> Function(T value) transform) {
    return switch (this) {
      Success(:final value) => transform(value),
      Failure(:final failure) => Result.failure(failure),
    };
  }

  /// Evaluates [onSuccess] when this is [Success], or [onFailure] when [Failure].
  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(AppFailure failure) onFailure,
  }) {
    return switch (this) {
      Success(:final value) => onSuccess(value),
      Failure(:final failure) => onFailure(failure),
    };
  }
}

/// Represents a successful computation holding [value] of type [T].
final class Success<T> extends Result<T> {
  const new(this.value);

  /// The contained value.
  final T value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Success<T> && runtimeType == other.runtimeType && value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Success($value)';
}

/// Represents a failed computation holding an [AppFailure].
final class Failure<T> extends Result<T> {
  const new(this.failure);

  /// The contained failure.
  final AppFailure failure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure<T> && runtimeType == other.runtimeType && failure == other.failure;

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'Failure($failure)';
}
