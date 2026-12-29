import 'package:alnetto/features/engagement/domain/review_milestone.dart';
import 'package:alnetto/features/engagement/infrastructure/fake_in_app_review_service.dart';
import 'package:alnetto/features/settings/application/data_backup_service.dart';
import 'package:alnetto/features/settings/application/data_export_import_service.dart';
import 'package:alnetto/features/settings/domain/export_format.dart';
import 'package:alnetto/features/settings/domain/import_parse_result.dart';
import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/infrastructure/csv_codec.dart';
import 'package:alnetto/features/settings/infrastructure/file_transfer_service.dart';
import 'package:alnetto/features/settings/infrastructure/xlsx_workbook_codec.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DataExportImportService', () {
    late AlNettoDataStore store;
    late FakeFileTransferService fileTransfer;
    late DataBackupService backupService;
    late DataExportImportService service;
    final fixedClock = FakeClock(DateTime.utc(2026, 4));

    setUp(() async {
      store = AlNettoDataStore.inMemory();
      fileTransfer = FakeFileTransferService();
      backupService = DataBackupService(store: store, clock: fixedClock);

      // Seed system pillars
      for (final cat in SystemCategories.all) {
        await store.categories.saveCategory(cat);
      }

      // Seed a test expense
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp_spotify_family'),
        title: 'Spotify Family Plan',
        amount: const Money.fromCents(1499),
        recurrence: const Monthly.fromTrusted(1),
        categoryIds: const [SystemCategories.subscriptionsId],
        startDate: DateTime.utc(2026),
      );
      await store.expenses.saveExpense(expense);

      service = DataExportImportService(
        store: store,
        clock: fixedClock,
        fileTransfer: fileTransfer,
        backupService: backupService,
      );
    });

    tearDown(() async {
      await store.close();
    });

    test('generates bytes for all supported export and template formats', () async {
      final jsonBytes = await service.generateExportBytes(ExportFormat.json);
      expect(jsonBytes, isNotEmpty);

      final csvBytes = await service.generateExportBytes(ExportFormat.csv);
      expect(csvBytes, isNotEmpty);
      final decodedCsv = CsvCodec.decode(String.fromCharCodes(csvBytes));
      expect(decodedCsv.length, 2); // header + 1 expense
      expect(decodedCsv[1][0], 'Spotify Family Plan');

      final xlsxBytes = await service.generateExportBytes(ExportFormat.xlsx);
      expect(xlsxBytes, isNotEmpty);
      final decodedSheets = XlsxWorkbookCodec.decode(xlsxBytes);
      expect(decodedSheets.length, 2); // Tab 1: Riepilogo, Tab 2: Spese Ricorrenti
      final summarySheet = decodedSheets.firstWhere((s) => s.name == 'Riepilogo');
      expect(summarySheet.rows.any((r) => r[0] == 'Entrata / Stipendio Mensile'), isTrue);
      expect(summarySheet.rows.any((r) => r[0] == 'Al Netto per te'), isTrue);

      final enXlsxBytes = await service.generateExportBytes(ExportFormat.xlsx, locale: 'en');
      final decodedEnSheets = XlsxWorkbookCodec.decode(enXlsxBytes);
      final enSummarySheet = decodedEnSheets.firstWhere((s) => s.name == 'Summary');
      expect(enSummarySheet.rows.any((r) => r[0] == 'Monthly Income / Salary'), isTrue);
      expect(enSummarySheet.rows.any((r) => r[0] == 'Safe to Spend'), isTrue);

      final tplCsv = await service.generateExportBytes(ExportFormat.templateCsv);
      expect(tplCsv, isNotEmpty);

      final tplXlsx = await service.generateExportBytes(ExportFormat.templateXlsx);
      expect(tplXlsx, isNotEmpty);
    });

    test('exportAndShare calls FileTransferService.shareFile with formatted file name', () async {
      await service.exportAndShare(ExportFormat.xlsx);

      expect(fileTransfer.sharedFiles.length, 1);
      final shared = fileTransfer.sharedFiles.first;
      expect(shared.fileName, 'alnetto_export_20260401.xlsx');
      expect(shared.mimeType, ExportFormat.xlsx.mimeType);
      expect(shared.bytes, isNotEmpty);
    });

    test('parseIncomingFile correctly handles and parses CSV standard export', () async {
      final csvBytes = await service.generateExportBytes(ExportFormat.csv);

      final result = await service.parseIncomingFile(
        fileName: 'export.csv',
        bytes: csvBytes,
        isProUser: false,
      );

      expect(result, isA<ImportParseSuccess>());
      final success = result as ImportParseSuccess;
      expect(success.candidates.length, 1);
      expect(success.candidates.first.title, 'Spotify Family Plan');
    });

    test(
      'commitImportedCandidates persists selected items and auto-creates missing custom tags',
      () async {
        final candidates = [
          ImportedExpenseCandidate(
            id: 'c1',
            title: 'Palestra FitExpress',
            amount: const Money.fromCents(2990),
            recurrence: const Monthly.fromTrusted(5),
            primaryCategoryId: SystemCategories.subscriptions.id,
            secondaryTagNames: const ['Fitness Custom Tag'],
            startDate: DateTime.utc(2026),
          ),
          ImportedExpenseCandidate(
            id: 'c2',
            title: 'Spesa Non Selezionata',
            amount: const Money.fromCents(5000),
            recurrence: const Monthly.fromTrusted(1),
            primaryCategoryId: SystemCategories.utilities.id,
            startDate: DateTime.utc(2026),
            isSelected: false, // Should be ignored
          ),
        ];

        final committed = await service.commitImportedCandidates(candidates);
        expect(committed, 1);

        final allExpenses = await store.expenses.getExpenses();
        expect(allExpenses.any((e) => e.title == 'Palestra FitExpress'), isTrue);
        expect(allExpenses.any((e) => e.title == 'Spesa Non Selezionata'), isFalse);

        final allCategories = await store.categories.getCategories();
        expect(allCategories.any((c) => c.name == 'Fitness Custom Tag'), isTrue);
      },
    );

    test(
      'exportAndShare with json format requests review for cleanBackupExported milestone',
      () async {
        final fakeReview = FakeInAppReviewService();
        final reviewService = DataExportImportService(
          store: store,
          clock: fixedClock,
          fileTransfer: fileTransfer,
          backupService: backupService,
          inAppReviewService: fakeReview,
        );

        await reviewService.exportAndShare(ExportFormat.json);

        expect(fileTransfer.sharedFiles.length, 1);
        expect(fakeReview.requestedMilestones, contains(ReviewMilestone.cleanBackupExported));
      },
    );

    test('exportAndShare with json format completes when review service throws', () async {
      final throwingReview = _ThrowingInAppReviewService();
      final reviewService = DataExportImportService(
        store: store,
        clock: fixedClock,
        fileTransfer: fileTransfer,
        backupService: backupService,
        inAppReviewService: throwingReview,
      );

      await reviewService.exportAndShare(ExportFormat.json);

      expect(fileTransfer.sharedFiles.length, 1);
    });

    test(
      'parseIncomingFile detects full AlNetto JSON backup and restores 1:1 via restoreBackupJson',
      () async {
        // 1. Export JSON from populated store
        final jsonBytes = await service.generateExportBytes(ExportFormat.json);

        // 2. Parse incoming JSON file
        final result = await service.parseIncomingFile(
          fileName: 'alnetto_backup.json',
          bytes: jsonBytes,
          isProUser: false,
        );

        expect(result, isA<ImportParseBackupDetected>());
        final backupDetected = result as ImportParseBackupDetected;
        expect(backupDetected.version, equals(DataBackupService.currentSchemaVersion));
        expect(backupDetected.expensesCount, equals(1));
        expect(backupDetected.categoriesCount, equals(SystemCategories.all.length));

        // 3. Create fresh target store and restore into it
        final freshStore = AlNettoDataStore.inMemory();
        addTearDown(freshStore.close);
        final freshBackupService = DataBackupService(store: freshStore, clock: fixedClock);
        final freshImportService = DataExportImportService(
          store: freshStore,
          clock: fixedClock,
          fileTransfer: fileTransfer,
          backupService: freshBackupService,
        );

        final summary = await freshImportService.restoreBackupJson(backupDetected.backupJson);
        expect(summary.expensesCount, equals(1));
        expect(summary.categoriesCount, equals(SystemCategories.all.length));

        final restoredExpenses = await freshStore.expenses.getExpenses();
        expect(restoredExpenses.length, equals(1));
        expect(restoredExpenses.first.title, equals('Spotify Family Plan'));
        expect(restoredExpenses.first.amount, equals(const Money.fromCents(1499)));
      },
    );

    test('DeterministicTabularImportParser parses decimal Euros and explicit cents without double inaccuracies', () async {
      const csvContent = '''
title,amount,primary_category_id
Netflix,15.50,cat-subscriptions
Gym,45,cat-subscriptions
Rent,"1.250,50",cat-leases
''';
      final result = await service.parseIncomingFile(
        fileName: 'test.csv',
        bytes: csvContent.codeUnits,
        isProUser: false,
      );

      expect(result, isA<ImportParseSuccess>());
      final success = result as ImportParseSuccess;
      expect(success.candidates.length, equals(3));
      expect(success.candidates[0].amount, equals(const Money.fromCents(1550)));
      expect(success.candidates[1].amount, equals(const Money.fromCents(4500)));
      expect(success.candidates[2].amount, equals(const Money.fromCents(125050)));
    });

    test('CSV and XLSX round-trip preserves variable-bill and reminder fields', () async {
      final variableExpense = Expense(
        id: const ExpenseId.fromTrusted('exp_variable_gas'),
        title: 'Bolletta Gas Casa',
        amount: const Money.fromCents(8500),
        recurrence: const EveryNMonths.fromTrusted(intervalMonths: 2, dayOfMonth: 12),
        categoryIds: const [SystemCategories.utilitiesId],
        startDate: DateTime.utc(2026),
        isVariableAmount: true,
        lastBilledAmount: const Money.fromCents(9125),
        lastBilledDate: DateTime.utc(2026, 3, 20),
        reminderEnabled: false,
      );
      await store.expenses.saveExpense(variableExpense);

      for (final format in [ExportFormat.csv, ExportFormat.xlsx]) {
        final bytes = await service.generateExportBytes(format);
        final parsed = await service.parseIncomingFile(
          fileName: 'roundtrip.${format.extension}',
          bytes: bytes,
          isProUser: false,
        );
        expect(parsed, isA<ImportParseSuccess>());
        final success = parsed as ImportParseSuccess;

        final targetStore = AlNettoDataStore.inMemory();
        addTearDown(targetStore.close);
        for (final cat in SystemCategories.all) {
          await targetStore.categories.saveCategory(cat);
        }
        final targetImport = DataExportImportService(
          store: targetStore,
          clock: fixedClock,
          fileTransfer: fileTransfer,
          backupService: DataBackupService(store: targetStore, clock: fixedClock),
        );

        await targetImport.commitImportedCandidates(success.candidates);
        final restored = (await targetStore.expenses.getExpenses()).firstWhere(
          (e) => e.title == 'Bolletta Gas Casa',
        );
        expect(restored.isVariableAmount, isTrue);
        expect(restored.lastBilledAmount, const Money.fromCents(9125));
        expect(restored.lastBilledDate?.year, 2026);
        expect(restored.lastBilledDate?.month, 3);
        expect(restored.lastBilledDate?.day, 20);
        expect(restored.reminderEnabled, isFalse);
      }
    });

    test('commitImportedCandidates evaluates expense review milestones after import', () async {
      final reviewClock = FakeClock(DateTime.utc(2026, 4));
      final fakeReview = FakeInAppReviewService(clock: reviewClock);
      reviewClock.advance(const Duration(days: 10));

      final reviewImportService = DataExportImportService(
        store: store,
        clock: reviewClock,
        fileTransfer: fileTransfer,
        backupService: backupService,
        inAppReviewService: fakeReview,
      );

      final candidates = [
        for (var i = 0; i < 10; i++)
          ImportedExpenseCandidate(
            id: 'imp_$i',
            title: 'Imported Service $i',
            amount: const Money.fromCents(999),
            recurrence: const Monthly.fromTrusted(1),
            primaryCategoryId: SystemCategories.subscriptions.id,
            startDate: DateTime.utc(2026),
          ),
      ];

      final committed = await reviewImportService.commitImportedCandidates(candidates);
      expect(committed, 10);
      expect(fakeReview.requestedMilestones, contains(ReviewMilestone.tenthExpenseSaved));
      expect(fakeReview.metrics.promptCount, 1);
    });

    test('commitImportedCandidates rolls back atomically on persistence failure', () async {
      final beforeExpenses = await store.expenses.getExpenses();
      final beforeCategories = await store.categories.getCategories();

      final candidates = [
        ImportedExpenseCandidate(
          id: 'ok-1',
          title: 'Temp Valid Expense',
          amount: const Money.fromCents(1990),
          recurrence: const Monthly.fromTrusted(5),
          primaryCategoryId: SystemCategories.subscriptions.id,
          secondaryTagNames: const ['RollbackTag'],
          startDate: DateTime.utc(2026),
        ),
        ImportedExpenseCandidate(
          id: 'bad-fk-2',
          title: 'Broken FK Expense',
          amount: const Money.fromCents(2990),
          recurrence: const Monthly.fromTrusted(5),
          primaryCategoryId: const CategoryId.fromTrusted('cat-missing-fk'),
          startDate: DateTime.utc(2026),
        ),
      ];

      await expectLater(service.commitImportedCandidates(candidates), throwsA(anything));

      final afterExpenses = await store.expenses.getExpenses();
      final afterCategories = await store.categories.getCategories();
      expect(afterExpenses, hasLength(beforeExpenses.length));
      expect(afterExpenses.any((e) => e.title == 'Temp Valid Expense'), isFalse);
      expect(afterCategories, hasLength(beforeCategories.length));
      expect(afterCategories.any((c) => c.name == 'RollbackTag'), isFalse);
    });

    test('parseIncomingFile enriches template rows via LocalSmartCategorizer and respects hidden pillars', () async {
      await store.categories.hideCategory(SystemCategories.utilitiesId);
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-hist-gym'),
          title: 'Palestra Virgin Active',
          amount: const Money.fromCents(8900),
          recurrence: const Monthly.fromTrusted(1),
          categoryIds: const [SystemCategories.careId],
          startDate: DateTime.utc(2026),
        ),
      );

      const csv = 'Titolo,Importo\nPalestra Virgin Active,89.00\nBolletta Acqua,40.00\n';
      final result = await service.parseIncomingFile(
        fileName: 'template.csv',
        bytes: csv.codeUnits,
        isProUser: false,
      );

      expect(result, isA<ImportParseSuccess>());
      final success = result as ImportParseSuccess;
      expect(success.candidates, hasLength(2));
      expect(success.candidates[0].primaryCategoryId, SystemCategories.careId);
      expect(success.candidates[1].primaryCategoryId, isNot(SystemCategories.utilitiesId));
    });
  });
}

class _ThrowingInAppReviewService extends FakeInAppReviewService {
  @override
  Future<bool> requestReviewIfEligible({required ReviewMilestone milestone}) async =>
      throw StateError('review failed');
}
