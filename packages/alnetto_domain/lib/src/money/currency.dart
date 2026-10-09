import 'package:meta/meta.dart';

/// Represents an ISO 4217 currency.
@immutable
final class Currency {
  /// Creates a [Currency] with the given ISO 4217 code and standard symbol.
  const new({required this.code, required this.symbol, this.decimalDigits = 2})
    : assert(code.length == 3, 'Currency code must be an ISO 4217 3-letter code.');

  /// ISO 4217 Euro (EUR).
  static const Currency eur = Currency(code: 'EUR', symbol: '€');

  /// ISO 4217 US Dollar (USD).
  static const Currency usd = Currency(code: 'USD', symbol: r'$');

  /// ISO 4217 British Pound (GBP).
  static const Currency gbp = Currency(code: 'GBP', symbol: '£');

  /// ISO 4217 Swiss Franc (CHF).
  static const Currency chf = Currency(code: 'CHF', symbol: 'CHF');

  /// List of all standard predefined currencies supported by AlNetto.
  static const List<Currency> values = [eur, usd, gbp, chf];

  /// Returns a predefined [Currency] matching [code], or `null` if not recognized.
  static Currency? tryFromCode(String code) {
    return switch (code.trim().toUpperCase()) {
      'EUR' => eur,
      'USD' => usd,
      'GBP' => gbp,
      'CHF' => chf,
      _ => null,
    };
  }

  /// Returns a predefined [Currency] matching [code].
  ///
  /// Throws an [ArgumentError] if [code] does not match a supported currency.
  static Currency fromCode(String code) {
    final match = tryFromCode(code);
    if (match == null) {
      throw ArgumentError.value(code, 'code', 'Unsupported currency code: $code');
    }
    return match;
  }

  /// The 3-letter ISO 4217 code (e.g., 'EUR').
  final String code;

  /// The symbol representing the currency (e.g., '€').
  final String symbol;

  /// Number of decimal digits in minor units (default is 2).
  final int decimalDigits;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Currency && runtimeType == other.runtimeType && code == other.code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}
