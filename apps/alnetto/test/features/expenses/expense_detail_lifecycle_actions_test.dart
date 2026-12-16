import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_lifecycle_actions.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

Future<void> _noopPause({DateTime? until}) async {}
Future<void> _noopAction() async {}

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
          body: ExpenseDetailLifecycleActions(
            state: state,
            onPause: _noopPause,
            onResume: _noopAction,
            onTerminate: _noopAction,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Metti in pausa'), findsOneWidget);
      expect(find.text('Termina contratto'), findsOneWidget);
    });

    testWidgets('tapping pause button opens pause sheet and triggers onPause on confirm', (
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
          body: ExpenseDetailLifecycleActions(
            state: state,
            onPause: ({until}) async => paused = true,
            onResume: _noopAction,
            onTerminate: _noopAction,
          ),
        ),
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
          body: ExpenseDetailLifecycleActions(
            state: state,
            onPause: _noopPause,
            onResume: () async => resumed = true,
            onTerminate: _noopAction,
          ),
        ),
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
          body: ExpenseDetailLifecycleActions(
            state: state,
            onPause: _noopPause,
            onResume: _noopAction,
            onTerminate: _noopAction,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Metti in pausa'), findsNothing);
      expect(find.text('Riprendi spesa'), findsNothing);
      expect(find.text('Termina contratto'), findsNothing);
    });

    testWidgets('confirming termination dialog triggers onTerminate and shows toast', (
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
          body: ExpenseDetailLifecycleActions(
            state: state,
            onPause: _noopPause,
            onResume: _noopAction,
            onTerminate: () async => terminated = true,
          ),
        ),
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
