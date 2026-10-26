import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProfileState Unit Tests', () {
    final guestProfile = UserProfile(
      id: const UserProfileId('usr-1'),
      isGuest: true,
      tier: SubscriptionTier.free,
      themeMode: ProfileThemeMode.system,
      cloudSyncEnabled: false,
      createdAt: kFixtureReferenceDate,
      updatedAt: kFixtureReferenceDate,
    );

    test('exposes convenience getters isCloudSyncEnabled and isGuest', () {
      final state = ProfileState(profile: guestProfile, totalExpensesCount: 5);

      expect(state.isGuest, isTrue);
      expect(state.isCloudSyncEnabled, isFalse);
      expect(state.totalExpensesCount, equals(5));
      expect(state.isSyncing, isFalse);
      expect(state.syncError, isNull);
    });

    test('copyWith updates specified properties', () {
      final state = ProfileState(profile: guestProfile, totalExpensesCount: 5);

      final updated = state.copyWith(
        totalExpensesCount: 10,
        isSyncing: true,
        syncError: 'Network error',
      );

      expect(updated.totalExpensesCount, equals(10));
      expect(updated.isSyncing, isTrue);
      expect(updated.syncError, equals('Network error'));
      expect(updated.isGuest, isTrue);
    });

    test('structural equality and hashCode', () {
      final state1 = ProfileState(profile: guestProfile, totalExpensesCount: 3);
      final state2 = ProfileState(profile: guestProfile, totalExpensesCount: 3);

      expect(state1, equals(state2));
      expect(state1.hashCode, equals(state2.hashCode));
      expect(state1.toString(), contains('count: 3'));
    });
  });

  group('ProfileController Integration Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    setUp(() async {
      fakeClock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      await ensureDefaultCategoriesSeeded(store.categories);
      await ensureDefaultProfileSeeded(store.userProfiles, clock: fakeClock);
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
      final sub = container.listen(profileControllerProvider, (_, _) {});
      addTearDown(sub.close);
      addTearDown(container.dispose);
      return container;
    }

    test('emits active guest profile and initial zero expenses', () async {
      final container = createContainer();
      final state = await container.read(profileControllerProvider.future);

      expect(state.isGuest, isTrue);
      expect(state.isCloudSyncEnabled, isFalse);
      expect(state.totalExpensesCount, equals(0));
      expect(state.profile.themeMode, equals(ProfileThemeMode.system));
    });

    test('toggleCloudSync enables and disables sync with zero data loss', () async {
      final container = createContainer();
      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      // Add dummy expense to local store
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-1'),
        title: 'Affitto',
        amount: const Money.fromCents(65000),
        recurrence: Monthly(1),
        categoryIds: const [SystemCategories.leasesId],
        startDate: fakeClock.now(),
      );
      await store.expenses.saveExpense(expense);
      await pumpEventQueue();

      // Toggle ON
      await controller.toggleCloudSync();
      await pumpEventQueue();

      final stateOn = container.read(profileControllerProvider).value!;
      expect(stateOn.isCloudSyncEnabled, isTrue);
      expect(stateOn.totalExpensesCount, equals(1));

      // Toggle OFF
      await controller.toggleCloudSync();
      await pumpEventQueue();

      final stateOff = container.read(profileControllerProvider).value!;
      expect(stateOff.isCloudSyncEnabled, isFalse);
      // Zero data loss: local expense remains untouched
      expect(stateOff.totalExpensesCount, equals(1));
      final allExpenses = await store.expenses.getExpenses();
      expect(allExpenses.length, equals(1));
    });

    test('setThemeMode updates theme preference in store', () async {
      final container = createContainer();
      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      await controller.setThemeMode(ProfileThemeMode.dark);
      await pumpEventQueue();

      final state = container.read(profileControllerProvider).value!;
      expect(state.profile.themeMode, equals(ProfileThemeMode.dark));
    });

    test('toggleTheme toggles light and dark mode', () async {
      final container = createContainer();
      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      // System with light brightness -> toggles to dark
      await controller.toggleTheme(Brightness.light);
      await pumpEventQueue();

      var state = container.read(profileControllerProvider).value!;
      expect(state.profile.themeMode, equals(ProfileThemeMode.dark));

      // Dark -> toggles to light
      await controller.toggleTheme(Brightness.dark);
      await pumpEventQueue();

      state = container.read(profileControllerProvider).value!;
      expect(state.profile.themeMode, equals(ProfileThemeMode.light));
    });

    test('signInAndLinkGoogleAccount integrates with AuthService and links account', () async {
      final container = createContainer();
      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      final success = await controller.signInAndLinkGoogleAccount();
      await pumpEventQueue();

      expect(success, isTrue);
      final linkedState = container.read(profileControllerProvider).value!;
      expect(linkedState.isGuest, isFalse);
      expect(linkedState.profile.email, equals('mario.rossi@gmail.com'));
      expect(linkedState.profile.displayName, equals('Mario Rossi'));
      expect(linkedState.isCloudSyncEnabled, isTrue);
    });

    test('linkGoogleAccount updates user details, enables sync, and unlinks safely', () async {
      final container = createContainer();
      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      // Link Google Account
      await controller.linkGoogleAccount(
        id: 'google-uid-123',
        email: 'user@example.com',
        displayName: 'Mario Rossi',
        photoUrl: 'https://example.com/avatar.png',
      );
      await pumpEventQueue();

      final linkedState = container.read(profileControllerProvider).value!;
      expect(linkedState.isGuest, isFalse);
      expect(linkedState.profile.email, equals('user@example.com'));
      expect(linkedState.profile.displayName, equals('Mario Rossi'));
      expect(linkedState.isCloudSyncEnabled, isTrue);

      // Unlink Google Account
      await controller.unlinkGoogleAccount();
      await pumpEventQueue();

      final unlinkedState = container.read(profileControllerProvider).value!;
      expect(unlinkedState.isGuest, isTrue);
      expect(unlinkedState.profile.email, isNull);
      expect(unlinkedState.isCloudSyncEnabled, isFalse);
    });

    test('deleteAccountAndData clears local data when requested', () async {
      final container = createContainer();
      final controller = container.read(profileControllerProvider.notifier);
      await container.read(profileControllerProvider.future);

      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-2'),
        title: 'Palestra',
        amount: const Money.fromCents(5000),
        recurrence: Monthly(5),
        categoryIds: const [SystemCategories.subscriptionsId],
        startDate: fakeClock.now(),
      );
      await store.expenses.saveExpense(expense);
      await pumpEventQueue();

      await controller.deleteAccountAndData(clearLocalData: true);
      await pumpEventQueue();

      final state = container.read(profileControllerProvider).value!;
      expect(state.isGuest, isTrue);
      expect(state.totalExpensesCount, equals(0));
      final expensesRemaining = await store.expenses.getExpenses();
      expect(expensesRemaining, isEmpty);
    });
  });
}
