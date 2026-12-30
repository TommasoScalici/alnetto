import 'package:alnetto_domain/alnetto_domain.dart';

/// Shared JSON validation and parsing helpers used by `BackupJsonCodec`.
abstract final class BackupJsonParsingHelpers {
  /// Casts [raw] to a JSON object map or throws a [FormatException].
  static Map<String, Object?> requireMap(Object? raw, String label) {
    if (raw is! Map<String, Object?>) {
      throw FormatException('$label entry must be a JSON object');
    }
    return raw;
  }

  /// Reads an optional typed field from [map], throwing [FormatException] on type mismatch.
  static T? opt<T extends Object>(Map<String, Object?> map, String key, String typeName) {
    final value = map[key];
    if (value == null) return null;
    if (value is T) return value;
    throw FormatException('Expected $typeName for "$key"');
  }

  /// Reads a required non-blank string field from [map].
  static String requireNonEmptyString(Map<String, Object?> map, String key, String errorMessage) {
    final value = optString(map, key);
    if (value == null || value.trim().isEmpty) {
      throw FormatException(errorMessage);
    }
    return value;
  }

  /// Reads an optional string field from [map].
  static String? optString(Map<String, Object?> map, String key) => opt<String>(map, key, 'string');

  /// Reads an optional integer field from [map].
  static int? optInt(Map<String, Object?> map, String key) => opt<int>(map, key, 'integer');

  /// Reads an optional boolean field from [map], defaulting to [fallback].
  static bool optBool(Map<String, Object?> map, String key, {required bool fallback}) =>
      opt<bool>(map, key, 'boolean') ?? fallback;

  /// Reads an optional integer field validated to lie within `[min, max]`.
  static int optIntInRange(Map<String, Object?> map, String key, int min, int max, int fallback) {
    final value = optInt(map, key) ?? fallback;
    if (value < min || value > max) {
      throw FormatException('Expected "$key" between $min and $max');
    }
    return value;
  }

  /// Parses a serialized [Money] object enforcing sign, upper bound, and currency fallback.
  static Money parseMoney(Object? raw, {required String label, required bool requirePositive}) {
    final map = requireMap(raw, label);
    final minorUnits = optInt(map, 'minorUnits');
    if (minorUnits == null || (requirePositive ? minorUnits <= 0 : minorUnits < 0)) {
      throw FormatException(
        requirePositive ? '$label must be positive' : '$label must be non-negative',
      );
    }
    if (minorUnits > Money.maxAllowedMinorUnits) {
      throw FormatException('$label exceeds maximum allowed amount');
    }
    final currencyCode = optString(map, 'currency') ?? 'EUR';
    return Money.fromCents(minorUnits, Currency.tryFromCode(currencyCode) ?? Currency.eur);
  }

  /// Decodes optional pause intervals attached to an expense backup entry.
  static List<ExpensePauseInterval> decodePauseIntervals(Object? rawList, String expenseId) {
    if (rawList == null) return const [];
    if (rawList is! List<Object?>) {
      throw const FormatException('Expense pauseIntervals must be a JSON array');
    }
    return [
      for (final raw in rawList)
        if (raw is Map<String, Object?> && raw['id'] is String && raw['pausedFrom'] is String)
          if (DateTime.tryParse(raw['pausedFrom']! as String) case final fromDate?)
            ExpensePauseInterval(
              id: ExpensePauseIntervalId(raw['id']! as String),
              expenseId: ExpenseId(expenseId),
              pausedFrom: fromDate,
              pausedUntil: _parseOptionalEndDate(raw['pausedUntil'], fromDate),
              createdAt: raw['createdAt'] is String
                  ? DateTime.tryParse(raw['createdAt']! as String) ?? fromDate
                  : fromDate,
            ),
    ];
  }

  static DateTime? _parseOptionalEndDate(Object? rawUntil, DateTime fromDate) {
    if (rawUntil is! String) return null;
    final untilDate = DateTime.tryParse(rawUntil);
    if (untilDate != null && untilDate.isBefore(fromDate)) {
      throw const FormatException('Expense pauseInterval pausedUntil cannot be before pausedFrom');
    }
    return untilDate;
  }
}
