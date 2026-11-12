import 'package:alnetto_domain/src/exceptions/domain_exception.dart';
import 'package:alnetto_domain/src/money/currency.dart';
import 'package:alnetto_domain/src/money/rounding_mode.dart';
import 'package:meta/meta.dart';

/// Represents a precise monetary amount represented in integer minor units
/// (cents).
///
/// Immutability and pure integer representation eliminate any floating-point
/// (IEEE 754) rounding errors.
@immutable
final class Money implements Comparable<Money> {
  /// Creates a [Money] value with the given amount in [minorUnits] (cents)
  /// and [currency] (defaults to [Currency.eur]).
  const new fromCents(this.minorUnits, [this.currency = Currency.eur]);

  /// Creates a zero amount in the specified [currency]
  /// (defaults to [Currency.eur]).
  const new zero([Currency currency = Currency.eur]) : this.fromCents(0, currency);

  /// The maximum allowable minor units for user-entered monetary amounts
  /// across the application (999,999.99 EUR = 99,999,999 cents).
  static const int maxAllowedMinorUnits = 99999999;

  /// The monetary amount in integer minor units (e.g. 1050 cents = 10.50 EUR).
  final int minorUnits;

  /// The ISO 4217 currency.
  final Currency currency;

  /// True if the amount is strictly greater than zero.
  bool get isPositive => minorUnits > 0;

  /// True if the amount is strictly less than zero.
  bool get isNegative => minorUnits < 0;

  /// True if the amount is greater than or equal to zero.
  bool get isNonNegative => minorUnits >= 0;

  /// True if the amount is equal to zero.
  bool get isZero => minorUnits == 0;

  /// Returns the absolute value of this [Money] amount.
  Money abs() => Money.fromCents(minorUnits.abs(), currency);

  /// Adds another [Money] amount to this one.
  ///
  /// Throws [CurrencyMismatchException] if the currencies do not match.
  Money operator +(Money other) {
    _ensureSameCurrency(other);
    return Money.fromCents(minorUnits + other.minorUnits, currency);
  }

  /// Subtracts another [Money] amount from this one.
  ///
  /// Throws [CurrencyMismatchException] if the currencies do not match.
  Money operator -(Money other) {
    _ensureSameCurrency(other);
    return Money.fromCents(minorUnits - other.minorUnits, currency);
  }

  /// Negates this monetary amount.
  Money operator -() => Money.fromCents(-minorUnits, currency);

  /// Multiplies this monetary amount by an integer [multiplier].
  Money operator *(int multiplier) => Money.fromCents(minorUnits * multiplier, currency);

  /// Divides this monetary amount by an integer [divisor] using standard
  /// financial rounding ([RoundingMode.halfUp]).
  ///
  /// Throws [ArgumentError] if [divisor] is zero.
  Money operator /(int divisor) => dividedBy(divisor);

  /// Divides this monetary amount by an integer [divisor] using the specified
  /// [roundingMode].
  ///
  /// Defaults to [RoundingMode.halfUp].
  /// Throws [ArgumentError] if [divisor] is zero.
  Money dividedBy(int divisor, {RoundingMode roundingMode = RoundingMode.halfUp}) {
    final resultUnits = roundDivision(minorUnits, divisor, roundingMode);
    return Money.fromCents(resultUnits, currency);
  }

  @override
  int compareTo(Money other) {
    _ensureSameCurrency(other);
    return minorUnits.compareTo(other.minorUnits);
  }

  /// True if this amount is strictly less than [other].
  bool operator <(Money other) => compareTo(other) < 0;

  /// True if this amount is less than or equal to [other].
  bool operator <=(Money other) => compareTo(other) <= 0;

  /// True if this amount is strictly greater than [other].
  bool operator >(Money other) => compareTo(other) > 0;

  /// True if this amount is greater than or equal to [other].
  bool operator >=(Money other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Money &&
          runtimeType == other.runtimeType &&
          minorUnits == other.minorUnits &&
          currency == other.currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);

  @override
  String toString() => 'Money($minorUnits minor units ${currency.code})';

  void _ensureSameCurrency(Money other) {
    if (currency != other.currency) {
      throw CurrencyMismatchException(expectedCode: currency.code, actualCode: other.currency.code);
    }
  }
}
