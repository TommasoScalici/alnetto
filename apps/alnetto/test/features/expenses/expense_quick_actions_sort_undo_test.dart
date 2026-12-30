import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_upcoming_list.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto/features/expenses/application/expenses_list_controller.dart';
import 'package:alnetto/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_lifecycle_actions.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_filter_bar.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_filter_bottom_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_quick_actions_sheet.dart';
import 'package:alnetto/features/settings/presentation/screens/categories_screen.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  final now = DateTime(2026, 6, 10);

  group('ExpenseSortOrder unit & UI tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    setUp(() {
      fakeClock = FakeClock(now);
      store = AlNettoDataStore.inMemory(clock: fakeClock);
    });

    tearDown(() async {
      await store.close();
    });

    test('ExpensesFilterState tracks sortOrder in activeCriteriaCount and copyWith', () {
      const initial = ExpensesFilterState();
      expect(initial.sortOrder, equals(ExpenseSortOrder.nextDueDate));
      expect(initial.hasActiveFilters, isFalse);
      expect(initial.activeCriteriaCount, equals(0));

      final sorted = initial.copyWith(sortOrder: ExpenseSortOrder.amountDesc);
      expect(sorted.hasActiveFilters, isTrue);
      expect(sorted.activeCriteriaCount, equals(1));
      expect(sorted, isNot(equals(initial)));
    });

    test('ExpensesListController sorts by nextDueDate, amountDesc, amountAsc, titleAsc', () async {
      final cat = kFixtureSystemCategories.first;
      await store.categories.saveCategory(cat);

      final expA = Expense(
        id: const ExpenseId.fromTrusted('exp-a'),
        title: 'Beta',
        amount: const Money.fromCents(2000),
        recurrence: Monthly(20),
        categoryIds: [cat.id],
        startDate: DateTime(2026),
      );
      final expB = Expense(
        id: const ExpenseId.fromTrusted('exp-b'),
        title: 'Alfa',
        amount: const Money.fromCents(5000),
        recurrence: Monthly(25),
        categoryIds: [cat.id],
        startDate: DateTime(2026),
      );
      final expC = Expense(
        id: const ExpenseId.fromTrusted('exp-c'),
        title: 'Gamma',
        amount: const Money.fromCents(1000),
        recurrence: Monthly(12),
        categoryIds: [cat.id],
        startDate: DateTime(2026),
      );
      final expPaused = Expense(
        id: const ExpenseId.fromTrusted('exp-paused'),
        title: 'Zeta Paused',
        amount: const Money.fromCents(9000),
        recurrence: Monthly(11),
        categoryIds: [cat.id],
        startDate: DateTime(2026),
        isPaused: true,
      );

      for (final e in [expA, expB, expC, expPaused]) {
        await store.expenses.saveExpense(e);
      }

      final container = ProviderContainer(
        overrides: [
          expenseRepositoryProvider.overrideWithValue(store.expenses),
          categoryRepositoryProvider.overrideWithValue(store.categories),
          clockProvider.overrideWithValue(fakeClock),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(expensesListControllerProvider, (_, _) {});
      addTearDown(sub.close);

      var state = await container.read(expensesListControllerProvider.future);
      expect(
        state.filteredExpenses.map((e) => e.id.value).toList(),
        equals(['exp-c', 'exp-a', 'exp-b', 'exp-paused']),
      );

      container
          .read(expensesListControllerProvider.notifier)
          .setSortOrder(ExpenseSortOrder.amountDesc);
      await Future<void>.delayed(Duration.zero);
      state = container.read(expensesListControllerProvider).requireValue;
      expect(
        state.filteredExpenses.map((e) => e.id.value).toList(),
        equals(['exp-paused', 'exp-b', 'exp-a', 'exp-c']),
      );

      container
          .read(expensesListControllerProvider.notifier)
          .setSortOrder(ExpenseSortOrder.amountAsc);
      await Future<void>.delayed(Duration.zero);
      state = container.read(expensesListControllerProvider).requireValue;
      expect(
        state.filteredExpenses.map((e) => e.id.value).toList(),
        equals(['exp-c', 'exp-a', 'exp-b', 'exp-paused']),
      );

      container
          .read(expensesListControllerProvider.notifier)
          .setSortOrder(ExpenseSortOrder.titleAsc);
      await Future<void>.delayed(Duration.zero);
      state = container.read(expensesListControllerProvider).requireValue;
      expect(
        state.filteredExpenses.map((e) => e.id.value).toList(),
        equals(['exp-b', 'exp-a', 'exp-c', 'exp-paused']),
      );
    });

    testWidgets('ExpenseFilterBottomSheet and ExpenseFilterBar support sort selection and reset', (
      tester,
    ) async {
      ExpenseSortOrder? pickedSort;
      var resetCount = 0;

      await tester.pumpAlNetto(
        child: Scaffold(
          body: ExpenseFilterBottomSheet(
            filter: const ExpensesFilterState(),
            categories: kFixtureSystemCategories,
            onLifecycleFilterChanged: (_) {},
            onCategorySelected: (_) {},
            onSortOrderChanged: (order) => pickedSort = order,
            onReset: () => resetCount++,
          ),
        ),
      );

      for (final order in ExpenseSortOrder.values) {
        expect(find.byKey(Key('expense_sort_chip_${order.name}')), findsOneWidget);
      }

      await tester.tap(find.byKey(const Key('expense_sort_chip_amountDesc')));
      await tester.pump();
      expect(pickedSort, equals(ExpenseSortOrder.amountDesc));

      await tester.tap(find.text('Reimposta'));
      await tester.pump();
      expect(resetCount, equals(1));

      ExpenseSortOrder? barSort = ExpenseSortOrder.amountDesc;
      await tester.pumpAlNetto(
        child: Scaffold(
          body: ExpenseFilterBar(
            filter: const ExpensesFilterState(sortOrder: ExpenseSortOrder.amountDesc),
            categories: kFixtureSystemCategories,
            onSearchChanged: (_) {},
            onLifecycleFilterChanged: (_) {},
            onCategorySelected: (_) {},
            onSortOrderChanged: (order) => barSort = order,
            onReset: () {},
          ),
        ),
      );

      expect(find.byKey(const Key('active_filter_chip_sort')), findsOneWidget);
      final chip = tester.widget<InputChip>(find.byKey(const Key('active_filter_chip_sort')));
      chip.onDeleted!();
      expect(barSort, equals(ExpenseSortOrder.nextDueDate));
    });
  });

  group('Expense quick actions & Undo SnackBars', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    setUp(() {
      fakeClock = FakeClock(now);
      store = AlNettoDataStore.inMemory(clock: fakeClock);
    });

    tearDown(() async {
      await store.close();
    });

    testWidgets('ExpenseQuickActionsSheet shows contextual actions without close X', (
      tester,
    ) async {
      await tester.pumpAlNetto(
        child: Scaffold(
          body: ExpenseQuickActionsSheet(
            expense: kFixtureExpenseElectricityVariable,
            referenceDate: now,
          ),
        ),
      );

      expect(find.byIcon(Icons.close), findsNothing);
      expect(find.byIcon(Icons.close_rounded), findsNothing);
      expect(tester.widget<SafeArea>(find.byType(SafeArea).first).top, isFalse);
      expect(find.byKey(const Key('quick_action_update_bill')), findsOneWidget);
      expect(find.byKey(const Key('quick_action_pause')), findsOneWidget);
      expect(find.byKey(const Key('quick_action_resume')), findsNothing);
      expect(find.byKey(const Key('quick_action_edit')), findsOneWidget);
      expect(find.byKey(const Key('quick_action_details')), findsOneWidget);

      await tester.pumpAlNetto(
        child: Scaffold(
          body: ExpenseQuickActionsSheet(expense: kFixtureExpensePausedSpotify, referenceDate: now),
        ),
      );
      expect(find.byKey(const Key('quick_action_update_bill')), findsNothing);
      expect(find.byKey(const Key('quick_action_pause')), findsNothing);
      expect(find.byKey(const Key('quick_action_resume')), findsOneWidget);
    });

    testWidgets('long-press on ExpensesScreen tile pauses expense and Undo restores it', (
      tester,
    ) async {
      final cat = kFixtureSystemCategories.first;
      await store.categories.saveCategory(cat);
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-lp'),
        title: 'Spotify',
        amount: const Money.fromCents(1099),
        recurrence: Monthly(15),
        categoryIds: [cat.id],
        startDate: DateTime(2026),
      );
      await store.expenses.saveExpense(expense);

      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpensesScreen());
      await tester.pumpAndSettle();

      await tester.longPress(find.byType(AnExpenseTile));
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseQuickActionsSheet), findsOneWidget);

      await tester.tap(find.byKey(const Key('quick_action_pause')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Conferma pausa'));
      await tester.pumpAndSettle();

      final paused = await store.expenses.getExpenseById(expense.id);
      expect(paused!.isPausedAt(now), isTrue);
      expect(find.text('Annulla'), findsOneWidget);

      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      final restored = await store.expenses.getExpenseById(expense.id);
      expect(restored!.isPausedAt(now), isFalse);
    });

    testWidgets('DashboardUpcomingList forwards onExpenseLongPress to AnExpenseTile', (
      tester,
    ) async {
      Expense? longPressed;
      final cat = kFixtureSystemCategories.first;
      await tester.pumpAlNetto(
        child: Scaffold(
          body: DashboardUpcomingList(
            hasExpenses: true,
            upcomingExpenses: [kFixtureExpenseRent],
            categoriesById: {cat.id: cat},
            referenceDate: now,
            onExpenseLongPress: (e) => longPressed = e,
          ),
        ),
      );

      await tester.longPress(find.byType(AnExpenseTile));
      expect(longPressed, equals(kFixtureExpenseRent));
    });

    testWidgets('ExpenseDetailLifecycleActions pause/resume show Undo SnackBar restoring state', (
      tester,
    ) async {
      Expense? restored;
      final cat = kFixtureSystemCategories.first;
      final state = ExpenseDetailState(
        expense: kFixtureExpensePausedSpotify,
        primaryCategory: cat,
        secondaryCategories: const [],
        now: now,
      );

      await tester.pumpAlNetto(
        child: Scaffold(
          body: ExpenseDetailLifecycleActions(
            state: state,
            onPause: ({until}) async {},
            onResume: () async {},
            onTerminate: () async {},
            onRestore: (prev) async => restored = prev,
          ),
        ),
      );

      await tester.tap(find.text('Riprendi spesa'));
      await tester.pumpAndSettle();
      expect(find.text('Annulla'), findsOneWidget);

      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(restored, equals(kFixtureExpensePausedSpotify));
    });

    testWidgets('CategoriesScreen shows Undo SnackBar when hiding a system pillar', (tester) async {
      final cat1 = kFixtureSystemCategories[0];
      final cat2 = kFixtureSystemCategories[1];
      await store.categories.saveCategory(cat1);
      await store.categories.saveCategory(cat2);

      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const CategoriesScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();

      final hiddenCat = await store.categories.getCategoryById(cat1.id);
      expect(hiddenCat!.isHidden, isTrue);
      expect(find.text('Annulla'), findsOneWidget);

      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      final restoredCat = await store.categories.getCategoryById(cat1.id);
      expect(restoredCat!.isHidden, isFalse);
    });
  });
}
