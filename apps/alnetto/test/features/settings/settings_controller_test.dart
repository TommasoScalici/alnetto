import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/settings/application/settings_controller.dart';
import 'package:alnetto/features/settings/application/settings_state.dart';
import 'package:alnetto/features/settings/application/theme_mode_controller.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('SettingsState Unit Tests', () {
    const baseIncome = Money.fromCents(100000);

    test('exposes convenience getters hasBaseIncome and categoryCount', () {
      const stateWithIncome = SettingsState(
        baseIncome: baseIncome,
        categories: [kFixtureCategoryHousing],
        themeMode: ThemeMode.system,
      );

      expect(stateWithIncome.hasBaseIncome, isTrue);
      expect(stateWithIncome.categoryCount, equals(1));

      const stateWithoutIncome = SettingsState(categories: [], themeMode: ThemeMode.dark);

      expect(stateWithoutIncome.hasBaseIncome, isFalse);
      expect(stateWithoutIncome.categoryCount, equals(0));
    });

    test('copyWith updates specified properties', () {
      const state = SettingsState(
        baseIncome: baseIncome,
        categories: [kFixtureCategoryHousing],
        themeMode: ThemeMode.system,
      );

      final updated = state.copyWith(baseIncome: () => null, themeMode: ThemeMode.dark);

      expect(updated.hasBaseIncome, isFalse);
      expect(updated.themeMode, equals(ThemeMode.dark));
      expect(updated.categories, equals([kFixtureCategoryHousing]));
    });

    test('structural equality and hashCode', () {
      const state1 = SettingsState(
        baseIncome: baseIncome,
        categories: [kFixtureCategoryHousing],
        themeMode: ThemeMode.light,
      );
      const state2 = SettingsState(
        baseIncome: baseIncome,
        categories: [kFixtureCategoryHousing],
        themeMode: ThemeMode.light,
      );

      expect(state1, equals(state2));
      expect(state1.hashCode, equals(state2.hashCode));
      expect(state1.toString(), contains('themeMode: ThemeMode.light'));
    });
  });

  group('SettingsController Integration Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    setUp(() {
      fakeClock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: fakeClock);
    });

    tearDown(() async {
      await store.close();
    });

    ProviderContainer createContainer() {
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(fakeClock),
          dataStoreProvider.overrideWithValue(store),
        ],
      );
      final sub = container.listen(settingsControllerProvider, (_, _) {});
      addTearDown(sub.close);
      addTearDown(container.dispose);
      return container;
    }

    test('emits combined settings state with empty base income and categories initially', () async {
      final container = createContainer();
      final state = await container.read(settingsControllerProvider.future);

      expect(state.baseIncome, isNull);
      expect(state.categories, isEmpty);
      expect(state.themeMode, equals(ThemeMode.system));
    });

    test('saveBaseIncome and deleteBaseIncome persist reactively to store', () async {
      final container = createContainer();
      final controller = container.read(settingsControllerProvider.notifier);
      await container.read(settingsControllerProvider.future);

      // Save initial base income
      await controller.saveBaseIncome(const Money.fromCents(120000));
      await pumpEventQueue();

      final stateWithIncome = container.read(settingsControllerProvider).value!;
      expect(stateWithIncome.baseIncome, equals(const Money.fromCents(120000)));

      // Delete base income
      await controller.deleteBaseIncome();
      final currentIncome = await store.incomes.getBaseIncome();
      expect(currentIncome, isNull);
    });

    test('saveCategory creates new category and updates existing', () async {
      final container = createContainer();
      final controller = container.read(settingsControllerProvider.notifier);

      // Create category
      await controller.saveCategory(
        name: 'Palestra',
        iconKey: 'fitness_center',
        colorKey: 'emerald',
      );

      final categories = await store.categories.getCategories();
      expect(categories, hasLength(1));
      final cat = categories.first;
      expect(cat.name, equals('Palestra'));
      expect(cat.iconKey, equals('fitness_center'));
      expect(cat.colorKey, equals('emerald'));

      // Update category
      await controller.saveCategory(
        id: cat.id,
        name: 'Palestra & Sport',
        iconKey: 'fitness_center',
        colorKey: 'blue',
      );

      final updated = await store.categories.getCategoryById(cat.id);
      expect(updated!.name, equals('Palestra & Sport'));
      expect(updated.colorKey, equals('blue'));
    });

    test('deleteCategory deletes category or throws when referenced by expenses', () async {
      await store.categories.saveCategory(kFixtureCategoryHousing);
      final container = createContainer();
      final controller = container.read(settingsControllerProvider.notifier);

      // Delete unused category
      await controller.deleteCategory(kFixtureCategoryHousing.id);
      expect(await store.categories.getCategories(), isEmpty);

      // Re-add and associate with expense
      await store.categories.saveCategory(kFixtureCategoryHousing);
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-1'),
        title: 'Affitto',
        amount: const Money.fromCents(75000),
        recurrence: Monthly(1),
        categoryIds: [kFixtureCategoryHousing.id],
        startDate: kFixtureReferenceDate,
      );
      await store.expenses.saveExpense(expense);

      // Attempt deletion should throw AppFailureException wrapping CategoryInUseFailure
      expect(
        () => controller.deleteCategory(kFixtureCategoryHousing.id),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<CategoryInUseFailure>(),
          ),
        ),
      );
    });

    test('setThemeMode updates theme preference', () async {
      final container = createContainer();

      await container.read(settingsControllerProvider.notifier).setThemeMode(ThemeMode.dark);
      expect(container.read(appThemeModeControllerProvider), equals(ThemeMode.dark));

      await container.read(settingsControllerProvider.notifier).setThemeMode(ThemeMode.light);
      expect(container.read(appThemeModeControllerProvider), equals(ThemeMode.light));
    });
  });
}
