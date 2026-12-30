import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/engagement/domain/review_milestone.dart';
import 'package:alnetto/features/engagement/infrastructure/fake_in_app_review_service.dart';
import 'package:alnetto/features/engagement/infrastructure/in_app_review_service.dart';
import 'package:alnetto/features/expenses/application/expense_form_controller.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExpenseFormController Integration Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );
    final catSvago = Category(
      id: const CategoryId.fromTrusted('cat-svago'),
      name: 'Svago',
      iconKey: 'movie',
      colorKey: 'sky',
    );

    final existingExpense = Expense(
      id: const ExpenseId.fromTrusted('exp-netflix'),
      title: 'Netflix',
      amount: const Money.fromCents(1799),
      recurrence: Monthly(15),
      categoryIds: [SystemCategories.subscriptionsId, catSvago.id],
      startDate: DateTime(2026, 2),
      notes: 'Piano Premium 4K',
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);

      for (final cat in SystemCategories.all) {
        await store.categories.saveCategory(cat);
      }
      await store.categories.saveCategory(catCasa);
      await store.categories.saveCategory(catSvago);
      await store.expenses.saveExpense(existingExpense);
    });

    tearDown(() async {
      await store.close();
    });

    ProviderContainer createContainer({UserProfile? profile, InAppReviewService? reviewService}) {
      final container = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(fakeClock),
          currentProfileProvider.overrideWith(
            (ref) => Stream.value(profile ?? kFixtureUserProfileGuest),
          ),
          if (reviewService != null) inAppReviewServiceProvider.overrideWithValue(reviewService),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('loads default values for new expense creation mode', () async {
      final container = createContainer();
      final formState = await container.read(expenseFormControllerProvider(null).future);

      expect(formState.isEditing, isFalse);
      expect(formState.title, isEmpty);
      expect(formState.amountText, isEmpty);
      expect(formState.primaryCategoryId, equals(SystemCategories.subscriptionsId));
      expect(formState.secondaryCategoryIds, isEmpty);
      expect(formState.startDate, equals(DateTime(2026, 6, 15)));
      expect(formState.endDate, isNull);
      expect(formState.hasUserManuallySelectedPrimaryCategory, isFalse);
    });

    test('loads existing expense values for edit mode with manual lock true', () async {
      final container = createContainer();
      final formState = await container.read(expenseFormControllerProvider('exp-netflix').future);

      expect(formState.isEditing, isTrue);
      expect(formState.title, equals('Netflix'));
      expect(formState.parsedAmount, equals(const Money.fromCents(1799)));
      expect(formState.primaryCategoryId, equals(SystemCategories.subscriptionsId));
      expect(formState.notes, equals('Piano Premium 4K'));
      expect(formState.hasUserManuallySelectedPrimaryCategory, isTrue);
    });

    test('updates form fields and handles category mutations', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider(null);
      await container.read(provider.future);

      container.read(provider.notifier)
        ..setTitle('Nuova Spesa')
        ..setAmountText('49,99')
        ..setRecurrence(Weekly(DateTime.friday))
        ..setStartDate(DateTime(2026, 7))
        ..setEndDate(DateTime(2026, 12, 31))
        ..setNotes('Nuove note')
        ..setPrimaryCategory(catCasa.id)
        ..toggleSecondaryCategory(catSvago.id);

      final state = container.read(provider).asData!.value;
      expect(state.title, equals('Nuova Spesa'));
      expect(state.parsedAmount, equals(const Money.fromCents(4999)));
      expect(state.recurrence, isA<Weekly>());
      expect(state.primaryCategoryId, equals(catCasa.id));
      expect(state.hasUserManuallySelectedPrimaryCategory, isTrue);
      expect(state.secondaryCategoryIds, contains(catSvago.id));
    });

    test('saves valid new expense to repository', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider(null);
      await container.read(provider.future);

      final notifier = container.read(provider.notifier)
        ..setTitle('Fibra Internet')
        ..setAmountText('29,90')
        ..setPrimaryCategory(catCasa.id);

      final result = await notifier.saveExpense();
      expect(result, isTrue);

      final savedList = await store.expenses.getExpenses();
      final created = savedList.firstWhere((e) => e.title == 'Fibra Internet');
      expect(created.amount, equals(const Money.fromCents(2990)));
      expect(created.primaryCategory, equals(catCasa.id));
    });

    test('updates existing expense in repository', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider('exp-netflix');
      await container.read(provider.future);

      final notifier = container.read(provider.notifier)
        ..setTitle('Netflix Standard')
        ..setAmountText('13,99');

      final result = await notifier.saveExpense();
      expect(result, isTrue);

      final updated = await store.expenses.getExpenseById(
        const ExpenseId.fromTrusted('exp-netflix'),
      );
      expect(updated, isNotNull);
      expect(updated!.title, equals('Netflix Standard'));
      expect(updated.amount, equals(const Money.fromCents(1399)));
    });

    test('returns false when saveExpense is invoked on invalid state', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider(null);
      await container.read(provider.future);

      final notifier = container.read(provider.notifier);
      final result = await notifier.saveExpense();
      expect(result, isFalse);
    });

    test('synchronizes recurrence cadence and start date bidirectionally', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider(null);
      await container.read(provider.future);
      final notifier = container.read(provider.notifier)..setDebitDay(5);

      var state = container.read(provider).asData!.value;
      expect(state.recurrence, equals(Monthly(5)));
      expect(state.startDate, equals(DateTime(2026, 6, 5)));

      notifier.setStartDate(DateTime(2026, 8, 22));
      state = container.read(provider).asData!.value;
      expect(state.startDate, equals(DateTime(2026, 8, 22)));
      expect(state.recurrence, equals(Monthly(22)));

      notifier.setWeeklyDay(DateTime.monday);
      state = container.read(provider).asData!.value;
      expect(state.recurrence, equals(Weekly(DateTime.monday)));
      expect(state.startDate.weekday, equals(DateTime.monday));

      notifier.setYearlyMonthAndDay(month: 11, dayOfMonth: 19);
      state = container.read(provider).asData!.value;
      expect(state.recurrence, equals(Yearly(month: 11, dayOfMonth: 19)));
      expect(state.startDate.month, equals(11));
      expect(state.startDate.day, equals(19));

      notifier.setDurationTerminated();
      state = container.read(provider).asData!.value;
      expect(state.totalInstallments, equals(12));
      final originalEndDate = state.endDate;

      notifier.setStartDate(DateTime(2027, 4, 10));
      state = container.read(provider).asData!.value;
      expect(state.startDate, equals(DateTime(2027, 4, 10)));
      expect(state.totalInstallments, equals(12));
      expect(state.endDate, isNot(equals(originalEndDate)));
    });

    test('creates custom secondary category, refreshes categories, and selects it', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider(null);
      await container.read(provider.future);

      final notifier = container.read(provider.notifier);
      final initialCategoriesCount = container
          .read(provider)
          .asData!
          .value
          .availableCategories
          .length;

      final created = await notifier.createAndSelectSecondaryCategory(
        name: 'Spotify',
        iconKey: 'spotify',
        colorKey: 'emerald',
      );

      final state = container.read(provider).asData!.value;
      expect(state.availableCategories.length, equals(initialCategoriesCount + 1));
      expect(state.availableCategories.any((c) => c.id == created.id), isTrue);
      expect(state.secondaryCategoryIds.contains(created.id), isTrue);
    });

    test('performs on-device primary category autofill upon typing title', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider(null);
      final sub = container.listen(provider, (_, _) {});
      await container.read(provider.future);

      // Typing 'Netflix' triggers on-device autofill to 'subscriptions'
      container.read(provider.notifier).setTitle('Netflix');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final state = container.read(provider).asData!.value;
      expect(state.primaryCategoryId, equals(SystemCategories.subscriptionsId));
      expect(state.hasUserManuallySelectedPrimaryCategory, isFalse);
      sub.close();
    });

    test('does not overwrite primary category when manually selected by user', () async {
      final container = createContainer();
      final provider = expenseFormControllerProvider(null);
      final sub = container.listen(provider, (_, _) {});
      await container.read(provider.future);

      // User manually selects 'utilities'
      container.read(provider.notifier).setPrimaryCategory(SystemCategories.utilitiesId);

      var state = container.read(provider).asData!.value;
      expect(state.hasUserManuallySelectedPrimaryCategory, isTrue);
      expect(state.primaryCategoryId, equals(SystemCategories.utilitiesId));

      // User types 'Netflix' - should NOT overwrite manual selection
      container.read(provider.notifier).setTitle('Netflix');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      state = container.read(provider).asData!.value;
      expect(state.primaryCategoryId, equals(SystemCategories.utilitiesId));
      sub.close();
    });

    test('fetches smart suggestions for PRO user and ignores for free user', () async {
      final freeContainer = createContainer(profile: kFixtureUserProfileGuest);
      final freeProvider = expenseFormControllerProvider(null);
      final freeSub = freeContainer.listen(freeProvider, (_, _) {});
      await freeContainer.read(freeProvider.future);
      freeContainer.read(freeProvider.notifier).setTitle('Spotify Premium');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final freeState = freeContainer.read(freeProvider).asData!.value;
      expect(freeState.suggestions, isEmpty);
      expect(freeState.primaryCategoryId, equals(SystemCategories.subscriptionsId));
      freeSub.close();

      final proContainer = createContainer(profile: kFixtureUserProfilePro);
      final proProvider = expenseFormControllerProvider(null);
      final proSub = proContainer.listen(proProvider, (_, _) {});
      await proContainer.read(proProvider.future);
      proContainer.read(proProvider.notifier).setTitle('Spotify Premium');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(proContainer.read(proProvider).asData!.value.suggestions, isEmpty);

      proContainer.read(proProvider.notifier).setTitle('Amazon Prime');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final proState = proContainer.read(proProvider).asData!.value;
      expect(proState.suggestions, isNotEmpty);
      final suggestion = proState.suggestions.firstWhere((s) => s.suggestedTag == 'Amazon Prime');
      expect(suggestion.suggestedTag, equals('Amazon Prime'));
      await proContainer.read(proProvider.notifier).applySuggestion(suggestion);

      final updatedState = proContainer.read(proProvider).asData!.value;
      expect(updatedState.primaryCategoryId, equals(SystemCategories.subscriptionsId));
      expect(
        updatedState.availableCategories.any(
          (c) => c.name == 'Amazon Prime' && updatedState.secondaryCategoryIds.contains(c.id),
        ),
        isTrue,
      );
      proSub.close();
    });

    test('filters out suggestions for categories that are hidden/unavailable', () async {
      // Hide utilities category in store (not referenced by existingExpense)
      await store.categories.hideCategory(SystemCategories.utilitiesId);

      final container = createContainer(profile: kFixtureUserProfilePro);
      final provider = expenseFormControllerProvider(null);
      final sub = container.listen(provider, (_, _) {});
      await container.read(provider.future);

      container.read(provider.notifier).setTitle('Bolletta Luce');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final state = container.read(provider).asData!.value;
      // Because utilities is hidden, it should not be autofilled or in suggestions
      expect(state.primaryCategoryId, isNot(equals(SystemCategories.utilitiesId)));
      expect(
        state.suggestions.any((s) => s.primaryCategoryId == SystemCategories.utilitiesId),
        isFalse,
      );
      sub.close();
    });

    test('saving 10th expense invokes checkExpenseMilestone', () async {
      final fakeReview = FakeInAppReviewService(clock: fakeClock);
      for (var i = 1; i <= 8; i++) {
        await store.expenses.saveExpense(
          Expense(
            id: ExpenseId('exp-batch-$i'),
            title: 'Expense $i',
            amount: const Money.fromCents(1000),
            recurrence: Monthly(i),
            categoryIds: const [SystemCategories.subscriptionsId],
            startDate: DateTime(2026),
          ),
        );
      }
      expect((await store.expenses.getExpenses()).length, equals(9));

      final container = createContainer(reviewService: fakeReview);
      final provider = expenseFormControllerProvider(null);
      final sub = container.listen(provider, (_, _) {});
      await container.read(provider.future);

      final notifier = container.read(provider.notifier)
        ..setTitle('Tenth Expense')
        ..setAmountText('25.00')
        ..setPrimaryCategory(SystemCategories.subscriptionsId);

      final success = await notifier.saveExpense();
      expect(success, isTrue);
      expect((await store.expenses.getExpenses()).length, equals(10));
      expect(fakeReview.requestedMilestones, contains(ReviewMilestone.tenthExpenseSaved));
      sub.close();
    });

    test('disabling variable amount clears lastBilledAmount and lastBilledDate on save', () async {
      final variableExpense = kFixtureExpenseElectricityVariable.copyWith(
        categoryIds: const [SystemCategories.utilitiesId],
      );
      await store.expenses.saveExpense(variableExpense);

      final container = createContainer();
      final provider = expenseFormControllerProvider(variableExpense.id.value);
      final sub = container.listen(provider, (_, _) {});
      final loaded = await container.read(provider.future);

      expect(loaded.isVariableAmount, isTrue);
      expect(loaded.lastBilledAmount, isNotNull);
      expect(loaded.lastBilledDate, isNotNull);

      final notifier = container.read(provider.notifier)..setVariableAmount(isVariable: false);
      final afterToggle = container.read(provider).asData!.value;
      expect(afterToggle.isVariableAmount, isFalse);
      expect(afterToggle.lastBilledAmount, isNull);
      expect(afterToggle.lastBilledDate, isNull);

      final saved = await notifier.saveExpense();
      expect(saved, isTrue);

      final persisted = await store.expenses.getExpenseById(variableExpense.id);
      expect(persisted!.isVariableAmount, isFalse);
      expect(persisted.lastBilledAmount, isNull);
      expect(persisted.lastBilledDate, isNull);
      sub.close();
    });
  });
}
