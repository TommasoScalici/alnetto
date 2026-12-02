import 'package:alnetto/features/settings/domain/import_parse_result.dart';
import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/infrastructure/backup_json_codec.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Parses legacy non-AlNetto-backup JSON payloads into [ImportedExpenseCandidate] lists.
abstract final class LegacyJsonImportParser {
  /// Extracts expense candidates from a legacy JSON object [decoded].
  static ImportParseResult parse(
    Map<String, Object?> decoded, {
    required String fileName,
    required DateTime now,
  }) {
    final rawExpenses = decoded['expenses'];
    if (rawExpenses is! List<Object?>) {
      return const ImportParseFailure(
        errorMessage: 'No expenses found in the JSON backup.',
        errorCode: ImportParseErrorCode.noJsonExpenses,
      );
    }

    final candidates = <ImportedExpenseCandidate>[];
    for (var i = 0; i < rawExpenses.length; i++) {
      final exp = rawExpenses[i];
      if (exp is! Map<String, Object?>) continue;

      final title = exp['title'] is String ? (exp['title']! as String).trim() : '';
      var cents = 0;
      var currency = Currency.eur;
      final rawAmount = exp['amount'];
      if (rawAmount is Map<String, Object?>) {
        if (rawAmount['minorUnits'] is int) cents = rawAmount['minorUnits']! as int;
        if (rawAmount['currency'] is String) {
          currency =
              Currency.tryFromCode((rawAmount['currency']! as String).trim()) ?? Currency.eur;
        }
      } else if (exp['amountMinorUnits'] is int) {
        cents = exp['amountMinorUnits']! as int;
      }
      if (title.isEmpty || cents <= 0 || cents > Money.maxAllowedMinorUnits) continue;

      final start = exp['startDate'] is String
          ? (DateTime.tryParse(exp['startDate']! as String) ?? now)
          : now;
      final rawEnd = exp['endDate'] is String ? DateTime.tryParse(exp['endDate']! as String) : null;
      final end = rawEnd != null && !rawEnd.isBefore(start) ? rawEnd : null;

      final recurrence = _parseRecurrence(exp, start);
      if (recurrence == null) continue;

      final rawCatIds = exp['categoryIds'];
      final firstCatId =
          rawCatIds is List<Object?> && rawCatIds.isNotEmpty && rawCatIds.first is String
          ? (rawCatIds.first! as String).trim()
          : '';
      final primaryCatId = SystemCategories.isSystemId(firstCatId)
          ? CategoryId.fromTrusted(firstCatId)
          : SystemCategories.subscriptionsId;
      final rawNotes = exp['notes'] is String ? (exp['notes']! as String).trim() : '';

      candidates.add(
        ImportedExpenseCandidate(
          id: 'json_candidate_$i',
          title: title,
          amount: Money.fromCents(cents, currency),
          recurrence: recurrence,
          primaryCategoryId: primaryCatId,
          startDate: start,
          endDate: end,
          isPaused: exp['isPaused'] is bool && exp['isPaused']! as bool,
          notes: rawNotes.isNotEmpty ? rawNotes : null,
        ),
      );
    }

    if (candidates.isEmpty) {
      return const ImportParseFailure(
        errorMessage: 'No expenses found in the JSON backup.',
        errorCode: ImportParseErrorCode.noJsonExpenses,
      );
    }
    return ImportParseSuccess(
      candidates: candidates,
      source: ImportCandidateSource.deterministicStandard,
      fileName: fileName,
    );
  }

  static int _intOr(Object? value, int fallback) => value is int ? value : fallback;

  static Recurrence? _parseRecurrence(Map<String, Object?> exp, DateTime start) {
    final rawRecurrence = exp['recurrence'];
    if (rawRecurrence is Map<String, Object?>) {
      try {
        return BackupJsonCodec.decodeRecurrence(rawRecurrence);
      } on Object {
        return null;
      }
    }

    final kind = exp['recurrenceKind'] is String ? exp['recurrenceKind']! as String : 'monthly';
    final dom = _intOr(exp['recurrenceDayOfMonth'], start.day).clamp(1, 31);
    final weekday = _intOr(exp['recurrenceWeekday'], start.weekday).clamp(1, 7);
    final rawInterval = _intOr(exp['recurrenceIntervalMonths'], 2);
    final month = _intOr(exp['recurrenceMonth'], start.month).clamp(1, 12);

    return switch (kind) {
      'weekly' => Weekly(weekday),
      'everyNMonths' => EveryNMonths(
        intervalMonths: rawInterval >= 2 ? rawInterval : 2,
        dayOfMonth: dom,
      ),
      'yearly' => Yearly(month: month, dayOfMonth: dom),
      _ => Monthly(dom),
    };
  }
}
