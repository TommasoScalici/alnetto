import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/application/expense_form_controller.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_card.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('ExpenseForm B8 Resilience Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    final catSvago = Category(
      id: const CategoryId.fromTrusted('cat-svago'),
      name: 'Svago',
      iconKey: 'movie',
      colorKey: 'sky',
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      for (final category in [...SystemCategories.all, catSvago]) {
        await store.categories.saveCategory(category);
      }
      await store.userProfiles.saveProfile(kFixtureUserProfileGuest);
    });

    tearDown(() async {
      await store.close();
    });

    test(
      'controller preserves unsaved form edits when currentProfileProvider emits updates',
      () async {
        final profileController = StreamController<UserProfile?>.broadcast();
        addTearDown(profileController.close);

        final container = ProviderContainer(
          overrides: [
            dataStoreProvider.overrideWithValue(store),
            clockProvider.overrideWithValue(fakeClock),
            currentProfileProvider.overrideWith((ref) => profileController.stream),
          ],
        );
        addTearDown(container.dispose);

        final provider = expenseFormControllerProvider(null);
        final sub = container.listen(provider, (_, _) {});
        addTearDown(sub.close);

        profileController.add(kFixtureUserProfileGuest);
        await container.read(provider.future);

        container.read(provider.notifier)
          ..setTitle('Abbonamento Palestra')
          ..setAmountText('54,90')
          ..setRecurrence(Weekly(DateTime.wednesday))
          ..setStartDate(DateTime(2026, 6, 17))
          ..setEndDate(DateTime(2026, 12, 31))
          ..setPrimaryCategory(SystemCategories.utilitiesId)
          ..toggleSecondaryCategory(catSvago.id)
          ..setNotes('Ingresso annuale')
          ..setVariableAmount(isVariable: true)
          ..setReminderEnabled(enabled: false);

        // Simulate background Cloud Sync updating profile metadata while user edits the form.
        profileController.add(
          kFixtureUserProfileGuest.copyWith(
            lastSyncedAt: DateTime(2026, 6, 15, 10, 5),
            notificationsEnabled: true,
          ),
        );
        await Future<void>.delayed(Duration.zero);

        profileController.add(
          kFixtureUserProfilePro.copyWith(
            lastSyncedAt: DateTime(2026, 6, 15, 10, 10),
            notificationsEnabled: false,
          ),
        );
        await Future<void>.delayed(Duration.zero);

        final state = container.read(provider).asData!.value;
        expect(state.title, equals('Abbonamento Palestra'));
        expect(state.amountText, equals('54,90'));
        expect(state.recurrence, equals(Weekly(DateTime.wednesday)));
        expect(state.startDate, equals(DateTime(2026, 6, 17)));
        expect(state.endDate, equals(DateTime(2026, 12, 31)));
        expect(state.primaryCategoryId, equals(SystemCategories.utilitiesId));
        expect(state.secondaryCategoryIds, equals({catSvago.id}));
        expect(state.notes, equals('Ingresso annuale'));
        expect(state.isVariableAmount, isTrue);
        expect(state.reminderEnabled, isFalse);
      },
    );

    test(
      'saveExpense catches ArgumentError, resets isSubmitting, auto-clears on edit, and recovers',
      () async {
        final failingRepo = _FailingExpenseRepository(store.expenses)
          ..saveError = ArgumentError('Invalid domain invariant');

        final container = ProviderContainer(
          overrides: [
            dataStoreProvider.overrideWithValue(store),
            clockProvider.overrideWithValue(fakeClock),
            expenseRepositoryProvider.overrideWithValue(failingRepo),
            currentProfileProvider.overrideWith((ref) => Stream.value(kFixtureUserProfileGuest)),
          ],
        );
        addTearDown(container.dispose);

        final provider = expenseFormControllerProvider(null);
        final sub = container.listen(provider, (_, _) {});
        addTearDown(sub.close);
        await container.read(provider.future);

        final notifier = container.read(provider.notifier)
          ..setTitle('Assicurazione Auto')
          ..setAmountText('120,00')
          ..setPrimaryCategory(SystemCategories.insuranceId);

        final failedResult = await notifier.saveExpense();
        expect(failedResult, isFalse);

        final errorState = container.read(provider).asData!.value;
        expect(errorState.isSubmitting, isFalse);
        expect(errorState.saveFailure, isNull);
        expect(errorState.errorMessage, contains('Invalid domain invariant'));
        expect(errorState.hasError, isTrue);

        // Editing any field clears the stale error banner and allows saving cleanly once fixed.
        failingRepo.saveError = null;
        notifier.setNotes('Polizza aggiornata');
        final clearedState = container.read(provider).asData!.value;
        expect(clearedState.errorMessage, isNull);
        expect(clearedState.hasError, isFalse);

        final recoveredResult = await notifier.saveExpense();
        expect(recoveredResult, isTrue);
        expect(container.read(provider).asData!.value.isSubmitting, isFalse);
        expect(
          (await store.expenses.getExpenses()).any((e) => e.title == 'Assicurazione Auto'),
          isTrue,
        );
      },
    );

    test(
      'saveExpense catches StorageFailure as typed saveFailure and clearError resets it',
      () async {
        final failingRepo = _FailingExpenseRepository(store.expenses)
          ..saveError = const StorageFailure(operation: 'saveExpense', reason: 'disk_full');

        final container = ProviderContainer(
          overrides: [
            dataStoreProvider.overrideWithValue(store),
            clockProvider.overrideWithValue(fakeClock),
            expenseRepositoryProvider.overrideWithValue(failingRepo),
            currentProfileProvider.overrideWith((ref) => Stream.value(kFixtureUserProfileGuest)),
          ],
        );
        addTearDown(container.dispose);

        final provider = expenseFormControllerProvider(null);
        final sub = container.listen(provider, (_, _) {});
        addTearDown(sub.close);
        await container.read(provider.future);

        final notifier = container.read(provider.notifier)
          ..setTitle('Bolletta Luce')
          ..setAmountText('75,00')
          ..setPrimaryCategory(SystemCategories.utilitiesId);

        final saved = await notifier.saveExpense();
        expect(saved, isFalse);

        final stateWithFailure = container.read(provider).asData!.value;
        expect(stateWithFailure.isSubmitting, isFalse);
        expect(stateWithFailure.saveFailure, isA<StorageFailure>());
        expect(stateWithFailure.hasError, isTrue);

        notifier.clearError();
        final cleared = container.read(provider).asData!.value;
        expect(cleared.saveFailure, isNull);
        expect(cleared.errorMessage, isNull);
        expect(cleared.hasError, isFalse);
      },
    );

    testWidgets(
      'ExpenseFormScreen preserves user inputs across live currentProfileProvider updates',
      (tester) async {
        final profileController = StreamController<UserProfile?>.broadcast();
        addTearDown(profileController.close);

        await tester.pumpAlNetto(
          store: store,
          clock: fakeClock,
          settle: false,
          overrides: [currentProfileProvider.overrideWith((ref) => profileController.stream)],
          child: const ExpenseFormScreen(),
        );
        profileController.add(kFixtureUserProfileGuest);
        await tester.pumpAndSettle();

        final titleField = find.byKey(const Key('expense_form_title_text_field'));
        final amountField = find.byKey(const Key('expense_form_amount_text_field'));
        await tester.enterText(titleField, 'Fibra Casa');
        await tester.enterText(amountField, '29,90');

        final weeklyFinder = find.text('Settimanale');
        await tester.ensureVisible(weeklyFinder);
        await tester.tap(weeklyFinder);
        await tester.pumpAndSettle();
        expect(find.text('Giorno della settimana'), findsOneWidget);

        // Emit updated UserProfile while form is actively edited.
        profileController.add(
          kFixtureUserProfileGuest.copyWith(
            lastSyncedAt: DateTime(2026, 6, 15, 11),
            notificationsEnabled: true,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.widget<TextFormField>(titleField).controller?.text, equals('Fibra Casa'));
        expect(tester.widget<TextField>(amountField).controller?.text, equals('29,90'));
        expect(find.text('Giorno della settimana'), findsOneWidget);
      },
    );

    testWidgets(
      'ExpenseFormScreen renders localized error banner on ArgumentError and StorageFailure and retries cleanly',
      (tester) async {
        final failingRepo = _FailingExpenseRepository(store.expenses)
          ..saveError = ArgumentError('boom');

        await tester.pumpAlNetto(
          store: store,
          clock: fakeClock,
          overrides: [expenseRepositoryProvider.overrideWithValue(failingRepo)],
          child: const ExpenseFormScreen(),
        );

        final titleField = find.byKey(const Key('expense_form_title_text_field'));
        final amountField = find.byKey(const Key('expense_form_amount_text_field'));
        await tester.enterText(titleField, 'Fibra Casa');
        await tester.enterText(amountField, '29,90');
        await tester.pumpAndSettle();

        final saveButtonFinder = find.byKey(const Key('expense_form_save_app_bar_button'));
        await tester.tap(saveButtonFinder);
        await tester.pumpAndSettle();

        final bannerFinder = find.byKey(const Key('expense_form_error_banner'));
        expect(bannerFinder, findsOneWidget);
        expect(find.byType(ExpenseFormErrorBanner), findsOneWidget);
        expect(
          find.text('Impossibile salvare la spesa. Controlla i dati inseriti e riprova.'),
          findsOneWidget,
        );
        expect(tester.widget<IconButton>(saveButtonFinder).onPressed, isNotNull);

        await tester.tap(find.byKey(const Key('expense_form_error_dismiss_button')));
        await tester.pumpAndSettle();
        expect(bannerFinder, findsNothing);

        // Trigger AppFailureException wrapping StorageFailure and verify edit auto-clear + retry.
        failingRepo.saveError = const AppFailureException(
          StorageFailure(operation: 'saveExpense', reason: 'disk_full'),
        );
        await tester.tap(saveButtonFinder);
        await tester.pumpAndSettle();

        expect(bannerFinder, findsOneWidget);
        final element = tester.element(bannerFinder);
        expect(
          find.text(
            element.localizeFailure(
              const StorageFailure(operation: 'saveExpense', reason: 'disk_full'),
            ),
          ),
          findsOneWidget,
        );

        await tester.enterText(titleField, 'Fibra Casa Pro');
        await tester.pumpAndSettle();
        expect(bannerFinder, findsNothing);

        failingRepo.saveError = null;
        await tester.tap(saveButtonFinder);
        await tester.pumpAndSettle();

        final savedExpenses = await store.expenses.getExpenses();
        expect(savedExpenses.any((e) => e.title == 'Fibra Casa Pro'), isTrue);
      },
    );
  });
}

final class _FailingExpenseRepository implements ExpenseRepository {
  _FailingExpenseRepository(this._delegate);

  final ExpenseRepository _delegate;
  Object? saveError;

  @override
  Stream<List<Expense>> watchExpenses() => _delegate.watchExpenses();

  @override
  Future<List<Expense>> getExpenses() => _delegate.getExpenses();

  @override
  Future<Expense?> getExpenseById(ExpenseId id) => _delegate.getExpenseById(id);

  @override
  Future<void> saveExpense(Expense expense) {
    if (saveError != null) {
      Error.throwWithStackTrace(saveError!, StackTrace.current);
    }
    return _delegate.saveExpense(expense);
  }

  @override
  Future<void> deleteExpense(ExpenseId id) => _delegate.deleteExpense(id);
}
