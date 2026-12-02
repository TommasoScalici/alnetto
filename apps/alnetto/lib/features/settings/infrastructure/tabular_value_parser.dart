import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Deterministic, floating-point-free parsers for tabular CSV/XLSX cells.
abstract final class TabularValueParser {
  static final RegExp _scientificRegex = RegExp(r'^([+-]?)(\d+)(?:\.(\d+))?[eE]([+-]?\d+)$');
  static final RegExp _serialDateRegex = RegExp(r'^\d+(?:\.\d+)?$');
  static final RegExp _isoDateRegex = RegExp(r'^(\d{4})-(\d{2})-(\d{2})(?:$|T)');

  /// Parses an amount cell, either as integer minor units ([isCentsCol] = `true`)
  /// or as a decimal currency string.
  static Money? parseAmount(
    String raw, {
    required bool isCentsCol,
    Currency currency = Currency.eur,
    bool allowZero = false,
  }) {
    if (isCentsCol) {
      return parseCentsMoney(raw, currency: currency, allowZero: allowZero);
    }
    return parseDecimalMoney(raw, currency: currency, allowZero: allowZero);
  }

  /// Parses an integer minor-units cell (e.g. `1799`, `1799.0`, `1.799e+3`).
  static Money? parseCentsMoney(
    String raw, {
    Currency currency = Currency.eur,
    bool allowZero = false,
  }) {
    var candidate = _stripCurrencyAndWhitespace(raw);
    if (candidate.isEmpty || candidate.startsWith('-')) return null;

    if (_scientificRegex.hasMatch(candidate)) {
      final expanded = _expandScientificNotation(candidate);
      if (expanded == null) return null;
      candidate = expanded;
    }

    candidate = candidate.replaceFirst(RegExp(r'\.0+$'), '');
    if (!RegExp(r'^\d+$').hasMatch(candidate)) return null;

    final cents = int.tryParse(candidate);
    if (cents == null || cents > Money.maxAllowedMinorUnits) return null;
    if (!allowZero && cents <= 0) return null;

    return Money.fromCents(cents, currency);
  }

  /// Parses a decimal currency cell (e.g. `19.9900`, `17.989999999999998`, `1.250,50`, `1.5E+3`).
  static Money? parseDecimalMoney(
    String raw, {
    Currency currency = Currency.eur,
    bool allowZero = false,
  }) {
    var candidate = _stripCurrencyAndWhitespace(raw);
    if (candidate.isEmpty || candidate.startsWith('-')) return null;

    if (_scientificRegex.hasMatch(candidate)) {
      final expanded = _expandScientificNotation(candidate);
      if (expanded == null) return null;
      candidate = expanded;
    }

    final parsed = CurrencyFormatter.tryParse(candidate, currency: currency, locale: 'en');
    if (parsed == null || parsed.minorUnits > Money.maxAllowedMinorUnits) return null;
    if (!allowZero && !parsed.isPositive) return null;
    if (allowZero && parsed.isNegative) return null;

    return parsed;
  }

  /// Parses an Excel serial date, slash date (`DD/MM/YYYY` or unambiguous `MM/DD/YYYY`),
  /// or ISO-8601 date (`YYYY-MM-DD`), rejecting invalid calendar dates without rollover.
  static DateTime? parseDate(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    if (_serialDateRegex.hasMatch(trimmed)) {
      final intPart = trimmed.split('.').first;
      final serial = int.tryParse(intPart);
      if (serial == null || serial < 30000 || serial > 80000) return null;
      return DateTime.utc(1899, 12, 30).add(Duration(days: serial));
    }

    if (trimmed.contains('/')) {
      final parts = trimmed.split('/');
      if (parts.length != 3) return null;
      final p0 = int.tryParse(parts[0].trim());
      final p1 = int.tryParse(parts[1].trim());
      final year = int.tryParse(parts[2].trim());
      if (p0 == null || p1 == null || year == null || year < 1900 || year > 2200) {
        return null;
      }
      var day = p0;
      var month = p1;
      if (p0 >= 1 && p0 <= 12 && p1 > 12 && p1 <= 31) {
        month = p0;
        day = p1;
      }
      return _validatedUtcDate(year, month, day);
    }

    final isoMatch = _isoDateRegex.firstMatch(trimmed);
    if (isoMatch != null) {
      final year = int.tryParse(isoMatch.group(1)!);
      final month = int.tryParse(isoMatch.group(2)!);
      final day = int.tryParse(isoMatch.group(3)!);
      if (year == null || month == null || day == null || year < 1900 || year > 2200) {
        return null;
      }
      return _validatedUtcDate(year, month, day);
    }

    return null;
  }

  /// Parses boolean flags supporting English and Italian tabular representations.
  static bool parseBool(String? raw) {
    if (raw == null) return false;
    final lower = raw.trim().toLowerCase();
    return lower == '1' || lower == 'true' || lower == 'si' || lower == 'sì' || lower == 'yes';
  }

  static DateTime? _validatedUtcDate(int year, int month, int day) {
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final dt = DateTime.utc(year, month, day);
    if (dt.year != year || dt.month != month || dt.day != day) return null;
    return dt;
  }

  static String _stripCurrencyAndWhitespace(String raw) {
    var candidate = raw.trim();
    for (final c in Currency.values) {
      candidate = candidate
          .replaceAll(c.symbol, '')
          .replaceAll(RegExp(c.code, caseSensitive: false), '');
    }
    return candidate.replaceAll('¤', '').replaceAll(RegExp(r'\s+'), '');
  }

  static String? _expandScientificNotation(String raw) {
    final match = _scientificRegex.firstMatch(raw);
    if (match == null) return null;

    final sign = match.group(1) ?? '';
    if (sign == '-') return null;

    final intPart = match.group(2)!;
    final fracPart = match.group(3) ?? '';
    final exp = int.tryParse(match.group(4)!);
    if (exp == null || exp < -20 || exp > 20) return null;

    final digits = '$intPart$fracPart';
    final decimalPos = intPart.length + exp;

    if (decimalPos <= 0) {
      return '0.${'0' * (-decimalPos)}$digits';
    }
    if (decimalPos >= digits.length) {
      return '$digits${'0' * (decimalPos - digits.length)}';
    }
    return '${digits.substring(0, decimalPos)}.${digits.substring(decimalPos)}';
  }
}
