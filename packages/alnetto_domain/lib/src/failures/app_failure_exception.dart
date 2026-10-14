import 'package:alnetto_domain/src/failures/app_failure.dart';
import 'package:meta/meta.dart';

/// Exception thrown when a repository or domain operation encounters an [AppFailure].
///
/// Encapsulates domain failure details to allow clean boundary exception handling
/// while preserving typed failure semantics.
@immutable
final class AppFailureException implements Exception {
  /// Creates an [AppFailureException] wrapping the given [failure].
  const new(this.failure);

  /// The underlying domain failure that caused this exception.
  final AppFailure failure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppFailureException && runtimeType == other.runtimeType && failure == other.failure;

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'AppFailureException($failure)';
}
