import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/application/expense_form_controller.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_detail_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('ContractSuccession H4 Controller & EndDate Guard Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      for (final category in SystemCategories.all) {
        await store.categories.saveCategory(category);
      }
      await store.userProfiles.saveProfile(kFixtureUserProfileGuest);
    });

    tearDown(() async {
      await store.close();
    });

    ProviderContainer createContainer() {
      final container = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(fakeClock),
          currentProfileProvider.overrideWith((ref) => Stream.value(kFixtureUserProfileGuest)),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('newRateFromToday guards off-phase EveryNMonths endDate preceding aligned startDate without throwing', () async {
      final bimonthly = Expense(
        id: const ExpenseId.fromTrusted('exp-bi-finite'),
        title: 'Bolletta Acqua',
        amount: const Money.fromCents(6000),
        recurrence: const EveryNMonths.fromTrusted(intervalMonths: 2, dayOfMonth: 10),
        categoryIds: const [SystemCategories.utilitiesId],
        startDate: DateTime(2026, 1, 10),
        endDate: DateTime(2026, 6, 15),
      );
      await store.expenses.saveExpense(bimonthly);

      final container = createContainer();
      final provider = expenseFormControllerProvider('exp-bi-finite');
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      await container.read(provider.future);

      final notifier = container.read(provider.notifier)..setAmountText('75,00');
      final saved = await notifier.saveExpense(
        contractIntent: ContractChangeIntent.newRateFromToday,
      );
      expect(saved, isTrue);

      final savedState = container.read(provider).asData!.value;
      expect(savedState.createdSuccessorId, isNotNull);

      final retired = await store.expenses.getExpenseById(bimonthly.id);
      final successor = await store.expenses.getExpenseById(savedState.createdSuccessorId!);
      expect(retired, isNotNull);
      expect(retired!.endDate, equals(DateTime(2026, 6, 15)));
      expect(successor, isNotNull);
      expect(successor!.previousExpenseId, equals(bimonthly.id));
      expect(successor.startDate, equals(DateTime(2026, 7)));
      expect(successor.endDate, isNull);
    });

    test('newRateFromToday on already-ended historical contract preserves retired endDate and creates clean successor', () async {
      final historical = Expense(
        id: const ExpenseId.fromTrusted('exp-historical'),
        title: 'Vecchio Abbonamento',
        amount: const Money.fromCents(1999),
        recurrence: const Monthly.fromTrusted(5),
        categoryIds: const [SystemCategories.subscriptionsId],
        startDate: DateTime(2025),
        endDate: DateTime(2026, 3, 31),
      );
      await store.expenses.saveExpense(historical);

      final container = createContainer();
      final provider = expenseFormControllerProvider('exp-historical');
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      await container.read(provider.future);

      final notifier = container.read(provider.notifier)..setAmountText('24,99');
      final saved = await notifier.saveExpense(
        contractIntent: ContractChangeIntent.newRateFromToday,
      );
      expect(saved, isTrue);

      final state = container.read(provider).asData!.value;
      expect(state.createdSuccessorId, isNotNull);

      final retired = await store.expenses.getExpenseById(historical.id);
      final successor = await store.expenses.getExpenseById(state.createdSuccessorId!);
      expect(retired!.endDate, equals(DateTime(2026, 3, 31)));
      expect(successor!.startDate, equals(DateTime(2026, 6)));
      expect(successor.endDate, isNull);
    });

    test('newRateFromToday respects setDurationContinuous, preserves future endDate, and fixTypo leaves createdSuccessorId null', () async {
      final finite = Expense(
        id: const ExpenseId.fromTrusted('exp-finite-future'),
        title: 'Palestra Annuale',
        amount: const Money.fromCents(4900),
        recurrence: const Monthly.fromTrusted(10),
        categoryIds: const [SystemCategories.subscriptionsId],
        startDate: DateTime(2026),
        endDate: DateTime(2026, 12, 10),
      );
      await store.expenses.saveExpense(finite);

      // 1. Switch to continuous while applying new rate -> endDate cleared to null.
      final c1 = createContainer();
      final p1 = expenseFormControllerProvider('exp-finite-future');
      final sub1 = c1.listen(p1, (_, _) {});
      addTearDown(sub1.close);
      await c1.read(p1.future);

      final n1 = c1.read(p1.notifier)
        ..setAmountText('55,00')
        ..setDurationContinuous();
      expect(await n1.saveExpense(contractIntent: ContractChangeIntent.newRateFromToday), isTrue);

      final s1 = await store.expenses.getExpenseById(c1.read(p1).asData!.value.createdSuccessorId!);
      expect(s1!.endDate, isNull);

      // 2. Extend future endDate during renewal -> new future endDate preserved.
      final updatedStart = s1.copyWith(startDate: DateTime(2026, 2));
      await store.expenses.saveExpense(updatedStart);

      final c2 = createContainer();
      final p2 = expenseFormControllerProvider(s1.id.value);
      final sub2 = c2.listen(p2, (_, _) {});
      addTearDown(sub2.close);
      await c2.read(p2.future);

      final n2 = c2.read(p2.notifier)
        ..setAmountText('59,00')
        ..setEndDate(DateTime(2027, 6, 15));
      expect(await n2.saveExpense(contractIntent: ContractChangeIntent.newRateFromToday), isTrue);
      final s2 = await store.expenses.getExpenseById(c2.read(p2).asData!.value.createdSuccessorId!);
      expect(s2!.endDate, equals(DateTime(2027, 6, 15)));

      // 3. fixTypo updates in-place with createdSuccessorId == null.
      final c3 = createContainer();
      final p3 = expenseFormControllerProvider(s2.id.value);
      final sub3 = c3.listen(p3, (_, _) {});
      addTearDown(sub3.close);
      await c3.read(p3.future);

      final n3 = c3.read(p3.notifier)..setAmountText('58,00');
      expect(await n3.saveExpense(contractIntent: ContractChangeIntent.fixTypo), isTrue);
      expect(c3.read(p3).asData!.value.createdSuccessorId, isNull);
    });
  });

  group('ContractSuccession H4 GoRouter Navigation Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    final spotify = Expense(
      id: const ExpenseId.fromTrusted('exp-spotify'),
      title: 'Spotify Family',
      amount: const Money.fromCents(1799),
      recurrence: const Monthly.fromTrusted(15),
      categoryIds: const [SystemCategories.subscriptionsId],
      startDate: DateTime(2026, 3),
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      for (final category in SystemCategories.all) {
        await store.categories.saveCategory(category);
      }
      await store.expenses.saveExpense(spotify);
    });

    tearDown(() async {
      await store.close();
    });

    Future<void> openSpotifyEditScreen(WidgetTester tester) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock);

      await tester.tap(find.text('Spese'));
      await tester.pumpAndSettle();
      expect(find.byType(ExpensesScreen), findsOneWidget);

      await tester.tap(find.text('Spotify Family'));
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseDetailScreen), findsOneWidget);
      expect(
        tester.widget<ExpenseDetailScreen>(find.byType(ExpenseDetailScreen)).expenseId,
        equals('exp-spotify'),
      );

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
    }

    testWidgets(
      'navigates to new successor detail screen on newRateFromToday and backs cleanly to ExpensesScreen',
      (tester) async {
        await openSpotifyEditScreen(tester);

        await tester.enterText(find.byKey(const Key('expense_form_amount_text_field')), '21,99');
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('expense_form_save_app_bar_button')));
        await tester.pumpAndSettle();

        expect(find.text('Modifica condizioni contrattuali'), findsOneWidget);
        await tester.tap(find.text('Nuova tariffa da oggi (Consigliato)'));
        await tester.pumpAndSettle();

        final all = await store.expenses.getExpenses();
        final successor = all.firstWhere((e) => e.id != spotify.id);

        expect(find.byType(ExpenseFormScreen), findsNothing);
        expect(find.byType(ExpenseDetailScreen), findsOneWidget);
        expect(
          tester.widget<ExpenseDetailScreen>(find.byType(ExpenseDetailScreen)).expenseId,
          equals(successor.id.value),
        );
        expect(find.textContaining('21,99'), findsWidgets);
        expect(find.textContaining('Contratto terminato'), findsNothing);

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byType(ExpensesScreen), findsOneWidget);
      },
    );

    testWidgets('returns to original expense detail screen when selecting fixTypo', (tester) async {
      await openSpotifyEditScreen(tester);

      await tester.enterText(find.byKey(const Key('expense_form_amount_text_field')), '19,99');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('expense_form_save_app_bar_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Correggi un errore'));
      await tester.pumpAndSettle();

      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.byType(ExpenseDetailScreen), findsOneWidget);
      expect(
        tester.widget<ExpenseDetailScreen>(find.byType(ExpenseDetailScreen)).expenseId,
        equals('exp-spotify'),
      );
      expect(find.textContaining('19,99'), findsWidgets);
    });
  });
}
