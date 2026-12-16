import 'dart:async';
import 'dart:convert';

import 'package:alnetto/features/settings/application/data_export_import_service.dart';
import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/infrastructure/backup_json_codec.dart';
import 'package:alnetto/features/settings/infrastructure/file_transfer_service.dart';
import 'package:alnetto/features/settings/presentation/widgets/backup_restore_confirm_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/import_review_bottom_sheet.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

class _SheetLauncher extends StatelessWidget {
  const _SheetLauncher();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () => unawaited(DataImportBottomSheet.show(context)),
          child: const Text('Apri import'),
        ),
      ),
    );
  }
}

void main() {
  group('DataImportBottomSheet Widget Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;
    late FakeFileTransferService fileTransfer;

    const restoredCategory = SystemCategories.subscriptions;
    final restoredExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-restored-1'),
      title: 'Spotify Premium',
      amount: const Money.fromCents(1199),
      recurrence: const Monthly.fromTrusted(15),
      categoryIds: const [SystemCategories.subscriptionsId],
      startDate: DateTime.utc(2026),
    );

    String buildBackupJson() {
      return jsonEncode({
        'version': 2,
        'appVersion': '1.0.0',
        'exportedAt': kFixtureReferenceDate.toUtc().toIso8601String(),
        'categories': [BackupJsonCodec.encodeCategory(restoredCategory)],
        'expenses': [BackupJsonCodec.encodeExpense(restoredExpense)],
        'incomeOverrides': const <Map<String, dynamic>>[],
      });
    }

    setUp(() {
      fakeClock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      fileTransfer = FakeFileTransferService();
    });

    tearDown(() async {
      await store.close();
    });

    testWidgets(
      'restores JSON backup after confirmation and shows success snackbar while sheet was still mounted',
      (tester) async {
        fileTransfer.queuedPickFiles.add(
          PickedTransferFile(name: 'alnetto_backup.json', bytes: utf8.encode(buildBackupJson())),
        );

        await tester.pumpAlNetto(
          store: store,
          clock: fakeClock,
          overrides: [fileTransferServiceProvider.overrideWithValue(fileTransfer)],
          child: const _SheetLauncher(),
        );

        await tester.tap(find.text('Apri import'));
        await tester.pumpAndSettle();
        expect(find.byType(DataImportBottomSheet), findsOneWidget);

        await tester.tap(find.text('Seleziona file (.xlsx, .csv, .json)'));
        await tester.pumpAndSettle();

        expect(find.byType(BackupRestoreConfirmDialog), findsOneWidget);
        expect(find.byType(DataImportBottomSheet), findsOneWidget);

        await tester.tap(find.widgetWithText(FilledButton, 'Ripristina'));
        await tester.pumpAndSettle();

        expect(find.byType(BackupRestoreConfirmDialog), findsNothing);
        expect(find.byType(DataImportBottomSheet), findsNothing);
        expect(find.text('Dati ripristinati con successo: 1 categoria, 1 spesa.'), findsOneWidget);

        final savedExpenses = await store.expenses.getExpenses();
        expect(savedExpenses, hasLength(1));
        expect(savedExpenses.first.title, equals('Spotify Premium'));
      },
    );

    testWidgets('canceling JSON backup confirmation leaves data untouched and keeps sheet open', (
      tester,
    ) async {
      fileTransfer.queuedPickFiles.add(
        PickedTransferFile(name: 'alnetto_backup.json', bytes: utf8.encode(buildBackupJson())),
      );

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [fileTransferServiceProvider.overrideWithValue(fileTransfer)],
        child: const _SheetLauncher(),
      );

      await tester.tap(find.text('Apri import'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Seleziona file (.xlsx, .csv, .json)'));
      await tester.pumpAndSettle();

      expect(find.byType(BackupRestoreConfirmDialog), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Annulla'));
      await tester.pumpAndSettle();

      expect(find.byType(BackupRestoreConfirmDialog), findsNothing);
      expect(find.byType(DataImportBottomSheet), findsOneWidget);
      expect(await store.expenses.getExpenses(), isEmpty);
    });

    testWidgets(
      'imports CSV candidates via review sheet, closes import sheet, and shows success snackbar',
      (tester) async {
        const csvContent =
            'Titolo,Importo,Frequenza,Giorno/GiornoSettimana,Categoria,Note\n'
            'Netflix,15.99,Mensile,10,Abbonamenti,\n';
        fileTransfer.queuedPickFiles.add(
          PickedTransferFile(name: 'spese.csv', bytes: utf8.encode(csvContent)),
        );

        await store.categories.saveCategory(restoredCategory);

        await tester.pumpAlNetto(
          store: store,
          clock: fakeClock,
          overrides: [fileTransferServiceProvider.overrideWithValue(fileTransfer)],
          child: const _SheetLauncher(),
        );

        await tester.tap(find.text('Apri import'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Seleziona file (.xlsx, .csv, .json)'));
        await tester.pumpAndSettle();

        expect(find.byType(ImportReviewBottomSheet), findsOneWidget);
        expect(find.byType(DataImportBottomSheet), findsOneWidget);

        await tester.tap(find.text('Importa 1 spesa'));
        await tester.pumpAndSettle();

        expect(find.byType(ImportReviewBottomSheet), findsNothing);
        expect(find.byType(DataImportBottomSheet), findsNothing);
        expect(find.text('Importazione completata: 1 spesa aggiunta!'), findsOneWidget);

        final savedExpenses = await store.expenses.getExpenses();
        expect(savedExpenses, hasLength(1));
        expect(savedExpenses.first.title, equals('Netflix'));
      },
    );

    testWidgets('shows localized Italian error SnackBar on corrupted .xlsx and resets loading', (
      tester,
    ) async {
      fileTransfer.queuedPickFiles.add(
        const PickedTransferFile(name: 'broken.xlsx', bytes: [0x50, 0x4B, 0x03, 0x04, 0xFF]),
      );

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [fileTransferServiceProvider.overrideWithValue(fileTransfer)],
        child: const _SheetLauncher(),
      );

      await tester.tap(find.text('Apri import'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Seleziona file (.xlsx, .csv, .json)'));
      await tester.pumpAndSettle();

      expect(
        find.text('Impossibile leggere il file Excel. Verifica che non sia danneggiato.'),
        findsOneWidget,
      );
      expect(find.byType(DataImportBottomSheet), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Seleziona file (.xlsx, .csv, .json)'),
      );
      expect(button.onPressed, isNotNull);
    });

    testWidgets('shows localized Italian size-limit SnackBar for oversized files (> 10 MB)', (
      tester,
    ) async {
      fileTransfer.queuedPickFiles.add(
        PickedTransferFile(
          name: 'oversized.csv',
          bytes: List<int>.filled(DataExportImportService.maxImportFileBytes + 1, 65),
        ),
      );

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [fileTransferServiceProvider.overrideWithValue(fileTransfer)],
        child: const _SheetLauncher(),
      );

      await tester.tap(find.text('Apri import'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Seleziona file (.xlsx, .csv, .json)'));
      await tester.pumpAndSettle();

      expect(find.text('Il file supera la dimensione massima consentita (10 MB).'), findsOneWidget);
      expect(find.byType(DataImportBottomSheet), findsOneWidget);
    });

    testWidgets('shows localized Italian error SnackBar when confirmed JSON backup is invalid', (
      tester,
    ) async {
      final invalidVersionBackup = jsonEncode({
        'version': 99,
        'categories': const <Map<String, dynamic>>[],
        'expenses': const <Map<String, dynamic>>[],
      });
      fileTransfer.queuedPickFiles.add(
        PickedTransferFile(name: 'future_backup.json', bytes: utf8.encode(invalidVersionBackup)),
      );

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [fileTransferServiceProvider.overrideWithValue(fileTransfer)],
        child: const _SheetLauncher(),
      );

      await tester.tap(find.text('Apri import'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Seleziona file (.xlsx, .csv, .json)'));
      await tester.pumpAndSettle();
      expect(find.byType(BackupRestoreConfirmDialog), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Ripristina'));
      await tester.pumpAndSettle();

      expect(find.text('Il file JSON non è valido o è danneggiato.'), findsOneWidget);
      expect(find.byType(DataImportBottomSheet), findsOneWidget);
    });

    testWidgets(
      'ImportReviewBottomSheet handles non-EUR and mixed-currency candidates without CurrencyMismatchException',
      (tester) async {
        final candidates = [
          ImportedExpenseCandidate(
            id: 'usd-1',
            title: 'Cloud Hosting',
            amount: const Money.fromCents(2000, Currency.usd),
            recurrence: const Monthly.fromTrusted(1),
            primaryCategoryId: SystemCategories.subscriptionsId,
            startDate: DateTime.utc(2026),
          ),
          ImportedExpenseCandidate(
            id: 'eur-2',
            title: 'EU Tool',
            amount: const Money.fromCents(1000),
            recurrence: const Monthly.fromTrusted(1),
            primaryCategoryId: SystemCategories.subscriptionsId,
            startDate: DateTime.utc(2026),
          ),
        ];

        await tester.pumpAlNetto(
          store: store,
          clock: fakeClock,
          locale: const Locale('en', 'US'),
          child: Scaffold(
            body: ImportReviewBottomSheet(initialCandidates: candidates, onCommit: (_) async => 0),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(ImportReviewBottomSheet), findsOneWidget);
        expect(find.textContaining(r'$20.00'), findsWidgets);
      },
    );
  });
}
