import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto/features/expenses/presentation/widgets/cadence_day_strip.dart';
import 'package:alnetto/features/expenses/presentation/widgets/duration_plan_section.dart';
import 'package:alnetto/features/expenses/presentation/widgets/hero_amount_field.dart';
import 'package:alnetto/features/expenses/presentation/widgets/system_category_grid.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('ExpenseFormScreen Widget Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    final catSvagoTag = Category(
      id: const CategoryId.fromTrusted('cat-tag-svago'),
      name: 'Svago',
      iconKey: 'movie',
      colorKey: 'sky',
    );

    final existingExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-spotify'),
      title: 'Spotify Family',
      amount: const Money.fromCents(1799),
      recurrence: Monthly(15),
      categoryIds: [SystemCategories.subscriptions.id, catSvagoTag.id],
      startDate: DateTime(2026, 3),
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);

      for (final cat in [...SystemCategories.all, catSvagoTag]) {
        await store.categories.saveCategory(cat);
      }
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
      expect(find.byType(HeroAmountField), findsOneWidget);
      expect(find.byKey(const Key('expense_form_title_text_field')), findsOneWidget);
      expect(find.byKey(const Key('expense_form_notes_text_field')), findsOneWidget);
      expect(find.byType(SystemCategoryGrid), findsOneWidget);
      expect(find.byType(CadenceDayStrip), findsOneWidget);
      expect(find.byType(DurationPlanSection), findsOneWidget);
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

      final titleFinder = find.byKey(const Key('expense_form_title_text_field'));
      expect(tester.widget<TextFormField>(titleFinder).controller?.text, equals('Spotify Family'));

      final amountFinder = find.byKey(const Key('expense_form_amount_text_field'));
      expect(tester.widget<TextField>(amountFinder).controller?.text, equals('17,99'));

      // Enter updated amount
      await tester.enterText(amountFinder, '19,99');
      await tester.pumpAndSettle();

      // Tap save in app bar
      await tester.tap(find.byKey(const Key('expense_form_save_app_bar_button')));
      await tester.pumpAndSettle();

      // Disambiguation sheet appears because contract started in a past month
      expect(find.text('Modifica condizioni contrattuali'), findsOneWidget);
      await tester.tap(find.text('Correggi un errore'));
      await tester.pumpAndSettle();

      final updated = await store.expenses.getExpenseById(
        const ExpenseId.fromTrusted('exp-spotify'),
      );
      expect(updated?.amount, equals(const Money.fromCents(1999)));
    });

    testWidgets(
      'modifying past expense amount with contract succession creates successor expense',
      (tester) async {
        await tester.pumpAlNetto(
          store: store,
          clock: fakeClock,
          child: const ExpenseFormScreen(expenseId: 'exp-spotify'),
        );

        final amountFinder = find.byKey(const Key('expense_form_amount_text_field'));
        await tester.enterText(amountFinder, '21,99');
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('expense_form_save_app_bar_button')));
        await tester.pumpAndSettle();

        expect(find.text('Modifica condizioni contrattuali'), findsOneWidget);
        await tester.tap(find.text('Nuova tariffa da oggi (Consigliato)'));
        await tester.pumpAndSettle();

        final all = await store.expenses.getExpenses();
        expect(all, hasLength(2));

        final retired = all.firstWhere((e) => e.id.value == 'exp-spotify');
        expect(retired.endDate, isNotNull);
        expect(retired.amount, equals(const Money.fromCents(1799)));

        final successor = all.firstWhere((e) => e.id.value != 'exp-spotify');
        expect(successor.previousExpenseId, equals(retired.id));
        expect(successor.amount, equals(const Money.fromCents(2199)));
        expect(successor.startDate, equals(DateTime(fakeClock.now().year, fakeClock.now().month)));
      },
    );

    testWidgets('toggles recurrence cadences and displays contextual selectors', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

      // Initially Monthly
      expect(find.text('Giorno di addebito'), findsOneWidget);

      // Switch to Weekly
      final weeklyFinder = find.text('Settimanale');
      await tester.ensureVisible(weeklyFinder);
      await tester.tap(weeklyFinder);
      await tester.pumpAndSettle();
      expect(find.text('Giorno della settimana'), findsOneWidget);

      // Switch to Every N months
      final everyNFinder = find.text('Ogni N mesi');
      await tester.ensureVisible(everyNFinder);
      await tester.tap(everyNFinder);
      await tester.pumpAndSettle();
      expect(find.text('Intervallo (mesi)'), findsOneWidget);

      // Switch to Yearly
      final yearlyFinder = find.text('Annuale');
      await tester.ensureVisible(yearlyFinder);
      await tester.tap(yearlyFinder);
      await tester.pumpAndSettle();
      expect(find.text('Mese di addebito'), findsOneWidget);
    });

    testWidgets('selects primary category and toggles secondary category tags', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

      // System categories in grid (e.g. Abbonamenti)
      expect(
        find.byKey(Key('system_category_${SystemCategories.subscriptions.id.value}')),
        findsOneWidget,
      );
      // Custom tag Svago
      final svagoChipFinder = find.byKey(Key('secondary_category_${catSvagoTag.id.value}'));
      expect(svagoChipFinder, findsOneWidget);

      // Select system category Finanziamenti
      final loansCardFinder = find.byKey(Key('system_category_${SystemCategories.loans.id.value}'));
      await tester.ensureVisible(loansCardFinder);
      await tester.tap(loansCardFinder);
      await tester.pumpAndSettle();

      // Toggle secondary tag Svago
      await tester.ensureVisible(svagoChipFinder);
      await tester.tap(svagoChipFinder);
      await tester.pumpAndSettle();

      final filterChip = tester.widget<FilterChip>(svagoChipFinder);
      expect(filterChip.selected, isTrue);
    });

    testWidgets('fills complete new expense and saves to store', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

      // Fill title
      final titleField = find.byKey(const Key('expense_form_title_text_field'));
      await tester.enterText(titleField, 'Palestra Virgin Active');
      await tester.pumpAndSettle();

      // Fill amount
      final amountField = find.byKey(const Key('expense_form_amount_text_field'));
      await tester.enterText(amountField, '85,00');
      await tester.pumpAndSettle();

      // Select category
      await tester.tap(
        find.byKey(Key('system_category_${SystemCategories.subscriptions.id.value}')),
      );
      await tester.pumpAndSettle();

      // Tap save in app bar
      await tester.tap(find.byKey(const Key('expense_form_save_app_bar_button')));
      await tester.pumpAndSettle();

      final list = await store.expenses.getExpenses();
      expect(list.any((e) => e.title == 'Palestra Virgin Active'), isTrue);
    });

    testWidgets('selects quick amount preset chip', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

      // Tap preset '€ 29,90'
      await tester.tap(find.text('€ 29,90'));
      await tester.pumpAndSettle();

      final amountField = find.byKey(const Key('expense_form_amount_text_field'));
      expect(tester.widget<TextField>(amountField).controller?.text, equals('29,90'));
    });

    testWidgets('inherits currency from active expense and displays dynamic symbol', (
      tester,
    ) async {
      final usdExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-icloud-usd'),
        title: 'iCloud 2TB',
        amount: const Money.fromCents(999, Currency.usd),
        recurrence: const Monthly.fromTrusted(1),
        categoryIds: [SystemCategories.subscriptions.id],
        startDate: DateTime(2026, 1, 15),
      );
      await store.expenses.saveExpense(usdExpense);

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        child: const ExpenseFormScreen(expenseId: 'exp-icloud-usd'),
      );

      // Verify USD symbol '$' is displayed instead of '€'
      expect(find.text(r'$'), findsOneWidget);
      expect(find.text(r'$ 9,99'), findsOneWidget);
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

    testWidgets(
      'enforces amount upper bound and displays specific error instead of false positive',
      (tester) async {
        await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

        final amountField = find.byKey(const Key('expense_form_amount_text_field'));

        // Enter amount exceeding limit
        await tester.enterText(amountField, '1000000');
        await tester.pumpAndSettle();

        expect(find.text("L'importo massimo consentito è 999.999,99 €"), findsOneWidget);
        expect(find.text('Inserisci un importo valido maggiore di zero'), findsNothing);

        // Verify maxLength of 10 characters is enforced by TextField
        final textField = tester.widget<TextField>(amountField);
        expect(textField.maxLength, equals(10));
      },
    );

    testWidgets('synchronizes debit day selection with duration plan start date', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

      // Toggle to terminated duration plan so start date is visible
      final terminatedSwitch = find.byType(SwitchListTile);
      await tester.ensureVisible(terminatedSwitch);
      await tester.tap(terminatedSwitch);
      await tester.pumpAndSettle();

      // Initially starts on 15 giugno 2026
      expect(find.text('15 giugno 2026'), findsOneWidget);

      // Tap day 5 in CadenceDayStrip
      final day5Finder = find.byKey(const Key('day_button_5'));
      await tester.ensureVisible(day5Finder);
      await tester.tap(day5Finder);
      await tester.pumpAndSettle();

      // Start date should automatically update to 5 giugno 2026
      expect(find.text('5 giugno 2026'), findsOneWidget);
    });

    testWidgets('allows creating and selecting a custom secondary tag inline', (tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

      // Locate the '+ Nuovo tag' chip
      final addTagChip = find.byKey(const Key('add_secondary_tag_chip'));
      await tester.ensureVisible(addTagChip);
      expect(addTagChip, findsOneWidget);

      // Tap '+ Nuovo tag' to open CategoryEditorDialog
      await tester.tap(addTagChip);
      await tester.pumpAndSettle();

      expect(find.text('Nuova categoria'), findsOneWidget);

      // Enter name for new tag into the dialog text field
      final nameField = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(nameField, 'Musica');
      await tester.pumpAndSettle();

      // Tap 'Salva' button in dialog
      final saveButton = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Salva'),
      );
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Dialog is dismissed and new chip 'Musica' is selected
      expect(find.text('Nuova categoria'), findsNothing);
      expect(find.text('Musica'), findsOneWidget);
      final musicaChip = tester.widget<FilterChip>(
        find.ancestor(of: find.text('Musica'), matching: find.byType(FilterChip)),
      );
      expect(musicaChip.selected, isTrue);
    });

    testWidgets('displays smart suggestions when typing title and applies on tap', (tester) async {
      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [
          currentProfileProvider.overrideWith((ref) => Stream.value(kFixtureUserProfilePro)),
        ],
        child: const ExpenseFormScreen(),
      );

      final titleField = find.byKey(const Key('expense_form_title_text_field'));
      await tester.ensureVisible(titleField);

      // Initially no smart suggestion chip
      final netflixChipFinder = find.byKey(const Key('smart_suggestion_chip_Netflix'));
      expect(netflixChipFinder, findsNothing);

      // Type 'Netflix'
      await tester.enterText(titleField, 'Netflix');
      await tester.pumpAndSettle();

      // Verify on-device autofill selected 'Abbonamenti' primary category
      final subscriptionsCard = tester.widget<AnSurfaceCard>(
        find.byKey(Key('system_category_${SystemCategories.subscriptions.id.value}')),
      );
      final theme = Theme.of(tester.element(titleField));
      expect(subscriptionsCard.backgroundColor, equals(theme.colorScheme.secondaryContainer));

      // Suggestions appear inside the tags section with spark icon
      expect(netflixChipFinder, findsOneWidget);
      expect(
        find.descendant(of: netflixChipFinder, matching: find.byIcon(Icons.auto_awesome_rounded)),
        findsOneWidget,
      );

      // Tap suggestion chip
      await tester.tap(netflixChipFinder);
      await tester.pumpAndSettle();

      // Netflix tag is created and selected
      expect(find.text('Netflix'), findsWidgets);
    });
  });
}
