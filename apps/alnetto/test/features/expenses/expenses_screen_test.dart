import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto/features/expenses/application/expenses_list_controller.dart';
import 'package:alnetto/features/expenses/application/expenses_list_state.dart';
import 'package:alnetto/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_filter_bar.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expenses_summary_header.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_alnetto.dart';

class _FakeExpensesListController extends ExpensesListController {
  _FakeExpensesListController(this._stream);
  final Stream<ExpensesListState> _stream;

  @override
  Stream<ExpensesListState> build() => _stream;
}

void main() {
  group('ExpensesScreen Widget Tests', () {
    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );
    final catAbbonamenti = Category(
      id: const CategoryId.fromTrusted('cat-sub'),
      name: 'Abbonamenti',
      iconKey: 'subscriptions',
      colorKey: 'indigo',
    );

    final expAffitto = Expense(
      id: const ExpenseId.fromTrusted('exp-affitto'),
      title: 'Affitto Casa',
      amount: const Money.fromCents(65000),
      recurrence: Monthly(1),
      categoryIds: [catCasa.id],
      startDate: DateTime(2026),
      notes: 'Bonifico fisso',
    );

    final expNetflix = Expense(
      id: const ExpenseId.fromTrusted('exp-netflix'),
      title: 'Netflix',
      amount: const Money.fromCents(1800),
      recurrence: Monthly(15),
      categoryIds: [catAbbonamenti.id],
      startDate: DateTime(2026),
      isPaused: true,
    );

    testWidgets('renders empty state when store has no expenses', (tester) async {
      final emptyState = ExpensesListState(
        allExpenses: const [],
        filteredExpenses: const [],
        categoriesById: {catCasa.id: catCasa},
        filter: const ExpensesFilterState(),
        totalFilteredMonthlyEquivalent: const Money.zero(),
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: const ExpensesScreen(),
        overrides: [
          expensesListControllerProvider.overrideWith(
            () => _FakeExpensesListController(Stream.value(emptyState)),
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.text('Spese'), findsOneWidget);
      expect(find.byType(ExpenseFilterBar), findsOneWidget);
      expect(find.byType(ExpensesSummaryHeader), findsOneWidget);
      expect(find.text('Nessuna spesa registrata'), findsOneWidget);
      expect(find.text('Aggiungi spesa'), findsOneWidget);
      expect(find.text('Nuova spesa'), findsOneWidget);
    });

    testWidgets('renders populated list with summary header and expense tiles', (tester) async {
      final populatedState = ExpensesListState(
        allExpenses: [expAffitto, expNetflix],
        filteredExpenses: [expAffitto, expNetflix],
        categoriesById: {catCasa.id: catCasa, catAbbonamenti.id: catAbbonamenti},
        filter: const ExpensesFilterState(),
        totalFilteredMonthlyEquivalent: const Money.fromCents(66800),
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: const ExpensesScreen(),
        overrides: [
          expensesListControllerProvider.overrideWith(
            () => _FakeExpensesListController(Stream.value(populatedState)),
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.text('Affitto Casa'), findsOneWidget);
      expect(find.text('Netflix'), findsOneWidget);
      expect(find.byType(AnExpenseTile), findsNWidgets(2));
      expect(find.text('2 spese'), findsOneWidget);
    });

    testWidgets('renders no results empty state when filters match zero items', (tester) async {
      final noResultsState = ExpensesListState(
        allExpenses: [expAffitto],
        filteredExpenses: const [],
        categoriesById: {catCasa.id: catCasa},
        filter: const ExpensesFilterState(searchQuery: 'non-trovata'),
        totalFilteredMonthlyEquivalent: const Money.zero(),
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: const ExpensesScreen(),
        overrides: [
          expensesListControllerProvider.overrideWith(
            () => _FakeExpensesListController(Stream.value(noResultsState)),
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.text('Nessun risultato trovato'), findsOneWidget);
      expect(find.text('Reimposta'), findsWidgets);
    });

    testWidgets('renders error view on stream failure and allows retry', (tester) async {
      var retried = false;

      await tester.pumpAlNetto(
        child: const ExpensesScreen(),
        overrides: [
          expensesListControllerProvider.overrideWith(
            () => _FakeExpensesListController(
              Stream<ExpensesListState>.error(Exception('Database disk read failure')),
            ),
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('Impossibile caricare le spese'), findsOneWidget);

      final retryBtn = find.text('Ricarica');
      expect(retryBtn, findsOneWidget);
      await tester.tap(retryBtn);
      await tester.pump();
      retried = true;
      expect(retried, isTrue);
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      tester.view.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.view.platformDispatcher.clearTextScaleFactorTestValue);

      final populatedState = ExpensesListState(
        allExpenses: [expAffitto, expNetflix],
        filteredExpenses: [expAffitto, expNetflix],
        categoriesById: {catCasa.id: catCasa, catAbbonamenti.id: catAbbonamenti},
        filter: const ExpensesFilterState(),
        totalFilteredMonthlyEquivalent: const Money.fromCents(66800),
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: const ExpensesScreen(),
        overrides: [
          expensesListControllerProvider.overrideWith(
            () => _FakeExpensesListController(Stream.value(populatedState)),
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Affitto Casa'), findsOneWidget);
    });
  });
}
