import 'package:alnetto/features/expenses/application/expense_detail_controller.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_detail_screen.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_cards.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_hero_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_installment_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_reminder_card.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

class _FakeExpenseDetailController extends ExpenseDetailController {
  _FakeExpenseDetailController(
    this._stream, {
    this.onTogglePause,
    this.onToggleReminder,
    this.onDelete,
  });

  final Stream<ExpenseDetailState?> _stream;
  final VoidCallback? onTogglePause;
  final VoidCallback? onToggleReminder;
  final VoidCallback? onDelete;

  @override
  Stream<ExpenseDetailState?> build(String expenseId) => _stream;

  @override
  Future<void> togglePause() async {
    onTogglePause?.call();
  }

  @override
  Future<void> pauseExpense({DateTime? until}) async {
    onTogglePause?.call();
  }

  @override
  Future<void> resumeExpense() async {
    onTogglePause?.call();
  }

  @override
  Future<void> toggleReminder() async {
    onToggleReminder?.call();
  }

  @override
  Future<void> deleteExpense() async {
    onDelete?.call();
  }
}

void main() {
  group('ExpenseDetailScreen Widget Tests', () {
    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );
    final catMutuo = Category(
      id: const CategoryId.fromTrusted('cat-mutuo'),
      name: 'Mutuo',
      iconKey: 'account_balance',
      colorKey: 'tertiary',
    );

    final standardExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-affitto'),
      title: 'Affitto Casa',
      amount: const Money.fromCents(65000),
      recurrence: Monthly(1),
      categoryIds: [catCasa.id],
      startDate: DateTime(2026),
      notes: 'IBAN: IT00X000000000000000',
    );

    final pausedExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-paused'),
      title: 'Palestra Relax',
      amount: const Money.fromCents(6000),
      recurrence: Monthly(10),
      categoryIds: [catCasa.id],
      startDate: DateTime(2026),
      isPaused: true,
    );

    final loanExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-loan'),
      title: 'Mutuo Intesa',
      amount: const Money.fromCents(80000),
      recurrence: Monthly(5),
      categoryIds: [catMutuo.id, catCasa.id],
      startDate: DateTime(2026),
      endDate: DateTime(2026, 12, 31),
    );

    testWidgets('renders not found state when expense is null', (tester) async {
      await tester.pumpAlNetto(
        child: const ExpenseDetailScreen(expenseId: 'missing-id'),
        overrides: [
          expenseDetailControllerProvider('missing-id')
              .overrideWith(() => _FakeExpenseDetailController(Stream.value(null))),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.text('Spesa non trovata'), findsOneWidget);
      expect(find.text('Torna alle spese'), findsOneWidget);
    });

    testWidgets('renders standard expense details and notes', (tester) async {
      final state = ExpenseDetailState(
        expense: standardExpense,
        primaryCategory: catCasa,
        secondaryCategories: const [],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: const ExpenseDetailScreen(expenseId: 'exp-affitto'),
        overrides: [
          expenseDetailControllerProvider('exp-affitto')
              .overrideWith(() => _FakeExpenseDetailController(Stream.value(state))),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.text('Affitto Casa'), findsOneWidget);
      expect(find.byType(ExpenseDetailHeroCard), findsOneWidget);
      expect(find.byKey(const Key('expense_detail_hero_icon_badge')), findsOneWidget);
      expect(find.byType(ExpenseDetailCategoriesSection), findsOneWidget);
      expect(find.byType(ExpenseDetailRecurrenceCard), findsOneWidget);
      expect(find.byType(ExpenseDetailReminderCard), findsOneWidget);
      expect(find.byType(ExpenseDetailNotesCard), findsOneWidget);
      expect(find.text('IBAN: IT00X000000000000000'), findsOneWidget);
      expect(find.text('Metti in pausa'), findsOneWidget);
      expect(find.byType(ExpenseDetailInstallmentCard), findsNothing);
    });

    testWidgets('renders paused banner and resume action when expense is paused', (tester) async {
      final state = ExpenseDetailState(
        expense: pausedExpense,
        primaryCategory: catCasa,
        secondaryCategories: const [],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: const ExpenseDetailScreen(expenseId: 'exp-paused'),
        overrides: [
          expenseDetailControllerProvider('exp-paused')
              .overrideWith(() => _FakeExpenseDetailController(Stream.value(state))),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExpenseDetailPausedBanner), findsOneWidget);
      expect(find.text('Riprendi spesa'), findsOneWidget);
    });

    testWidgets('renders installment plan card for loans', (tester) async {
      final state = ExpenseDetailState(
        expense: loanExpense,
        primaryCategory: catMutuo,
        secondaryCategories: [catCasa],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: const ExpenseDetailScreen(expenseId: 'exp-loan'),
        overrides: [
          expenseDetailControllerProvider('exp-loan')
              .overrideWith(() => _FakeExpenseDetailController(Stream.value(state))),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExpenseDetailInstallmentCard), findsOneWidget);
      expect(find.text('Piano rateale'), findsOneWidget);
      expect(find.text('Rate pagate'), findsOneWidget);
      expect(find.text('6 / 12'), findsOneWidget);
      expect(find.text('Rate rimanenti'), findsOneWidget);
    });

    testWidgets('tapping pause button triggers togglePause and displays toast', (tester) async {
      var pausedToggled = false;
      final state = ExpenseDetailState(
        expense: standardExpense,
        primaryCategory: catCasa,
        secondaryCategories: const [],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: const ExpenseDetailScreen(expenseId: 'exp-affitto'),
        overrides: [
          expenseDetailControllerProvider('exp-affitto').overrideWith(
            () => _FakeExpenseDetailController(
              Stream.value(state),
              onTogglePause: () => pausedToggled = true,
            ),
          ),
        ],
      );
      await tester.pumpAndSettle();

      final pauseBtn = find.text('Metti in pausa');
      await tester.ensureVisible(pauseBtn);
      await tester.tap(pauseBtn);
      await tester.pumpAndSettle();

      expect(find.text('Metti in pausa spesa'), findsOneWidget);
      await tester.tap(find.text('Conferma pausa'));
      await tester.pumpAndSettle();

      expect(pausedToggled, isTrue);
      expect(find.text('Spesa messa in pausa'), findsOneWidget);
    });

    testWidgets('tapping reminder switch triggers toggleReminder and displays feedback toast', (
      tester,
    ) async {
      var reminderToggled = false;
      final state = ExpenseDetailState(
        expense: standardExpense,
        primaryCategory: catCasa,
        secondaryCategories: const [],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: const ExpenseDetailScreen(expenseId: 'exp-affitto'),
        overrides: [
          expenseDetailControllerProvider('exp-affitto').overrideWith(
            () => _FakeExpenseDetailController(
              Stream.value(state),
              onToggleReminder: () => reminderToggled = true,
            ),
          ),
        ],
      );
      await tester.pumpAndSettle();

      final reminderSwitch = find.byKey(const Key('expense_detail_reminder_switch'));
      expect(reminderSwitch, findsOneWidget);

      await tester.tap(reminderSwitch);
      await tester.pump();

      expect(reminderToggled, isTrue);
      expect(find.text('Promemoria disattivato per questa spesa'), findsOneWidget);
    });

    testWidgets('tapping delete opens confirmation dialog and confirms deletion', (tester) async {
      var deleted = false;
      final state = ExpenseDetailState(
        expense: standardExpense,
        primaryCategory: catCasa,
        secondaryCategories: const [],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: const ExpenseDetailScreen(expenseId: 'exp-affitto'),
        overrides: [
          expenseDetailControllerProvider('exp-affitto').overrideWith(
            () => _FakeExpenseDetailController(Stream.value(state), onDelete: () => deleted = true),
          ),
        ],
      );
      await tester.pumpAndSettle();

      final deleteIcon = find.byIcon(Icons.delete_outline);
      await tester.tap(deleteIcon);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Eliminazione definitiva'), findsOneWidget);

      final confirmBtn = find.text('Elimina definitivamente');
      await tester.tap(confirmBtn);
      await tester.pump();

      expect(deleted, isTrue);
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      tester.view.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.view.platformDispatcher.clearTextScaleFactorTestValue);

      final state = ExpenseDetailState(
        expense: loanExpense,
        primaryCategory: catMutuo,
        secondaryCategories: [catCasa],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: const ExpenseDetailScreen(expenseId: 'exp-loan'),
        overrides: [
          expenseDetailControllerProvider('exp-loan')
              .overrideWith(() => _FakeExpenseDetailController(Stream.value(state))),
        ],
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Mutuo Intesa'), findsOneWidget);
    });

    testWidgets('renders ended banner and hides reminder and lifecycle actions for ended expense', (
      tester,
    ) async {
      tester.view.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.view.platformDispatcher.clearTextScaleFactorTestValue);

      final endedExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-ended'),
        title: 'Vecchio Abbonamento',
        amount: const Money.fromCents(1999),
        recurrence: Monthly(10),
        categoryIds: [catCasa.id],
        startDate: DateTime(2025),
        endDate: DateTime(2026, 5, 31),
        isPaused: true,
      );

      final state = ExpenseDetailState(
        expense: endedExpense,
        primaryCategory: catCasa,
        secondaryCategories: const [],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpAlNetto(
        child: const ExpenseDetailScreen(expenseId: 'exp-ended'),
        overrides: [
          expenseDetailControllerProvider('exp-ended')
              .overrideWith(() => _FakeExpenseDetailController(Stream.value(state))),
        ],
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ExpenseDetailEndedBanner), findsOneWidget);
      expect(find.byType(ExpenseDetailPausedBanner), findsNothing);
      expect(find.byType(ExpenseDetailReminderCard), findsNothing);
      expect(find.text('Metti in pausa'), findsNothing);
      expect(find.text('Riprendi spesa'), findsNothing);
      expect(find.text('Termina contratto'), findsNothing);
    });
  });
}
