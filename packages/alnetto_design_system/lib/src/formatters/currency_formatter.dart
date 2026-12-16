import 'package:alnetto_design_system/src/formatters/currency_parts.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

export 'currency_parts.dart';

/// Provides localized formatting, typographic segmentation, and resilient
/// parsing for [Money] values.
abstract final class CurrencyFormatter {
  /// Shared text input formatter allowing digits and decimal/grouping separators (`.` and `,`).
  static final TextInputFormatter amountInputFormatter = FilteringTextInputFormatter.allow(
    RegExp(r'[\d,\.]'),
  );

  /// Formats a [Money] instance according to the specified [locale].
  ///
  /// - [locale]: The BCP 47 language tag (e.g. 'it' or 'en_US'). Defaults to
  ///   [Intl.defaultLocale] or 'it'.
  /// - [includeSymbol]: When `false`, formats only the numeric amount with
  ///   appropriate grouping and decimal separators.
  /// - [compact]: When `true`, formats large amounts into abbreviated form
  ///   (e.g. '1,5K €' or '€1.5K').
  static String format(
    Money money, {
    String? locale,
    bool includeSymbol = true,
    bool compact = false,
  }) {
    final effectiveLocale = _resolveLocale(locale);
    final decimalDigits = money.currency.decimalDigits;
    final value = money.isZero ? 0.0 : money.minorUnits / _pow10(decimalDigits);

    if (compact) {
      if (includeSymbol) {
        return NumberFormat.compactCurrency(
          locale: effectiveLocale,
          name: money.currency.code,
          symbol: money.currency.symbol,
          decimalDigits: decimalDigits,
        ).format(value);
      }
      return NumberFormat.compact(locale: effectiveLocale).format(value);
    }

    if (includeSymbol) {
      return NumberFormat.currency(
        locale: effectiveLocale,
        name: money.currency.code,
        symbol: money.currency.symbol,
        decimalDigits: decimalDigits,
      ).format(value);
    }

    return NumberFormat.decimalPatternDigits(
      locale: effectiveLocale,
      decimalDigits: decimalDigits,
    ).format(value);
  }

  /// Formats an integer amount in [minorUnits] directly into a localized string.
  static String formatCents(
    int minorUnits, {
    Currency currency = Currency.eur,
    String? locale,
    bool includeSymbol = true,
    bool compact = false,
  }) {
    return format(
      Money.fromCents(minorUnits, currency),
      locale: locale,
      includeSymbol: includeSymbol,
      compact: compact,
    );
  }

  /// Splits a [Money] amount into typographic segments for tailored UI layouts
  /// (e.g. prominent bold integer hero with dimmed decimal fraction).
  static CurrencyParts splitParts(Money money, {String? locale, bool includeSymbol = true}) {
    final effectiveLocale = _resolveLocale(locale);
    final formatted = format(money, locale: effectiveLocale, includeSymbol: includeSymbol);
    final decimalCount = money.currency.decimalDigits;
    final factor = _pow10(decimalCount);
    final absUnits = money.minorUnits.abs();
    final integerUnits = absUnits ~/ factor;
    final fracUnits = absUnits % factor;

    final intFormatter = NumberFormat.decimalPattern(effectiveLocale);
    final formattedInteger = intFormatter.format(integerUnits);

    final numFormat = NumberFormat.currency(
      locale: effectiveLocale,
      symbol: money.currency.symbol,
      decimalDigits: decimalCount,
    );

    final decimalSeparator = decimalCount > 0 ? numFormat.symbols.DECIMAL_SEP : null;
    final decimalDigits = decimalCount > 0 ? fracUnits.toString().padLeft(decimalCount, '0') : null;

    final sample = NumberFormat.currency(
      locale: effectiveLocale,
      symbol: '¤',
      decimalDigits: 0,
    ).format(1).trim();
    final isSymbolLeading = sample.startsWith('¤');

    final sign = money.isNegative ? '-' : '';
    var prefix = '';
    var suffix = '';

    if (includeSymbol) {
      if (isSymbolLeading) {
        prefix = '$sign${money.currency.symbol}';
      } else {
        prefix = sign;
        suffix = '\u00A0${money.currency.symbol}';
      }
    } else {
      prefix = sign;
    }

    return CurrencyParts(
      symbol: money.currency.symbol,
      integerPart: formattedInteger,
      decimalSeparator: decimalSeparator,
      decimalDigits: decimalDigits,
      sign: sign,
      prefix: prefix,
      suffix: suffix,
      isSymbolLeading: isSymbolLeading,
      formatted: formatted,
    );
  }

  /// Formats an amount with accessible screen-reader semantics (WCAG AA).
  static String formatSemantics(Money money, {String? locale, String? unitSuffix}) {
    final effectiveLocale = _resolveLocale(locale);
    final formattedNumber = format(money, locale: effectiveLocale, includeSymbol: false);
    final currencyName = _resolveCurrencyName(money.currency, effectiveLocale);
    final base = '$formattedNumber $currencyName';

    if (unitSuffix != null && unitSuffix.trim().isNotEmpty) {
      return '$base $unitSuffix';
    }
    return base;
  }

  /// Parses a user-entered or localized currency string into a [Money] value.
  ///
  /// Throws [FormatException] if [input] cannot be parsed.
  static Money parse(String input, {Currency currency = Currency.eur, String? locale}) {
    final parsed = tryParse(input, currency: currency, locale: locale);
    if (parsed == null) {
      throw FormatException('Invalid currency string: "$input"');
    }
    return parsed;
  }

  /// Parses a currency string into a [Money] value, returning `null` on error.
  static Money? tryParse(String? input, {Currency currency = Currency.eur, String? locale}) {
    if (input == null) return null;

    var sanitized = input
        .replaceAll('\u00A0', ' ')
        .replaceAll('\u202F', ' ')
        .replaceAll('\u2007', ' ')
        .replaceAll('\uFEFF', ' ')
        .trim();

    if (sanitized.isEmpty) return null;

    var isNegative = false;
    if (sanitized.startsWith('(') && sanitized.endsWith(')')) {
      isNegative = true;
      sanitized = sanitized.substring(1, sanitized.length - 1).trim();
    }

    for (final c in Currency.values) {
      sanitized = sanitized.replaceAll(c.symbol, '');
      sanitized = sanitized.replaceAll(RegExp(c.code, caseSensitive: false), '');
    }
    sanitized = sanitized.replaceAll('¤', '').trim();

    if (sanitized.startsWith('-')) {
      if (isNegative) return null;
      isNegative = true;
      sanitized = sanitized.substring(1).trim();
    } else if (sanitized.startsWith('+')) {
      sanitized = sanitized.substring(1).trim();
    }

    if (sanitized.endsWith('-')) {
      if (isNegative) return null;
      isNegative = true;
      sanitized = sanitized.substring(0, sanitized.length - 1).trim();
    }

    sanitized = sanitized.replaceAll("'", '').replaceAll(' ', '');
    if (sanitized.isEmpty) return null;

    final commaCount = ','.allMatches(sanitized).length;
    final dotCount = '.'.allMatches(sanitized).length;

    if (commaCount == 0 && dotCount == 0) {
      if (!RegExp(r'^\d+$').hasMatch(sanitized)) return null;
      final intVal = int.tryParse(sanitized);
      if (intVal == null) return null;
      final factor = _pow10(currency.decimalDigits);
      if (intVal > _maxInt64 ~/ factor) return null;
      final cents = intVal * factor;
      return Money.fromCents(isNegative ? -cents : cents, currency);
    }

    if (commaCount > 0 && dotCount > 0) {
      final lastComma = sanitized.lastIndexOf(',');
      final lastDot = sanitized.lastIndexOf('.');
      if (lastComma > lastDot) {
        final intPart = sanitized.substring(0, lastComma);
        final decPart = sanitized.substring(lastComma + 1);
        final dotGroups = intPart.split('.');
        for (var i = 1; i < dotGroups.length; i++) {
          if (dotGroups[i].length != 3 || !RegExp(r'^\d{3}$').hasMatch(dotGroups[i])) {
            return null;
          }
        }
        sanitized = '${intPart.replaceAll('.', '')}.$decPart';
      } else {
        final intPart = sanitized.substring(0, lastDot);
        final decPart = sanitized.substring(lastDot + 1);
        final commaGroups = intPart.split(',');
        for (var i = 1; i < commaGroups.length; i++) {
          if (commaGroups[i].length != 3 || !RegExp(r'^\d{3}$').hasMatch(commaGroups[i])) {
            return null;
          }
        }
        sanitized = '${intPart.replaceAll(',', '')}.$decPart';
      }
    } else if (commaCount > 0) {
      if (commaCount > 1) {
        final groups = sanitized.split(',');
        for (var i = 1; i < groups.length; i++) {
          if (groups[i].length != 3 || !RegExp(r'^\d{3}$').hasMatch(groups[i])) {
            return null;
          }
        }
        sanitized = sanitized.replaceAll(',', '');
      } else {
        final parts = sanitized.split(',');
        final effectiveLocale = _resolveLocale(locale);
        final isIt = effectiveLocale.toLowerCase().startsWith('it');
        if (parts[1].length == 3 && (currency.decimalDigits == 0 || !isIt)) {
          sanitized = sanitized.replaceAll(',', '');
        } else {
          sanitized = sanitized.replaceFirst(',', '.');
        }
      }
    } else if (dotCount > 0) {
      if (dotCount > 1) {
        final groups = sanitized.split('.');
        for (var i = 1; i < groups.length; i++) {
          if (groups[i].length != 3 || !RegExp(r'^\d{3}$').hasMatch(groups[i])) {
            return null;
          }
        }
        sanitized = sanitized.replaceAll('.', '');
      } else {
        final parts = sanitized.split('.');
        final effectiveLocale = _resolveLocale(locale);
        final isIt = effectiveLocale.toLowerCase().startsWith('it');
        if (parts[1].length == 3 && isIt) {
          sanitized = sanitized.replaceAll('.', '');
        }
      }
    }

    final parts = sanitized.split('.');
    if (parts.length > 2) return null;

    final intPartStr = parts[0];
    final decPartStr = parts.length == 2 ? parts[1] : '';

    if (intPartStr.isNotEmpty && !RegExp(r'^\d+$').hasMatch(intPartStr)) {
      return null;
    }
    if (decPartStr.isNotEmpty && !RegExp(r'^\d+$').hasMatch(decPartStr)) {
      return null;
    }
    if (intPartStr.isEmpty && decPartStr.isEmpty) return null;

    final intVal = intPartStr.isEmpty ? 0 : int.tryParse(intPartStr);
    if (intVal == null) return null;

    final decimalDigits = currency.decimalDigits;
    final factor = _pow10(decimalDigits);
    var decVal = 0;

    if (decimalDigits > 0 && decPartStr.isNotEmpty) {
      if (decPartStr.length <= decimalDigits) {
        final padded = decPartStr.padRight(decimalDigits, '0');
        decVal = int.parse(padded);
      } else {
        final mainDigits = int.parse(decPartStr.substring(0, decimalDigits));
        final nextDigit = int.parse(decPartStr.substring(decimalDigits, decimalDigits + 1));
        decVal = nextDigit >= 5 ? mainDigits + 1 : mainDigits;
      }
    }

    if (intVal > (_maxInt64 - decVal) ~/ factor) return null;
    final totalCents = intVal * factor + decVal;
    return Money.fromCents(isNegative ? -totalCents : totalCents, currency);
  }

  /// Parses a currency string into integer minor units (cents), throwing
  /// [FormatException] if invalid.
  static int parseCents(String input, {Currency currency = Currency.eur, String? locale}) =>
      parse(input, currency: currency, locale: locale).minorUnits;

  /// Parses a currency string into integer minor units (cents), returning `null`
  /// on error.
  static int? tryParseCents(String? input, {Currency currency = Currency.eur, String? locale}) =>
      tryParse(input, currency: currency, locale: locale)?.minorUnits;

  static String _resolveLocale(String? locale) => locale ?? Intl.defaultLocale ?? 'it';

  static const int _maxInt64 = 0x7FFFFFFFFFFFFFFF;

  static int _pow10(int exponent) => switch (exponent) {
    0 => 1,
    1 => 10,
    2 => 100,
    3 => 1000,
    4 => 10000,
    _ => _pow10(exponent - 1) * 10,
  };

  static String _resolveCurrencyName(Currency currency, String locale) {
    final isIt = locale.toLowerCase().startsWith('it');
    return switch (currency.code) {
      'EUR' => 'euro',
      'USD' => isIt ? 'dollari' : 'dollars',
      'GBP' => isIt ? 'sterline' : 'pounds',
      'CHF' => isIt ? 'franchi svizzeri' : 'Swiss francs',
      'CAD' => isIt ? 'dollari canadesi' : 'Canadian dollars',
      'AUD' => isIt ? 'dollari australiani' : 'Australian dollars',
      'JPY' => 'yen',
      'SEK' => isIt ? 'corone svedesi' : 'Swedish kronor',
      'NOK' => isIt ? 'corone norvegesi' : 'Norwegian kroner',
      'DKK' => isIt ? 'corone danesi' : 'Danish kroner',
      'PLN' => isIt ? 'zloty polacchi' : 'Polish zloty',
      'BRL' => isIt ? 'real brasiliani' : 'Brazilian reals',
      _ => currency.code,
    };
  }
}
