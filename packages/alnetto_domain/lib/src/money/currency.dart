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

  /// ISO 4217 Canadian Dollar (CAD).
  static const Currency cad = Currency(code: 'CAD', symbol: r'CA$');

  /// ISO 4217 Australian Dollar (AUD).
  static const Currency aud = Currency(code: 'AUD', symbol: r'A$');

  /// ISO 4217 Japanese Yen (JPY).
  static const Currency jpy = Currency(code: 'JPY', symbol: '¥', decimalDigits: 0);

  /// ISO 4217 Swedish Krona (SEK).
  static const Currency sek = Currency(code: 'SEK', symbol: 'kr');

  /// ISO 4217 Norwegian Krone (NOK).
  static const Currency nok = Currency(code: 'NOK', symbol: 'kr');

  /// ISO 4217 Danish Krone (DKK).
  static const Currency dkk = Currency(code: 'DKK', symbol: 'kr');

  /// ISO 4217 Polish Złoty (PLN).
  static const Currency pln = Currency(code: 'PLN', symbol: 'zł');

  /// ISO 4217 Brazilian Real (BRL).
  static const Currency brl = Currency(code: 'BRL', symbol: r'R$');

  /// List of all standard predefined currencies supported by AlNetto (Top 12).
  static const List<Currency> values = [eur, usd, gbp, chf, cad, aud, jpy, sek, nok, dkk, pln, brl];

  /// Returns a predefined [Currency] matching [code], or `null` if not recognized.
  static Currency? tryFromCode(String code) {
    return switch (code.trim().toUpperCase()) {
      'EUR' => eur,
      'USD' => usd,
      'GBP' => gbp,
      'CHF' => chf,
      'CAD' => cad,
      'AUD' => aud,
      'JPY' => jpy,
      'SEK' => sek,
      'NOK' => nok,
      'DKK' => dkk,
      'PLN' => pln,
      'BRL' => brl,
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
