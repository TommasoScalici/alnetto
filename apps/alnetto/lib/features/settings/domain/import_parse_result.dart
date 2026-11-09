import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:flutter/foundation.dart';

/// Sealed hierarchy representing the outcome of parsing or converting an imported file.
@immutable
sealed class ImportParseResult {
  const ImportParseResult();
}

/// Successful parsing result containing a non-empty list of candidate expenses.
final class ImportParseSuccess extends ImportParseResult {
  /// Creates an [ImportParseSuccess].
  const ImportParseSuccess({required this.candidates, required this.source, this.fileName});

  /// The extracted candidates ready for user review.
  final List<ImportedExpenseCandidate> candidates;

  /// Origin parser that yielded these candidates.
  final ImportCandidateSource source;

  /// Optional source file name or label.
  final String? fileName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImportParseSuccess &&
          runtimeType == other.runtimeType &&
          listEquals(candidates, other.candidates) &&
          source == other.source &&
          fileName == other.fileName;

  @override
  int get hashCode => Object.hash(Object.hashAll(candidates), source, fileName);
}

/// Returned when an unstructured or third-party spreadsheet requires Gemini AI conversion,
/// but the active user is currently on the Free tier.
final class ImportParseProRequired extends ImportParseResult {
  /// Creates an [ImportParseProRequired].
  const ImportParseProRequired({required this.detectedRowsCount, this.reason});

  /// Number of tabular rows detected in the unstructured file.
  final int detectedRowsCount;

  /// Explanation or reason.
  final String? reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImportParseProRequired &&
          runtimeType == other.runtimeType &&
          detectedRowsCount == other.detectedRowsCount &&
          reason == other.reason;

  @override
  int get hashCode => Object.hash(detectedRowsCount, reason);
}

/// Returned when an AlNetto full JSON backup is detected.
final class ImportParseBackupDetected extends ImportParseResult {
  /// Creates an [ImportParseBackupDetected].
  const ImportParseBackupDetected({
    required this.backupJson,
    required this.version,
    required this.expensesCount,
    required this.categoriesCount,
    this.hasProfile = false,
    this.fileName,
  });

  /// The raw backup JSON payload.
  final String backupJson;

  /// Backup schema version.
  final int version;

  /// Total count of expenses included in the backup.
  final int expensesCount;

  /// Total count of categories included in the backup.
  final int categoriesCount;

  /// Whether the backup contains a user profile.
  final bool hasProfile;

  /// Optional file name or source label.
  final String? fileName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImportParseBackupDetected &&
          runtimeType == other.runtimeType &&
          backupJson == other.backupJson &&
          version == other.version &&
          expensesCount == other.expensesCount &&
          categoriesCount == other.categoriesCount &&
          hasProfile == other.hasProfile &&
          fileName == other.fileName;

  @override
  int get hashCode =>
      Object.hash(backupJson, version, expensesCount, categoriesCount, hasProfile, fileName);
}

/// Returned when file parsing or conversion failed critically.
final class ImportParseFailure extends ImportParseResult {
  /// Creates an [ImportParseFailure].
  const ImportParseFailure({required this.errorMessage});

  /// Human-readable diagnostic error message.
  final String errorMessage;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImportParseFailure &&
          runtimeType == other.runtimeType &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode => errorMessage.hashCode;
}
