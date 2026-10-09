import 'package:alnetto_domain/src/money/currency.dart';

/// Base sealed class for all domain-level exceptions in AlNetto.
sealed class DomainException implements Exception {
  const new(this.message);

  /// Human-readable message explaining the domain failure.
  final String message;

  @override
  String toString() => 'DomainException: $message';
}

/// Thrown when an operation is attempted between two incompatible [Currency]
/// instances.
final class CurrencyMismatchException extends DomainException {
  const new({required this.expectedCode, required this.actualCode})
    : super('Currency mismatch: expected $expectedCode, but got $actualCode.');

  /// The expected currency code.
  final String expectedCode;

  /// The actual currency code encountered.
  final String actualCode;

  @override
  String toString() => 'CurrencyMismatchException: $message';
}

/// Represents an unspecified or generic domain exception.
final class GenericDomainException extends DomainException {
  /// Creates a [GenericDomainException] with [message].
  const new(super.message);
}
