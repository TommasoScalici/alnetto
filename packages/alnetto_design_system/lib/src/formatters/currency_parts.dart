import 'package:flutter/foundation.dart';

/// Represents the segmented typographic components of a formatted currency amount.
///
/// Enables custom styling where integer and decimal parts require different
/// font sizes or weights (e.g. Stitch dashboard summary cards).
@immutable
final class CurrencyParts {
  /// Creates a [CurrencyParts] instance.
  const new({
    required this.symbol,
    required this.integerPart,
    required this.isSymbolLeading,
    required this.formatted,
    this.decimalSeparator,
    this.decimalDigits,
    this.sign = '',
    this.prefix = '',
    this.suffix = '',
  });

  /// The currency symbol (e.g. '€', '$').
  final String symbol;

  /// The formatted integer part without sign (e.g. '1.485' or '1,485').
  final String integerPart;

  /// The localized decimal separator (e.g. ',' or '.'), or `null` if the
  /// currency has 0 decimal digits.
  final String? decimalSeparator;

  /// The formatted decimal digits (e.g. '50'), or `null` if the currency has
  /// 0 decimal digits.
  final String? decimalDigits;

  /// The sign prefix ('-' for negative numbers, '' for non-negative).
  final String sign;

  /// Any prefix text preceding the numeric amount (e.g. '-€' in en-US or '-' in it-IT).
  final String prefix;

  /// Any suffix text trailing the numeric amount (e.g. ' €' in it-IT).
  final String suffix;

  /// Whether the currency symbol appears before the numeric amount.
  final bool isSymbolLeading;

  /// The complete formatted string.
  final String formatted;

  /// Returns the combined decimal separator and digits (e.g. ',50' or '.50'),
  /// or `null` if the currency has 0 decimal digits.
  String? get decimalPart =>
      decimalSeparator != null && decimalDigits != null ? '$decimalSeparator$decimalDigits' : null;

  /// The integer part including the sign prefix (e.g. '-1.485').
  String get signedIntegerPart => '$sign$integerPart';

  /// True if the amount is strictly negative.
  bool get isNegative => sign == '-';

  /// Destructuring record accessor for pattern matching.
  ({String symbol, String integerPart, String? decimalPart}) toRecord() =>
      (symbol: symbol, integerPart: signedIntegerPart, decimalPart: decimalPart);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CurrencyParts &&
          runtimeType == other.runtimeType &&
          symbol == other.symbol &&
          integerPart == other.integerPart &&
          decimalSeparator == other.decimalSeparator &&
          decimalDigits == other.decimalDigits &&
          sign == other.sign &&
          prefix == other.prefix &&
          suffix == other.suffix &&
          isSymbolLeading == other.isSymbolLeading &&
          formatted == other.formatted;

  @override
  int get hashCode => Object.hash(
    symbol,
    integerPart,
    decimalSeparator,
    decimalDigits,
    sign,
    prefix,
    suffix,
    isSymbolLeading,
    formatted,
  );

  @override
  String toString() =>
      'CurrencyParts(symbol: $symbol, integer: $signedIntegerPart, decimal: $decimalPart)';
}
