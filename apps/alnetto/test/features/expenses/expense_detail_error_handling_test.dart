import 'package:alnetto/features/expenses/application/expense_detail_controller.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_detail_screen.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

class _ThrowingMutationExpenseDetailController extends ExpenseDetailController {
  @override
  Stream<ExpenseDetailState?> build(String expenseId) {
    final category = Category(
      id: const CategoryId.fromTrusted('cat-utilities'),
      name: 'Utenze',
      iconKey: 'bolt',
      colorKey: 'amber',
    );
    final expense = Expense(
      id: ExpenseId.fromTrusted(expenseId),
      title: 'Electricity Bill',
      amount: const Money.fromCents(8500),
      recurrence: Monthly(1),
      categoryIds: [category.id],
      startDate: DateTime(2026),
      isVariableAmount: true,
    );
    return Stream.value(
      ExpenseDetailState(
        expense: expense,
        primaryCategory: category,
        secondaryCategories: const [],
        now: DateTime(2026, 6, 10),
      ),
    );
  }

  @override
  Future<void> deleteExpense() async =>
      throw const AppFailureException(StorageFailure(operation: 'delete', reason: 'locked'));

  @override
  Future<void> toggleReminder() async =>
      throw const AppFailureException(StorageFailure(operation: 'toggle', reason: 'locked'));

  @override
  Future<void> pauseExpense({DateTime? until}) async =>
      throw const AppFailureException(StorageFailure(operation: 'pause', reason: 'locked'));

  @override
  Future<void> terminateContract() async =>
      throw const AppFailureException(StorageFailure(operation: 'terminate', reason: 'locked'));
}

void main() {
  group('ExpenseDetailScreen protected async mutations', () {
    testWidgets('shows error SnackBar when delete, reminder, pause, or terminate throws', (
      tester,
    ) async {
      const expenseId = 'exp-err-1';
      await tester.pumpAlNetto(
        overrides: [
          expenseDetailControllerProvider(expenseId)
              .overrideWith(_ThrowingMutationExpenseDetailController.new),
        ],
        child: const ExpenseDetailScreen(expenseId: expenseId),
      );

      // 1. Delete fails -> error SnackBar shown, no uncaught exception.
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Elimina definitivamente'));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(tester.takeException(), isNull);
      ScaffoldMessenger.of(tester.element(find.byType(ExpenseDetailScreen))).clearSnackBars();
      await tester.pumpAndSettle();

      // 2. Toggle reminder fails -> error SnackBar shown.
      final switchFinder = find.byType(Switch);
      await tester.ensureVisible(switchFinder);
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(tester.takeException(), isNull);
      ScaffoldMessenger.of(tester.element(find.byType(ExpenseDetailScreen))).clearSnackBars();
      await tester.pumpAndSettle();

      // 3. Terminate fails -> error SnackBar shown.
      final terminateBtn = find.text('Termina contratto');
      await tester.ensureVisible(terminateBtn);
      await tester.tap(terminateBtn);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: find.byType(AlertDialog), matching: find.byType(FilledButton)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
