import 'package:alnetto/features/settings/presentation/screens/categories_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/settings_screen.dart';
import 'package:alnetto/features/settings/presentation/widgets/backup_dialogs.dart';
import 'package:alnetto/features/settings/presentation/widgets/budget_editor_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_editor_dialog.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

    testWidgets('renders theme options, budget section, and categories', (tester) async {
      await store.categories.saveCategory(kFixtureCategoryHousing);

      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const SettingsScreen());

      expect(find.text('Impostazioni'), findsOneWidget);
      expect(find.text('Aspetto'), findsOneWidget);
      expect(find.text('Tema applicazione'), findsOneWidget);
      expect(find.text('Chiaro'), findsOneWidget);
      expect(find.text('Scuro'), findsOneWidget);
      expect(find.text('Sistema'), findsOneWidget);
      expect(find.text('Budget mensile'), findsOneWidget);
      expect(find.text('Nessun budget impostato'), findsOneWidget);
      expect(find.text('Imposta budget'), findsOneWidget);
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

    testWidgets('opens BudgetEditorDialog and saves budget', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const SettingsScreen());

      await tester.tap(find.text('Imposta budget'));
      await tester.pumpAndSettle();

      expect(find.byType(BudgetEditorDialog), findsOneWidget);
      await tester.enterText(find.byType(TextField), '1500');
      await tester.tap(find.text('Salva budget'));
      await tester.pumpAndSettle();

      final current = await store.budgets.getCurrentBudget();
      expect(current, isNotNull);
      expect(current!.monthlyLimit, equals(const Money.fromCents(150000)));
    });

    testWidgets('opens ExportBackupDialog and copies json to clipboard', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const SettingsScreen());

      await tester.ensureVisible(find.text('Esporta backup JSON'));
      await tester.tap(find.text('Esporta backup JSON'));
      await tester.pumpAndSettle();

      expect(find.byType(ExportBackupDialog), findsOneWidget);
      await tester.tap(find.text('Copia negli appunti'));
      await tester.pumpAndSettle();

      expect(find.byType(ExportBackupDialog), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Backup esportato e copiato negli appunti!'), findsOneWidget);
    });

    testWidgets('opens ImportBackupDialog and restores JSON snapshot', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const SettingsScreen());

      await tester.ensureVisible(find.text('Ripristina da backup JSON'));
      await tester.tap(find.text('Ripristina da backup JSON'));
      await tester.pumpAndSettle();

      expect(find.byType(ImportBackupDialog), findsOneWidget);

      const validJson = '''
      {
        "version": 1,
        "appVersion": "1.6.0",
        "categories": [
          {"id": "cat-nuova", "name": "Streaming", "iconKey": "tv", "colorKey": "purple"}
        ],
        "budgets": [],
        "expenses": []
      }
      ''';

      await tester.enterText(find.byType(TextField), validJson);
      await tester.tap(find.text('Ripristina'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Dati ripristinati con successo'), findsOneWidget);

      final categories = await store.categories.getCategories();
      expect(categories, hasLength(1));
      expect(categories.first.name, equals('Streaming'));
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const SettingsScreen());

      expect(tester.takeException(), isNull);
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
      await tester.enterText(find.byType(TextFormField), 'Spotify Tag');

      // Tap on Brands segment
      await tester.tap(find.text('Brand'));
      await tester.pumpAndSettle();

      // Tap on spotify icon tile
      await tester.tap(find.byKey(const Key('category_icon_tile_spotify')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      final categories = await store.categories.getCategories();
      expect(categories, hasLength(1));
      expect(categories.first.name, equals('Spotify Tag'));
      expect(categories.first.iconKey, equals('spotify'));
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

    testWidgets('renders immutable system categories with description, badge and lock icon', (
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
      expect(find.byIcon(Icons.lock_outline_rounded), findsNWidgets(2));
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await store.categories.saveCategory(kFixtureCategoryHousing);
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());

      expect(tester.takeException(), isNull);
    });
  });
}
