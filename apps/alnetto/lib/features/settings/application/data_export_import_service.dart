import 'dart:convert';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/engagement/domain/review_milestone.dart';
import 'package:alnetto/features/engagement/infrastructure/in_app_review_service.dart';
import 'package:alnetto/features/settings/application/data_backup_service.dart';
import 'package:alnetto/features/settings/domain/export_format.dart';
import 'package:alnetto/features/settings/domain/import_parse_result.dart';
import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/infrastructure/backup_json_codec.dart';
import 'package:alnetto/features/settings/infrastructure/csv_codec.dart';
import 'package:alnetto/features/settings/infrastructure/deterministic_tabular_import_parser.dart';
import 'package:alnetto/features/settings/infrastructure/export_table_generator.dart';
import 'package:alnetto/features/settings/infrastructure/file_transfer_service.dart';
import 'package:alnetto/features/settings/infrastructure/gemini_tabular_import_converter.dart';
import 'package:alnetto/features/settings/infrastructure/xlsx_workbook_codec.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'data_export_import_service.g.dart';

/// Provider exposing the platform [FileTransferService].
@Riverpod(keepAlive: true)
FileTransferService fileTransferService(Ref ref) {
  return const NativeFileTransferService();
}

/// Central application service coordinating multi-format export (.json, .csv, .xlsx)
/// and hybrid deterministic/AI data import.
@Riverpod(keepAlive: true)
DataExportImportService dataExportImportService(Ref ref) {
  return DataExportImportService(
    store: ref.watch(dataStoreProvider),
    clock: ref.watch(clockProvider),
    fileTransfer: ref.watch(fileTransferServiceProvider),
    backupService: ref.watch(dataBackupServiceProvider),
    inAppReviewService: ref.watch(inAppReviewServiceProvider),
  );
}

/// Service managing export generation and hybrid import parsing/persistence.
class DataExportImportService {
  /// Creates a [DataExportImportService].
  DataExportImportService({
    required this.store,
    required this.clock,
    required this.fileTransfer,
    required this.backupService,
    this.inAppReviewService,
    DeterministicTabularImportParser? deterministicParser,
    GeminiTabularImportConverter? geminiConverter,
  }) : deterministicParser = deterministicParser ?? DeterministicTabularImportParser(clock: clock),
       geminiConverter = geminiConverter ?? GeminiTabularImportConverter(clock: clock);

  /// SQLite data store.
  final AlNettoDataStore store;

  /// Clock source.
  final Clock clock;

  /// Native file sharing and picking adapter.
  final FileTransferService fileTransfer;

  /// JSON backup service.
  final DataBackupService backupService;

  /// Optional in-app review engagement service.
  final InAppReviewService? inAppReviewService;

  /// Fast deterministic tabular parser for standard exports and templates.
  final DeterministicTabularImportParser deterministicParser;

  /// AI-assisted tabular converter for unstructured spreadsheets (PRO only).
  final GeminiTabularImportConverter geminiConverter;

  /// Generates the raw binary bytes for the specified [format].
  Future<List<int>> generateExportBytes(ExportFormat format) async {
    final now = clock.now();
    return switch (format) {
      ExportFormat.json => utf8.encode(await backupService.exportBackupJson()),
      ExportFormat.csv => await ExportTableGenerator.generateCsvBytes(store: store, now: now),
      ExportFormat.xlsx => await ExportTableGenerator.generateXlsxBytes(store: store, now: now),
      ExportFormat.templateCsv => ExportTableGenerator.generateTemplateCsvBytes(),
      ExportFormat.templateXlsx => ExportTableGenerator.generateTemplateXlsxBytes(),
    };
  }

  /// Exports the given [format] and prompts the native system Share Sheet.
  Future<void> exportAndShare(ExportFormat format) async {
    final now = clock.now();
    final dateStr =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final fileName = format.isTemplate
        ? 'alnetto_template.${format.extension}'
        : 'alnetto_export_$dateStr.${format.extension}';

    await fileTransfer.shareFile(
      fileName: fileName,
      bytes: await generateExportBytes(format),
      mimeType: format.mimeType,
      subject: 'AlNetto Export ($dateStr)',
    );
    if (format == ExportFormat.json) {
      await inAppReviewService?.requestReviewIfEligible(
        milestone: ReviewMilestone.cleanBackupExported,
      );
    }
  }

  /// Maximum accepted raw import file size (10 MB) to guard mobile memory.
  static const int maxImportFileBytes = 10 * 1024 * 1024;

  static ImportParseFailure _fail(String message, ImportParseErrorCode code) =>
      ImportParseFailure(errorMessage: message, errorCode: code);

  /// Parses an incoming file payload into candidate expenses.
  Future<ImportParseResult> parseIncomingFile({
    required String fileName,
    required List<int> bytes,
    required bool isProUser,
  }) async {
    if (bytes.length > maxImportFileBytes) {
      return _fail(
        'Import file exceeds maximum allowed size of 10 MB.',
        ImportParseErrorCode.fileTooLarge,
      );
    }
    try {
      final lowerName = fileName.toLowerCase();
      if (lowerName.endsWith('.json')) {
        return await _parseJsonPayload(utf8.decode(bytes, allowMalformed: true), fileName);
      }
      if (lowerName.endsWith('.xlsx')) {
        return await _parseXlsxPayload(bytes, isProUser: isProUser, fileName: fileName);
      }
      final text = utf8.decode(bytes, allowMalformed: true);
      if (text.trim().startsWith('{')) return await _parseJsonPayload(text, fileName);
      return await _dispatchTabularRows(CsvCodec.decode(text), isProUser, fileName);
    } on Object catch (e) {
      return _fail('Unable to parse file: $e', ImportParseErrorCode.unknown);
    }
  }

  Future<ImportParseResult> _parseXlsxPayload(
    List<int> bytes, {
    required bool isProUser,
    required String fileName,
  }) async {
    try {
      final sheets = XlsxWorkbookCodec.decode(bytes);
      if (sheets.isEmpty) {
        return _fail('The Excel workbook is empty.', ImportParseErrorCode.emptyWorkbook);
      }
      final targetSheet = sheets.firstWhere(
        (s) => s.name.toLowerCase().contains('spese') || s.name.toLowerCase().contains('expense'),
        orElse: () => sheets.first,
      );
      return await _dispatchTabularRows(targetSheet.rows, isProUser, fileName);
    } on Object catch (e) {
      return _fail('Unable to parse Excel file: $e', ImportParseErrorCode.invalidExcelFile);
    }
  }

  /// Persists all selected candidate expenses into the SQLite database.
  ///
  /// Automatically creates missing custom secondary tags.
  Future<int> commitImportedCandidates(List<ImportedExpenseCandidate> candidates) async {
    final selected = candidates.where((c) => c.isSelected).toList();
    if (selected.isEmpty) return 0;

    final existingCats = await store.categories.getCategories();
    final catByName = {for (final c in existingCats) c.name.toLowerCase(): c};

    var count = 0;
    for (final candidate in selected) {
      final tagCategoryIds = <CategoryId>[];

      for (final tagName in candidate.secondaryTagNames) {
        final key = tagName.trim().toLowerCase();
        if (key.isEmpty) continue;

        var cat = catByName[key];
        if (cat == null) {
          final newCat = Category(
            id: CategoryId('cat_${clock.now().microsecondsSinceEpoch}_${catByName.length}'),
            name: tagName.trim(),
            iconKey: candidate.suggestedIconKey ?? 'subscriptions',
            colorKey: candidate.suggestedColorKey ?? 'indigo',
          );
          await store.categories.saveCategory(newCat);
          catByName[key] = newCat;
          cat = newCat;
        }
        tagCategoryIds.add(cat.id);
      }

      await store.expenses.saveExpense(
        Expense(
          id: ExpenseId('exp_${clock.now().microsecondsSinceEpoch}_$count'),
          title: candidate.title,
          amount: candidate.amount,
          recurrence: candidate.recurrence,
          categoryIds: [
            candidate.primaryCategoryId,
            for (final id in tagCategoryIds)
              if (id != candidate.primaryCategoryId) id,
          ],
          startDate: candidate.startDate,
          endDate: candidate.endDate,
          isPaused: candidate.isPaused,
          reminderEnabled: candidate.reminderEnabled,
          isVariableAmount: candidate.isVariableAmount,
          lastBilledAmount: candidate.lastBilledAmount,
          lastBilledDate: candidate.lastBilledDate,
          notes: candidate.notes,
        ),
      );
      count++;
    }

    return count;
  }

  Future<ImportParseResult> _dispatchTabularRows(
    List<List<String>> rows,
    bool isProUser,
    String fileName,
  ) async {
    if (rows.length < 2) {
      return const ImportParseFailure(
        errorMessage: 'No data rows detected in the spreadsheet.',
        errorCode: ImportParseErrorCode.noSpreadsheetRows,
      );
    }

    // Try deterministic parse first (0ms, offline)
    final deterministicResult = await deterministicParser.parse(rows);
    if (deterministicResult != null && deterministicResult.isNotEmpty) {
      return ImportParseSuccess(
        candidates: deterministicResult,
        source: deterministicResult.first.source,
        fileName: fileName,
      );
    }

    // Unstructured table: fallback to Gemini AI for PRO users
    return await geminiConverter.convert(rows: rows, isProUser: isProUser, fileName: fileName);
  }

  /// Restores a full AlNetto JSON backup directly into SQLite via [backupService].
  Future<BackupImportSummary> restoreBackupJson(String jsonText) =>
      backupService.importBackupJson(jsonText);

  Future<ImportParseResult> _parseJsonPayload(String jsonText, String fileName) async {
    try {
      final Object? decoded = jsonDecode(jsonText);
      if (decoded is! Map<String, Object?>) {
        return const ImportParseFailure(
          errorMessage: 'Invalid JSON format: expected root object.',
          errorCode: ImportParseErrorCode.invalidJsonFormat,
        );
      }
      final rawExpenses = decoded['expenses'];
      final rawCategories = decoded['categories'];
      if ((rawExpenses != null && rawExpenses is! List<Object?>) ||
          (rawCategories != null && rawCategories is! List<Object?>)) {
        return const ImportParseFailure(
          errorMessage: 'Invalid JSON backup structure.',
          errorCode: ImportParseErrorCode.invalidJsonFormat,
        );
      }
      final isAlNettoBackup =
          decoded.containsKey('version') ||
          (decoded.containsKey('expenses') && decoded.containsKey('categories'));
      if (isAlNettoBackup) {
        return ImportParseBackupDetected(
          backupJson: jsonText,
          version: decoded['version'] is int ? decoded['version']! as int : 1,
          expensesCount: rawExpenses is List<Object?> ? rawExpenses.length : 0,
          categoriesCount: rawCategories is List<Object?> ? rawCategories.length : 0,
          hasProfile: decoded['userProfile'] != null,
          fileName: fileName,
        );
      }
      return _parseLegacyJsonToCandidates(decoded, fileName);
    } on Object catch (e) {
      return ImportParseFailure(
        errorMessage: 'Failed to read JSON backup: $e',
        errorCode: ImportParseErrorCode.invalidJsonFormat,
      );
    }
  }

  ImportParseResult _parseLegacyJsonToCandidates(Map<String, Object?> decoded, String fileName) {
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
          ? (DateTime.tryParse(exp['startDate']! as String) ?? clock.now())
          : clock.now();
      final rawEnd = exp['endDate'] is String ? DateTime.tryParse(exp['endDate']! as String) : null;
      final end = rawEnd != null && !rawEnd.isBefore(start) ? rawEnd : null;

      final recurrence = _parseLegacyRecurrence(exp, start);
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

  Recurrence? _parseLegacyRecurrence(Map<String, Object?> exp, DateTime start) {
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
