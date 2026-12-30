import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_card.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_alnetto.dart';

void main() {
  group('Expense Lifecycle End-to-End Integration Test', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    setUp(() async {
      fakeClock = FakeClock(DateTime.utc(2026, 10, 20, 12));
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      await ensureDefaultCategoriesSeeded(store.categories);
      final seeded = await ensureDefaultProfileSeeded(store.userProfiles, clock: fakeClock);
      await store.userProfiles.saveProfile(
        seeded.withTelemetryConsent(analyticsConsent: false, crashlyticsConsent: false),
      );
    });

    tearDown(() async {
      await store.close();
    });

    testWidgets(
      'full flow: bootstrap -> set budget -> add expense -> dashboard & analytics -> pause & delete',
      (tester) async {
        // 1. Launch full application
        await tester.pumpAlNetto(store: store, clock: fakeClock);

        // Verify initial dashboard rendered with empty state
        expect(find.text('Nessuna spesa registrata'), findsOneWidget);
        expect(find.text('Imposta stipendio'), findsWidgets);

        // 2. Navigate to Settings to configure a monthly budget
        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();

        expect(find.text('Imposta stipendio'), findsOneWidget);
        await tester.ensureVisible(find.text('Imposta stipendio'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Imposta stipendio'));
        await tester.pumpAndSettle();

        // Enter base income 500,00 €
        final incomeField = find.byType(TextField).first;
        await tester.enterText(incomeField, '500');
        await tester.tap(find.text('Salva'));
        await tester.pumpAndSettle();

        // Verify base income persisted in database
        final savedIncome = await store.incomes.getBaseIncome();
        expect(savedIncome, isNotNull);
        expect(savedIncome, equals(const Money.fromCents(50000)));

        // 3. Return to Dashboard and verify DashboardSummaryCard appears with ComfortableMargin
        await tester.tap(find.byIcon(Icons.dashboard_outlined));
        await tester.pumpAndSettle();

        expect(find.textContaining('Nel limite'), findsOneWidget);

        // 4. Navigate to Expenses tab and create a new expense
        await tester.tap(find.byIcon(Icons.receipt_long_outlined).last);
        await tester.pumpAndSettle();

        // Tap FAB to open new expense form
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();

        // Fill in title
        final titleField = find.byKey(const Key('expense_form_title_text_field'));
        await tester.enterText(titleField, 'Palestra Virgin');
        await tester.pumpAndSettle();

        // Fill in amount
        final amountField = find.byKey(const Key('expense_form_amount_text_field'));
        await tester.enterText(amountField, '85,00');
        await tester.pumpAndSettle();

        // Select 'Abbonamenti' primary category in the grid
        final subCategoryFinder = find.byKey(
          Key('system_category_${SystemCategories.subscriptions.id.value}'),
        );
        await tester.ensureVisible(subCategoryFinder);
        await tester.tap(subCategoryFinder);
        await tester.pumpAndSettle();

        // Save expense via sticky bottom button
        await tester.tap(find.byKey(const Key('expense_form_save_bottom_button')));
        await tester.pumpAndSettle();

        // Verify back on expenses screen and tile appears
        expect(find.text('Palestra Virgin'), findsOneWidget);
        expect(find.byType(AnExpenseTile), findsOneWidget);

        // 5. Navigate to Dashboard and verify budget gauge & recent expenses updated
        await tester.tap(find.byIcon(Icons.dashboard_outlined));
        await tester.pumpAndSettle();

        expect(find.text('Palestra Virgin'), findsOneWidget);
        expect(find.byType(DashboardSummaryCard), findsOneWidget);

        // 6. Navigate to Analytics and verify cost breakdown
        await tester.tap(find.byIcon(Icons.pie_chart_outline_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Abbonamenti'), findsWidgets);
        expect(find.text('100.0% del totale'), findsWidgets);

        // 7. Navigate back to Expenses, open details, pause and delete
        await tester.tap(find.byIcon(Icons.receipt_long_outlined));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Palestra Virgin'));
        await tester.pumpAndSettle();

        // Verify on ExpenseDetailScreen
        expect(find.text('Dettaglio spesa'), findsOneWidget);

        // Wait for prior snackbar to clear
        await tester.pump(const Duration(seconds: 5));

        // Tap "Metti in pausa"
        await tester.scrollUntilVisible(find.text('Metti in pausa'), 200);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Metti in pausa'));
        await tester.pumpAndSettle();

        // Confirm pause in ExpensePauseSheet
        expect(find.text('Metti in pausa spesa'), findsOneWidget);
        await tester.tap(find.text('Conferma pausa'));
        await tester.pumpAndSettle();

        // Verify paused status
        expect(find.text('Riprendi spesa'), findsOneWidget);
        final pausedExpense = (await store.expenses.getExpenses()).first;
        expect(pausedExpense.isPaused, isTrue);

        // Tap delete in AppBar
        await tester.tap(find.byIcon(Icons.delete_outline));
        await tester.pumpAndSettle();

        // Confirm deletion
        expect(find.text('Eliminazione definitiva'), findsOneWidget);
        await tester.tap(find.widgetWithText(FilledButton, 'Elimina definitivamente'));
        await tester.pumpAndSettle();

        // Verify back on Expenses screen, now empty
        expect(find.text('Palestra Virgin'), findsNothing);
        expect(find.byType(AnEmptyState), findsOneWidget);

        // Verify database is empty of expenses
        final remainingExpenses = await store.expenses.getExpenses();
        expect(remainingExpenses, isEmpty);

        // 8. Return to Dashboard and verify 0 expenses
        await tester.tap(find.byIcon(Icons.dashboard_outlined));
        await tester.pumpAndSettle();

        expect(find.text('Nessuna spesa registrata'), findsOneWidget);
      },
    );
  });
}
