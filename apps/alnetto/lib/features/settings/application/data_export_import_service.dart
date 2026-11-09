import 'dart:convert';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/engagement/domain/review_milestone.dart';
import 'package:alnetto/features/engagement/infrastructure/in_app_review_service.dart';
import 'package:alnetto/features/expenses/infrastructure/gemini_smart_categorizer_config.dart';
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
  final store = ref.watch(dataStoreProvider);
  final clock = ref.watch(clockProvider);
  final fileTransfer = ref.watch(fileTransferServiceProvider);
  final backupService = ref.watch(dataBackupServiceProvider);
  final inAppReview = ref.watch(inAppReviewServiceProvider);

  return DataExportImportService(
    store: store,
    clock: clock,
    fileTransfer: fileTransfer,
    backupService: backupService,
    inAppReviewService: inAppReview,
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
       geminiConverter =
           geminiConverter ??
           GeminiTabularImportConverter(apiKey: GeminiSmartCategorizerConfig.apiKey, clock: clock);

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

    final bytes = await generateExportBytes(format);
    await fileTransfer.shareFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: format.mimeType,
      subject: 'AlNetto Export ($dateStr)',
    );

    if (format == ExportFormat.json) {
      await inAppReviewService?.requestReviewIfEligible(
        milestone: ReviewMilestone.cleanBackupExported,
      );
    }
  }

  /// Parses an incoming file payload into candidate expenses.
  Future<ImportParseResult> parseIncomingFile({
    required String fileName,
    required List<int> bytes,
    required bool isProUser,
  }) async {
    final lowerName = fileName.toLowerCase();

    // 1. JSON Backup file detection
    if (lowerName.endsWith('.json')) {
      final jsonText = utf8.decode(bytes, allowMalformed: true);
      return await _parseJsonPayload(jsonText, fileName);
    }

    // 2. Excel OpenXML file (.xlsx)
    if (lowerName.endsWith('.xlsx')) {
      try {
        final sheets = XlsxWorkbookCodec.decode(bytes);
        if (sheets.isEmpty) {
          return const ImportParseFailure(errorMessage: 'The Excel workbook is empty.');
        }

        // Prefer "Spese Ricorrenti" or the first non-empty sheet
        final targetSheet = sheets.firstWhere(
          (s) => s.name.toLowerCase().contains('spese') || s.name.toLowerCase().contains('expense'),
          orElse: () => sheets.first,
        );

        return await _dispatchTabularRows(targetSheet.rows, isProUser, fileName);
      } on Exception catch (e) {
        return ImportParseFailure(errorMessage: 'Unable to parse Excel file: $e');
      }
    }

    // 3. CSV or text file
    final text = utf8.decode(bytes, allowMalformed: true);
    if (text.trim().startsWith('{')) {
      return await _parseJsonPayload(text, fileName);
    }

    final rows = CsvCodec.decode(text);
    return await _dispatchTabularRows(rows, isProUser, fileName);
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

      final categoryIds = <CategoryId>[
        candidate.primaryCategoryId,
        for (final id in tagCategoryIds)
          if (id != candidate.primaryCategoryId) id,
      ];

      final expense = Expense(
        id: ExpenseId('exp_${clock.now().microsecondsSinceEpoch}_$count'),
        title: candidate.title,
        amount: candidate.amount,
        recurrence: candidate.recurrence,
        categoryIds: categoryIds,
        startDate: candidate.startDate,
        endDate: candidate.endDate,
        isPaused: candidate.isPaused,
        notes: candidate.notes,
      );

      await store.expenses.saveExpense(expense);
      count++;
    }

    return count;
  }

  Future<ImportParseResult> _dispatchTabularRows(
    List<List<String>> rows,
    bool isProUser,
    String fileName,
  ) async {
    if (rows.isEmpty || rows.length < 2) {
      return const ImportParseFailure(errorMessage: 'No data rows detected in the spreadsheet.');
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
  Future<BackupImportSummary> restoreBackupJson(String jsonText) async {
    return await backupService.importBackupJson(jsonText);
  }

  Future<ImportParseResult> _parseJsonPayload(String jsonText, String fileName) async {
    try {
      final dynamic decoded = jsonDecode(jsonText);
      if (decoded is! Map<String, dynamic>) {
        return const ImportParseFailure(errorMessage: 'Invalid JSON format: expected root object.');
      }

      final isAlNettoBackup =
          decoded.containsKey('version') ||
          (decoded.containsKey('expenses') && decoded.containsKey('categories'));

      if (isAlNettoBackup) {
        final version = decoded['version'] as int? ?? 1;
        final rawExpenses = decoded['expenses'] as List<dynamic>? ?? const [];
        final rawCategories = decoded['categories'] as List<dynamic>? ?? const [];
        final hasProfile = decoded['userProfile'] != null;

        return ImportParseBackupDetected(
          backupJson: jsonText,
          version: version,
          expensesCount: rawExpenses.length,
          categoriesCount: rawCategories.length,
          hasProfile: hasProfile,
          fileName: fileName,
        );
      }

      return _parseLegacyJsonToCandidates(decoded, fileName);
    } on Object catch (e) {
      return ImportParseFailure(errorMessage: 'Failed to read JSON backup: $e');
    }
  }

  ImportParseResult _parseLegacyJsonToCandidates(Map<String, dynamic> decoded, String fileName) {
    final rawExpenses = decoded['expenses'] as List<dynamic>? ?? const [];
    final candidates = <ImportedExpenseCandidate>[];

    for (var i = 0; i < rawExpenses.length; i++) {
      final exp = rawExpenses[i];
      if (exp is! Map<String, dynamic>) continue;

      final title = exp['title'] as String? ?? '';
      var cents = 0;
      if (exp['amount'] is Map<String, dynamic>) {
        cents = (exp['amount'] as Map<String, dynamic>)['minorUnits'] as int? ?? 0;
      } else if (exp['amountMinorUnits'] is int) {
        cents = exp['amountMinorUnits'] as int;
      }

      if (title.isEmpty || cents <= 0) continue;

      Recurrence recurrence;
      if (exp['recurrence'] is Map<String, dynamic>) {
        recurrence = BackupJsonCodec.decodeRecurrence(exp['recurrence'] as Map<String, dynamic>);
      } else {
        final kind = exp['recurrenceKind'] as String? ?? 'monthly';
        final dom = exp['recurrenceDayOfMonth'] as int?;
        final weekday = exp['recurrenceWeekday'] as int?;
        final interval = exp['recurrenceIntervalMonths'] as int?;
        final month = exp['recurrenceMonth'] as int?;
        final start = DateTime.tryParse(exp['startDate'] as String? ?? '') ?? clock.now();

        recurrence = switch (kind) {
          'weekly' => Weekly(weekday ?? start.weekday),
          'everyNMonths' => EveryNMonths(
            intervalMonths: interval ?? 2,
            dayOfMonth: dom ?? start.day,
          ),
          'yearly' => Yearly(month: month ?? start.month, dayOfMonth: dom ?? start.day),
          _ => Monthly(dom ?? start.day),
        };
      }

      final rawCatIds = (exp['categoryIds'] as List<dynamic>?)?.cast<String>() ?? const [];
      final primaryCatIdStr = rawCatIds.isNotEmpty ? rawCatIds.first : 'cat-subscriptions';
      final start = DateTime.tryParse(exp['startDate'] as String? ?? '') ?? clock.now();
      final end = DateTime.tryParse(exp['endDate'] as String? ?? '');
      final isPaused = exp['isPaused'] as bool? ?? false;
      final notes = exp['notes'] as String?;

      candidates.add(
        ImportedExpenseCandidate(
          id: 'json_candidate_$i',
          title: title,
          amount: Money.fromCents(cents),
          recurrence: recurrence,
          primaryCategoryId: CategoryId.fromTrusted(primaryCatIdStr),
          startDate: start,
          endDate: end,
          isPaused: isPaused,
          notes: notes,
        ),
      );
    }

    if (candidates.isEmpty) {
      return const ImportParseFailure(errorMessage: 'No expenses found in the JSON backup.');
    }

    return ImportParseSuccess(
      candidates: candidates,
      source: ImportCandidateSource.deterministicStandard,
      fileName: fileName,
    );
  }
}
