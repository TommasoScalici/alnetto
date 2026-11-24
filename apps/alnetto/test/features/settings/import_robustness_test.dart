import 'dart:convert';
import 'dart:ui';

import 'package:alnetto/features/settings/application/data_backup_service.dart';
import 'package:alnetto/features/settings/application/data_export_import_service.dart';
import 'package:alnetto/features/settings/domain/import_parse_result.dart';
import 'package:alnetto/features/settings/infrastructure/backup_json_codec.dart';
import 'package:alnetto/features/settings/infrastructure/file_transfer_service.dart';
import 'package:alnetto/features/settings/infrastructure/xlsx_workbook_codec.dart';
import 'package:alnetto/features/settings/presentation/import_error_localizer.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Import robustness (H7)', () {
    late AlNettoDataStore store;
    late DataExportImportService service;
    final fixedClock = FakeClock(DateTime.utc(2026, 4));

    setUp(() async {
      store = AlNettoDataStore.inMemory();
      for (final cat in SystemCategories.all) {
        await store.categories.saveCategory(cat);
      }
      service = DataExportImportService(
        store: store,
        clock: fixedClock,
        fileTransfer: FakeFileTransferService(),
        backupService: DataBackupService(store: store, clock: fixedClock),
      );
    });

    tearDown(() async {
      await store.close();
    });

    test('parseIncomingFile rejects oversized files (> 10 MB) with fileTooLarge', () async {
      final oversized = List<int>.filled(DataExportImportService.maxImportFileBytes + 1, 65);

      final result = await service.parseIncomingFile(
        fileName: 'huge.csv',
        bytes: oversized,
        isProUser: true,
      );

      expect(result, isA<ImportParseFailure>());
      expect((result as ImportParseFailure).errorCode, ImportParseErrorCode.fileTooLarge);
    });

    test('parseIncomingFile catches corrupted and empty .xlsx payloads without throwing', () async {
      final corruptedResult = await service.parseIncomingFile(
        fileName: 'corrupted.xlsx',
        bytes: const [0x50, 0x4B, 0x03, 0x04, 0x00, 0xFF, 0xAA],
        isProUser: false,
      );
      expect(corruptedResult, isA<ImportParseFailure>());
      expect(
        (corruptedResult as ImportParseFailure).errorCode,
        ImportParseErrorCode.invalidExcelFile,
      );

      final emptyArchive = Archive()..addFile(ArchiveFile.string('xl/workbook.xml', '<workbook/>'));
      final emptyXlsxBytes = ZipEncoder().encode(emptyArchive);
      final emptyResult = await service.parseIncomingFile(
        fileName: 'empty.xlsx',
        bytes: emptyXlsxBytes,
        isProUser: false,
      );
      expect(emptyResult, isA<ImportParseFailure>());
      expect((emptyResult as ImportParseFailure).errorCode, ImportParseErrorCode.emptyWorkbook);
    });

    test(
      'CSV parser enforces Money bounds, positive amounts, interval >= 2, and endDate',
      () async {
        const csvDecimal = '''
title,amount,frequenza,intervallo_mesi,data_inizio,data_fine
Negative,-15.50,mensile,,2026-04-01,
ValidTrim,19.99,everyNMonths,1,2026-04-01,2026-03-01
''';
        final decimalResult = await service.parseIncomingFile(
          fileName: 'mixed.csv',
          bytes: utf8.encode(csvDecimal),
          isProUser: false,
        );
        expect(decimalResult, isA<ImportParseSuccess>());
        final decimalCandidates = (decimalResult as ImportParseSuccess).candidates;
        expect(decimalCandidates, hasLength(1));
        expect(decimalCandidates.single.title, 'ValidTrim');
        expect(decimalCandidates.single.amount, const Money.fromCents(1999));
        expect(
          decimalCandidates.single.recurrence,
          const EveryNMonths.fromTrusted(intervalMonths: 2, dayOfMonth: 1),
        );
        expect(decimalCandidates.single.endDate, isNull);

        const csvCents = '''
title,amount_cents
TooBig,100000000
MaxAllowed,99999999
''';
        final centsResult = await service.parseIncomingFile(
          fileName: 'cents.csv',
          bytes: utf8.encode(csvCents),
          isProUser: false,
        );
        expect(centsResult, isA<ImportParseSuccess>());
        final centsCandidates = (centsResult as ImportParseSuccess).candidates;
        expect(centsCandidates, hasLength(1));
        expect(centsCandidates.single.title, 'MaxAllowed');
        expect(centsCandidates.single.amount, const Money.fromCents(Money.maxAllowedMinorUnits));
      },
    );

    test(
      'legacy JSON parser handles invalid types, Money overflow, and out-of-range fields',
      () async {
        final legacyJson = jsonEncode({
          'expenses': [
            {
              'title': 'Bad Types',
              'amount': {'minorUnits': 'abc'},
              'categoryIds': 123,
            },
            {
              'title': 'Overflow',
              'amount': {'minorUnits': Money.maxAllowedMinorUnits + 1},
            },
            {
              'title': 'Clamped Valid',
              'amount': {'minorUnits': 2500, 'currency': 'EUR'},
              'recurrenceKind': 'everyNMonths',
              'recurrenceDayOfMonth': 99,
              'recurrenceIntervalMonths': 1,
              'recurrenceMonth': 13,
              'recurrenceWeekday': 0,
              'categoryIds': [123],
              'startDate': '2026-04-10T00:00:00.000Z',
              'endDate': '2026-03-01T00:00:00.000Z',
            },
          ],
        });

        final result = await service.parseIncomingFile(
          fileName: 'legacy.txt',
          bytes: utf8.encode(legacyJson),
          isProUser: false,
        );

        expect(result, isA<ImportParseSuccess>());
        final candidate = (result as ImportParseSuccess).candidates.single;
        expect(candidate.title, 'Clamped Valid');
        expect(candidate.amount, const Money.fromCents(2500));
        expect(
          candidate.recurrence,
          const EveryNMonths.fromTrusted(intervalMonths: 2, dayOfMonth: 31),
        );
        expect(candidate.primaryCategoryId, SystemCategories.subscriptionsId);
        expect(candidate.endDate, isNull);
      },
    );

    test('malformed JSON payloads return invalidJsonFormat cleanly', () async {
      for (final payload in ['{broken', '[]', '{"version": 2, "expenses": {}}']) {
        final result = await service.parseIncomingFile(
          fileName: 'bad.json',
          bytes: utf8.encode(payload),
          isProUser: false,
        );
        expect(result, isA<ImportParseFailure>());
        expect((result as ImportParseFailure).errorCode, ImportParseErrorCode.invalidJsonFormat);
      }
    });

    test('BackupJsonCodec rejects oversized Money, bad types, and domain invariant errors', () {
      Map<String, Object?> validExpenseMap() => {
        'id': 'exp-1',
        'title': 'Fibra',
        'amount': {'minorUnits': 2990, 'currency': 'EUR'},
        'recurrence': {'type': 'monthly', 'dayOfMonth': 10},
        'categoryIds': ['cat-utilities'],
        'startDate': '2026-04-01T00:00:00.000Z',
      };

      expect(
        () => BackupJsonCodec.decodeExpense({
          ...validExpenseMap(),
          'amount': {'minorUnits': Money.maxAllowedMinorUnits + 1, 'currency': 'EUR'},
        }),
        throwsFormatException,
      );
      expect(
        () => BackupJsonCodec.decodeExpense({
          ...validExpenseMap(),
          'lastBilledAmount': {'minorUnits': Money.maxAllowedMinorUnits + 1, 'currency': 'EUR'},
        }),
        throwsFormatException,
      );
      expect(
        () => BackupJsonCodec.decodeIncomeOverride({
          'id': 'ovr-1',
          'yearMonth': '2026-04',
          'amount': {'minorUnits': Money.maxAllowedMinorUnits + 1, 'currency': 'EUR'},
        }),
        throwsFormatException,
      );
      expect(
        () => BackupJsonCodec.decodeUserProfile({
          'id': 'usr-1',
          'baseMonthlyIncome': {'minorUnits': Money.maxAllowedMinorUnits + 1, 'currency': 'EUR'},
        }),
        throwsFormatException,
      );

      // Bad runtime types -> FormatException (never TypeError)
      expect(
        () => BackupJsonCodec.decodeExpense({
          ...validExpenseMap(),
          'amount': {'minorUnits': '100'},
        }),
        throwsFormatException,
      );
      expect(
        () => BackupJsonCodec.decodeExpense({...validExpenseMap(), 'id': 42}),
        throwsFormatException,
      );
      expect(
        () => BackupJsonCodec.decodeExpense({...validExpenseMap(), 'categoryIds': 'cat-1'}),
        throwsFormatException,
      );
      expect(
        () => BackupJsonCodec.decodeExpense({...validExpenseMap(), 'isPaused': 'yes'}),
        throwsFormatException,
      );

      // Domain invariant violations -> FormatException (never ArgumentError)
      expect(
        () => BackupJsonCodec.decodeExpense({
          ...validExpenseMap(),
          'endDate': '2026-03-01T00:00:00.000Z',
        }),
        throwsFormatException,
      );
      expect(
        () => BackupJsonCodec.decodeExpense({
          ...validExpenseMap(),
          'recurrence': {'type': 'monthly', 'dayOfMonth': 99},
        }),
        throwsFormatException,
      );
      expect(
        () => BackupJsonCodec.decodeExpense({
          ...validExpenseMap(),
          'recurrence': {'type': 'everyNMonths', 'intervalMonths': 1, 'dayOfMonth': 10},
        }),
        throwsFormatException,
      );
      expect(
        () => BackupJsonCodec.decodeExpense({
          ...validExpenseMap(),
          'recurrence': {'type': 'yearly', 'month': 13, 'dayOfMonth': 10},
        }),
        throwsFormatException,
      );
      expect(
        () => BackupJsonCodec.decodeExpense({
          ...validExpenseMap(),
          'recurrence': {'type': 'weekly', 'weekday': 0},
        }),
        throwsFormatException,
      );
      expect(
        () => BackupJsonCodec.decodeExpense({
          ...validExpenseMap(),
          'categoryIds': ['cat-utilities', 'cat-utilities'],
        }),
        throwsFormatException,
      );
      expect(
        () => BackupJsonCodec.decodeUserProfile({'id': 'usr-1', 'reminderHour': 25}),
        throwsFormatException,
      );
    });

    test('XlsxWorkbookCodec rejects archives exceeding maxUncompressedBytes', () {
      final bytes = XlsxWorkbookCodec.encode([
        const XlsxSheet(
          name: 'Spese Ricorrenti',
          rows: [
            ['Titolo', 'Importo'],
            ['Netflix', '15.99'],
          ],
        ),
      ]);

      expect(
        () => XlsxWorkbookCodec.decode(bytes, maxUncompressedBytes: 64),
        throwsFormatException,
      );
    });

    test('localizeImportParseError returns localized non-empty text for every error code', () {
      final itL10n = lookupAppLocalizations(const Locale('it'));
      final enL10n = lookupAppLocalizations(const Locale('en'));

      for (final code in ImportParseErrorCode.values) {
        final itText = localizeImportParseError(itL10n, code);
        final enText = localizeImportParseError(enL10n, code);
        expect(itText.trim(), isNotEmpty);
        expect(enText.trim(), isNotEmpty);
        expect(itText, isNot(equals(enText)));
      }
    });
  });
}
