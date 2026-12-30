import 'package:alnetto/app/app_info.dart';
import 'package:alnetto/app/legal/external_url_launcher.dart';
import 'package:alnetto/app/legal/legal_links.dart';
import 'package:alnetto/features/settings/presentation/screens/categories_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/settings_screen.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_color_picker.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_editor_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_export_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/income_editor_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_about_card.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('SettingsScreen Widget Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    setUp(() {
      fakeClock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: fakeClock);
    });

    tearDown(() async {
      await store.close();
    });

    testWidgets('renders theme options, income section, and categories', (tester) async {
      await store.categories.saveCategory(kFixtureCategoryHousing);

      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const SettingsScreen());

      expect(find.text('Impostazioni'), findsOneWidget);
      expect(find.text('Aspetto'), findsOneWidget);
      expect(find.text('Tema applicazione'), findsOneWidget);
      expect(find.text('Chiaro'), findsOneWidget);
      expect(find.text('Scuro'), findsOneWidget);
      expect(find.text('Sistema'), findsOneWidget);
      expect(find.text('Stipendio base'), findsOneWidget);
      expect(find.text('Nessuno stipendio impostato'), findsOneWidget);
      expect(find.text('Imposta stipendio'), findsOneWidget);
      expect(find.text('Categorie'), findsOneWidget);
      expect(find.text('Gestione categorie'), findsOneWidget);
      expect(find.text('1 categoria configurata'), findsOneWidget);
      expect(find.text('Esplora Design System'), findsNothing);
    });

    testWidgets('changes theme mode when selecting segment', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const SettingsScreen());

      await tester.tap(find.text('Scuro'));
      await tester.pumpAndSettle();

      // Verify no exceptions and UI renders
      expect(tester.takeException(), isNull);
    });

    testWidgets('opens IncomeEditorDialog and saves base income', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const SettingsScreen());

      await tester.ensureVisible(find.text('Imposta stipendio'));
      await tester.tap(find.text('Imposta stipendio'));
      await tester.pumpAndSettle();

      expect(find.byType(IncomeEditorDialog), findsOneWidget);
      await tester.enterText(find.byType(TextField), '1500');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      final current = await store.incomes.getBaseIncome();
      expect(current, isNotNull);
      expect(current, equals(const Money.fromCents(150000)));
    });

    testWidgets('IncomeEditorDialog rejects amount exceeding maximum upper bound', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const SettingsScreen());

      await tester.ensureVisible(find.text('Imposta stipendio'));
      await tester.tap(find.text('Imposta stipendio'));
      await tester.pumpAndSettle();

      expect(find.byType(IncomeEditorDialog), findsOneWidget);
      await tester.enterText(find.byType(TextField), '1000000');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      expect(find.text("L'importo massimo consentito è 999.999,99 €"), findsOneWidget);
      final current = await store.incomes.getBaseIncome();
      expect(current, isNull);
    });

    testWidgets('opens DataExportBottomSheet from data backup card', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const SettingsScreen());

      await tester.ensureVisible(find.byIcon(Icons.upload_file_rounded));
      await tester.tap(find.byIcon(Icons.upload_file_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(DataExportBottomSheet), findsOneWidget);
    });

    testWidgets('opens DataImportBottomSheet from data backup card', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const SettingsScreen());

      await tester.ensureVisible(find.byIcon(Icons.download_rounded));
      await tester.tap(find.byIcon(Icons.download_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(DataImportBottomSheet), findsOneWidget);
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const SettingsScreen());

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders About section with current AppInfo.version', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const SettingsScreen());

      await tester.scrollUntilVisible(find.byType(SettingsAboutCard), 50);
      expect(find.text('Informazioni'), findsOneWidget);
      expect(find.text('Versione ${AppInfo.version}'), findsOneWidget);
    });

    testWidgets('opens privacy, terms, and data deletion URLs from SettingsAboutCard', (
      tester,
    ) async {
      final fakeLauncher = FakeExternalUrlLauncher();
      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        urlLauncher: fakeLauncher,
        child: const SettingsScreen(),
      );

      for (final label in const [
        'Informativa Privacy',
        'Termini di Servizio',
        'Eliminazione dati e account',
      ]) {
        final itemFinder = find.text(label);
        await tester.scrollUntilVisible(itemFinder, 50);
        await tester.tap(itemFinder);
        await tester.pumpAndSettle();
      }

      expect(
        fakeLauncher.openedUrls,
        equals([
          LegalLinks.privacyPolicyUri,
          LegalLinks.termsOfServiceUri,
          LegalLinks.dataDeletionUri,
        ]),
      );
    });
  });

  group('CategoriesScreen Widget Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    setUp(() {
      fakeClock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: fakeClock);
    });

    tearDown(() async {
      await store.close();
    });

    testWidgets('renders empty state when no categories exist', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());

      expect(find.text('Nessuna categoria'), findsOneWidget);
      expect(find.text('Nuova categoria'), findsNWidgets(2)); // FAB + empty action
    });

    testWidgets('creates a new category via CategoryEditorDialog', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.byType(CategoryEditorDialog), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Streaming');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      final categories = await store.categories.getCategories();
      expect(categories, hasLength(1));
      expect(categories.first.name, equals('Streaming'));
    });

    testWidgets('creates a new category with a brand icon via CategoryEditorDialog', (
      tester,
    ) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.byType(CategoryEditorDialog), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Amazon Tag');

      // Tap on Brands segment
      await tester.tap(find.text('Brand'));
      await tester.pumpAndSettle();

      // Tap on amazon icon tile (aggregator brand) and verify color picker is hidden
      await tester.tap(find.byKey(const Key('category_icon_tile_amazon')));
      await tester.pumpAndSettle();
      expect(find.byType(CategoryColorPicker), findsNothing);
      expect(find.byKey(const Key('category_editor_brand_color_preview')), findsOneWidget);

      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      final categories = await store.categories.getCategories();
      expect(categories, hasLength(1));
      expect(categories.first.name, equals('Amazon Tag'));
      expect(categories.first.iconKey, equals('amazon'));
    });

    testWidgets('edits an existing category', (tester) async {
      await store.categories.saveCategory(kFixtureCategoryHousing);

      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());

      expect(find.text('Housing'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(CategoryEditorDialog), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Casa Dolce Casa');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      final categories = await store.categories.getCategories();
      expect(categories.first.name, equals('Casa Dolce Casa'));
    });

    testWidgets('deletes an unused category with confirmation dialog', (tester) async {
      await store.categories.saveCategory(kFixtureCategoryHousing);

      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Eliminare la categoria?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Elimina'));
      await tester.pumpAndSettle();

      final categories = await store.categories.getCategories();
      expect(categories, isEmpty);
    });

    testWidgets('shows error SnackBar when deleting a category in use', (tester) async {
      await store.categories.saveCategory(kFixtureCategoryHousing);
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-1'),
          title: 'Affitto',
          amount: const Money.fromCents(60000),
          recurrence: Monthly(1),
          categoryIds: [kFixtureCategoryHousing.id],
          startDate: kFixtureReferenceDate,
        ),
      );

      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Elimina'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Impossibile eliminare la categoria'), findsOneWidget);
    });

    testWidgets('renders system categories with description, badge and visibility switch', (
      tester,
    ) async {
      await store.categories.saveCategory(SystemCategories.subscriptions);
      await store.categories.saveCategory(SystemCategories.leases);

      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());

      expect(find.text('Categorie Principali'), findsOneWidget);
      expect(find.text('Abbonamenti'), findsOneWidget);
      expect(find.text('Servizi digitali, streaming, software, palestre e club'), findsOneWidget);
      expect(find.text('Canoni'), findsOneWidget);
      expect(find.text('Affitti di immobili, locazioni e noleggi a lungo termine'), findsOneWidget);
      expect(find.text('Sistema'), findsNWidgets(2));
      expect(find.byType(Switch), findsNWidgets(2));
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
    });

    testWidgets('toggles system pillar visibility off and on when no active expenses exist', (
      tester,
    ) async {
      await store.categories.saveCategory(SystemCategories.subscriptions);

      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());

      expect(find.text('Disattivato'), findsNothing);

      // Tap switch to disable pillar
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(find.text('Disattivato'), findsOneWidget);
      final categories = await store.categories.getCategories();
      expect(categories.first.isHidden, isTrue);

      // Tap switch again to re-enable pillar
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(find.text('Disattivato'), findsNothing);
      final reenabled = await store.categories.getCategories();
      expect(reenabled.first.isHidden, isFalse);
    });

    testWidgets(
      'shows alert dialog when attempting to disable a system pillar with active expenses',
      (tester) async {
        await store.categories.saveCategory(SystemCategories.subscriptions);
        await store.expenses.saveExpense(
          Expense(
            id: const ExpenseId.fromTrusted('exp-sub-1'),
            title: 'Netflix',
            amount: const Money.fromCents(1299),
            recurrence: Monthly(1),
            categoryIds: const [SystemCategories.subscriptionsId],
            startDate: kFixtureReferenceDate,
          ),
        );

        await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());

        // Attempt to disable pillar
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();

        expect(find.text('Pilastro in uso'), findsOneWidget);
        expect(find.textContaining('1 spesa attiva'), findsOneWidget);

        await tester.tap(find.widgetWithText(FilledButton, 'Chiudi'));
        await tester.pumpAndSettle();

        expect(find.text('Pilastro in uso'), findsNothing);
        final categories = await store.categories.getCategories();
        expect(categories.first.isHidden, isFalse);
      },
    );

    testWidgets('supports 200% text scale without overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await store.categories.saveCategory(kFixtureCategoryHousing);
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());

      expect(tester.takeException(), isNull);
    });
  });
}
