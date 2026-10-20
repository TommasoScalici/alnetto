import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto/features/expenses/presentation/widgets/category_tags_selector.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_preview_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/recurrence_selector.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('ExpenseFormScreen Widget Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );
    final catSvago = Category(
      id: const CategoryId.fromTrusted('cat-svago'),
      name: 'Svago',
      iconKey: 'movie',
      colorKey: 'sky',
    );

    final existingExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-spotify'),
      title: 'Spotify Family',
      amount: const Money.fromCents(1799),
      recurrence: Monthly(15),
      categoryIds: [catSvago.id],
      startDate: DateTime(2026, 3),
      notes: 'Rinnovabile automaticamente',
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);

      await store.categories.saveCategory(catCasa);
      await store.categories.saveCategory(catSvago);
      await store.expenses.saveExpense(existingExpense);
    });

    tearDown(() async {
      await store.close();
    });

    testWidgets('renders new expense creation mode with empty fields and default cadences', (
      tester,
    ) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

      expect(find.text('Nuova spesa'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(3)); // title, amount, notes
      expect(find.byType(RecurrenceSelector), findsOneWidget);
      expect(find.byType(CategoryTagsSelector), findsOneWidget);
      expect(find.byType(ExpenseFormPreviewCard), findsOneWidget);
    });

    testWidgets('validates required fields when attempting to submit blank form', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

      // Tap on save action in app bar
      await tester.tap(find.byKey(const Key('expense_form_save_app_bar_button')));
      await tester.pumpAndSettle();

      // Form validation errors should be displayed
      expect(find.text('Il titolo della spesa è obbligatorio'), findsOneWidget);
      expect(find.text('Inserisci un importo valido maggiore di zero'), findsOneWidget);
    });

    testWidgets('renders edit mode with prefilled data and submits modifications', (tester) async {
      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        child: const ExpenseFormScreen(expenseId: 'exp-spotify'),
      );

      expect(find.text('Modifica spesa'), findsOneWidget);

      final titleField = tester.widget<TextFormField>(
        find.widgetWithText(TextFormField, 'Titolo della spesa'),
      );
      expect(titleField.controller?.text, equals('Spotify Family'));

      final amountFieldWidget = tester.widget<TextFormField>(
        find.widgetWithText(TextFormField, 'Importo per addebito'),
      );
      expect(amountFieldWidget.controller?.text, equals('17,99'));

      // Enter updated amount
      final amountFinder = find.widgetWithText(TextFormField, 'Importo per addebito');
      await tester.enterText(amountFinder, '19,99');
      await tester.pumpAndSettle();

      // Tap save in app bar
      await tester.tap(find.byKey(const Key('expense_form_save_app_bar_button')));
      await tester.pumpAndSettle();

      final updated = await store.expenses.getExpenseById(
        const ExpenseId.fromTrusted('exp-spotify'),
      );
      expect(updated, isNotNull);
      expect(updated!.amount, equals(const Money.fromCents(1999)));
    });

    testWidgets('toggles recurrence cadences and displays contextual selectors', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

      // Initially Monthly
      expect(find.text('Giorno del mese'), findsOneWidget);

      // Switch to Weekly
      await tester.tap(find.text('Settimanale'));
      await tester.pumpAndSettle();
      expect(find.text('Giorno della settimana'), findsOneWidget);

      // Switch to Every N months
      await tester.tap(find.text('Ogni N mesi'));
      await tester.pumpAndSettle();
      expect(find.text('Intervallo (mesi)'), findsOneWidget);

      // Switch to Yearly
      await tester.tap(find.text('Annuale'));
      await tester.pumpAndSettle();
      expect(find.text("Mese dell'anno"), findsOneWidget);
    });

    testWidgets('selects primary category and toggles secondary category tags', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

      // Casa is initially primary. Svago is available as tag.
      expect(find.widgetWithText(ChoiceChip, 'Casa'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'Svago'), findsOneWidget);

      // Toggle secondary category Svago
      await tester.tap(find.widgetWithText(FilterChip, 'Svago'));
      await tester.pumpAndSettle();

      final filterChip = tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Svago'));
      expect(filterChip.selected, isTrue);
    });

    testWidgets('fills complete new expense and saves to store', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

      // Fill title
      final titleField = find.widgetWithText(TextFormField, 'Titolo della spesa');
      await tester.enterText(titleField, 'Palestra Virgin Active');
      await tester.pumpAndSettle();

      // Fill amount
      final amountField = find.widgetWithText(TextFormField, 'Importo per addebito');
      await tester.enterText(amountField, '85,00');
      await tester.pumpAndSettle();

      // Tap save in app bar
      await tester.tap(find.byKey(const Key('expense_form_save_app_bar_button')));
      await tester.pumpAndSettle();

      final list = await store.expenses.getExpenses();
      expect(list.any((e) => e.title == 'Palestra Virgin Active'), isTrue);
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        child: const ExpenseFormScreen(expenseId: 'exp-spotify'),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
