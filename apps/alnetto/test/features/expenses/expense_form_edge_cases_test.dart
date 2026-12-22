import 'dart:async';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/application/expense_form_controller.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/application/expense_form_submission.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto/features/expenses/application/expenses_list_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/quick_update_bill_sheet.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('Expense Form, List State & Bill Sheet Edge Cases', () {
    test('clears mismatched lastBilledAmount on currency change during in-place edit', () {
      final now = DateTime.utc(2026, 8, 15);
      final variableExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-var-currency'),
        title: 'Gas Casa',
        amount: const Money.fromCents(7500),
        recurrence: Monthly(10),
        categoryIds: const [SystemCategories.utilitiesId],
        startDate: DateTime.utc(2026),
        isVariableAmount: true,
        lastBilledAmount: const Money.fromCents(8200),
        lastBilledDate: DateTime.utc(2026, 7, 10),
      );

      final formState = ExpenseFormState.fromExpense(
        expense: variableExpense,
        categories: SystemCategories.all,
      ).copyWith(currency: Currency.usd, amountText: '90');

      final result = ExpenseFormSubmission.build(
        current: formState,
        primaryCategoryId: SystemCategories.utilitiesId,
        isPaused: false,
        now: now,
        nextExpenseId: () => const ExpenseId.fromTrusted('exp-unused'),
        contractIntent: ContractChangeIntent.fixTypo,
      );
      expect(result.createdSuccessorId, isNull);
      expect(result.expensesToSave, hasLength(1));
      expect(result.expensesToSave.single.amount.currency, equals(Currency.usd));
      expect(result.expensesToSave.single.lastBilledAmount, isNull);
    });

    test(
      'preserves hidden primary category in availableCategories when editing existing expense',
      () async {
        final clock = FakeClock(DateTime(2026, 8, 15));
        final store = AlNettoDataStore.inMemory(clock: clock);
        addTearDown(store.close);
        await ensureDefaultCategoriesSeeded(store.categories);

        final hiddenExpense = Expense(
          id: const ExpenseId.fromTrusted('exp-hidden-cat'),
          title: 'Mutuo Casa',
          amount: const Money.fromCents(75000),
          recurrence: Monthly(1),
          categoryIds: const [SystemCategories.loansId],
          startDate: DateTime(2026),
          endDate: DateTime(2026, 6),
        );
        await store.expenses.saveExpense(hiddenExpense);
        await store.categories.hideCategory(SystemCategories.loansId);

        final container = ProviderContainer(
          overrides: [
            dataStoreProvider.overrideWithValue(store),
            clockProvider.overrideWithValue(clock),
          ],
        );
        addTearDown(container.dispose);

        final state = await container.read(expenseFormControllerProvider('exp-hidden-cat').future);
        expect(state.availableCategories.any((c) => c.id == SystemCategories.loansId), isTrue);
      },
    );

    test('ExpensesListState equality includes categoriesById', () {
      final catA = Category(
        id: const CategoryId.fromTrusted('cat-a'),
        name: 'Alpha',
        iconKey: 'star',
        colorKey: 'blue',
      );
      final catB = catA.copyWith(name: 'Beta');
      final base = ExpensesListState(
        allExpenses: const [],
        filteredExpenses: const [],
        categoriesById: {catA.id: catA},
        filter: const ExpensesFilterState(),
        totalFilteredMonthlyEquivalent: const Money.zero(),
        now: DateTime(2026, 8, 15),
      );
      final updated = ExpensesListState(
        allExpenses: const [],
        filteredExpenses: const [],
        categoriesById: {catB.id: catB},
        filter: const ExpensesFilterState(),
        totalFilteredMonthlyEquivalent: const Money.zero(),
        now: DateTime(2026, 8, 15),
      );

      expect(base == updated, isFalse);
    });

    testWidgets('QuickUpdateBillSheet remains open when onSave throws', (tester) async {
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-var'),
        title: 'Luce',
        amount: const Money.fromCents(6000),
        recurrence: Monthly(15),
        categoryIds: const [SystemCategories.utilitiesId],
        startDate: DateTime(2026),
        isVariableAmount: true,
      );

      await tester.pumpAlNetto(
        child: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () => unawaited(
                QuickUpdateBillSheet.show(
                  context,
                  expense: expense,
                  onSave: ({required amount, required date}) async =>
                      throw StateError('save_failed'),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('quick_update_bill_save_button')));
      await tester.pumpAndSettle();

      expect(find.byType(QuickUpdateBillSheet), findsOneWidget);
    });
  });
}
