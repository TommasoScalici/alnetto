import 'package:alnetto/features/expenses/application/expense_detail_controller.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_lifecycle_actions.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

class _LifecycleActionsTestController extends ExpenseDetailController {
  _LifecycleActionsTestController({
    this.onPauseExpense,
    this.onResumeExpense,
    this.onTerminateContract,
  });

  final void Function(DateTime? until)? onPauseExpense;
  final VoidCallback? onResumeExpense;
  final VoidCallback? onTerminateContract;

  @override
  Stream<ExpenseDetailState?> build(String expenseId) => const Stream.empty();

  @override
  Future<void> pauseExpense({DateTime? until}) async {
    onPauseExpense?.call(until);
  }

  @override
  Future<void> resumeExpense() async {
    onResumeExpense?.call();
  }

  @override
  Future<void> terminateContract() async {
    onTerminateContract?.call();
  }
}

void main() {
  group('ExpenseDetailLifecycleActions Widget Tests', () {
    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );

    final activeExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-1'),
      title: 'Affitto Casa',
      amount: const Money.fromCents(65000),
      recurrence: Monthly(1),
      categoryIds: [catCasa.id],
      startDate: DateTime(2026),
    );

    final pausedExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-2'),
      title: 'Palestra',
      amount: const Money.fromCents(5000),
      recurrence: Monthly(1),
      categoryIds: [catCasa.id],
      startDate: DateTime(2026),
      isPaused: true,
    );

    final endedExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-3'),
      title: 'Finanziamento Auto',
      amount: const Money.fromCents(25000),
      recurrence: Monthly(1),
      categoryIds: [catCasa.id],
      startDate: DateTime(2025),
      endDate: DateTime(2025, 12, 31),
    );

    testWidgets('renders pause and terminate buttons for active expense', (tester) async {
      final state = ExpenseDetailState(
        expense: activeExpense,
        primaryCategory: catCasa,
        secondaryCategories: const [],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: Scaffold(
          body: ExpenseDetailLifecycleActions(state: state, expenseId: 'exp-1'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Metti in pausa'), findsOneWidget);
      expect(find.text('Termina contratto'), findsOneWidget);
    });

    testWidgets('tapping pause button opens pause sheet and triggers pauseExpense on confirm', (
      tester,
    ) async {
      var paused = false;
      final state = ExpenseDetailState(
        expense: activeExpense,
        primaryCategory: catCasa,
        secondaryCategories: const [],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: Scaffold(
          body: ExpenseDetailLifecycleActions(state: state, expenseId: 'exp-1'),
        ),
        overrides: [
          expenseDetailControllerProvider('exp-1').overrideWith(
            () => _LifecycleActionsTestController(onPauseExpense: (_) => paused = true),
          ),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Metti in pausa'));
      await tester.pumpAndSettle();

      expect(find.text('Metti in pausa spesa'), findsOneWidget);
      await tester.tap(find.text('Conferma pausa'));
      await tester.pumpAndSettle();

      expect(paused, isTrue);
      expect(find.text('Spesa messa in pausa'), findsOneWidget);
    });

    testWidgets('renders resume button when expense is paused', (tester) async {
      var resumed = false;
      final state = ExpenseDetailState(
        expense: pausedExpense,
        primaryCategory: catCasa,
        secondaryCategories: const [],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: Scaffold(
          body: ExpenseDetailLifecycleActions(state: state, expenseId: 'exp-2'),
        ),
        overrides: [
          expenseDetailControllerProvider('exp-2').overrideWith(
            () => _LifecycleActionsTestController(onResumeExpense: () => resumed = true),
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.text('Riprendi spesa'), findsOneWidget);
      await tester.tap(find.text('Riprendi spesa'));
      await tester.pumpAndSettle();

      expect(resumed, isTrue);
      expect(find.text('Spesa riattivata'), findsOneWidget);
    });

    testWidgets('hides all lifecycle actions when expense has already ended', (tester) async {
      final state = ExpenseDetailState(
        expense: endedExpense,
        primaryCategory: catCasa,
        secondaryCategories: const [],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: Scaffold(
          body: ExpenseDetailLifecycleActions(state: state, expenseId: 'exp-3'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Metti in pausa'), findsNothing);
      expect(find.text('Riprendi spesa'), findsNothing);
      expect(find.text('Termina contratto'), findsNothing);
    });

    testWidgets('confirming termination dialog triggers terminateContract and shows toast', (
      tester,
    ) async {
      var terminated = false;
      final state = ExpenseDetailState(
        expense: activeExpense,
        primaryCategory: catCasa,
        secondaryCategories: const [],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: Scaffold(
          body: ExpenseDetailLifecycleActions(state: state, expenseId: 'exp-1'),
        ),
        overrides: [
          expenseDetailControllerProvider('exp-1').overrideWith(
            () => _LifecycleActionsTestController(onTerminateContract: () => terminated = true),
          ),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Termina contratto'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Vuoi terminare questo contratto?'), findsOneWidget);
      expect(
        find.text(
          'La spesa verrà archiviata: non sarà più conteggiata nelle uscite correnti o future, ma lo storico dei mesi passati rimarrà perfettamente conservato.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Termina contratto'));
      await tester.pumpAndSettle();

      expect(terminated, isTrue);
      expect(find.text('Contratto terminato e archiviato'), findsOneWidget);
    });
  });
}
