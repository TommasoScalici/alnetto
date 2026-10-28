import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/settings/application/reminder_sync_coordinator.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReminderSyncCoordinator', () {
    late AlNettoDataStore store;
    late FakeClock clock;
    late FakeNotificationService fakeNotifications;
    late ProviderContainer container;

    final fixedNow = DateTime(2026, 10, 15, 8);
    const catId = CategoryId.fromTrusted('cat-utilities');

    setUp(() async {
      clock = FakeClock(fixedNow);
      store = AlNettoDataStore.inMemory(clock: clock);
      fakeNotifications = FakeNotificationService();

      container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          notificationServiceProvider.overrideWithValue(fakeNotifications),
        ],
      );

      // Seed default category and profile
      await ensureDefaultCategoriesSeeded(store.categories);
      await ensureDefaultProfileSeeded(store.userProfiles, clock: clock);
    });

    tearDown(() async {
      container.dispose();
      await store.close();
    });

    test('cancels all reminders when notifications are disabled in profile', () async {
      final coordinator = container.read(reminderSyncCoordinatorProvider.notifier);

      final profile = UserProfile.guest(id: UserProfileId.fromTrusted('guest-1'), now: fixedNow);

      final expense = Expense(
        id: const ExpenseId.fromTrusted('e1'),
        title: 'Internet',
        amount: const Money.fromCents(2999),
        recurrence: Monthly(20),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      );

      await coordinator.syncReminders(profile: profile, expenses: [expense]);

      expect(fakeNotifications.scheduledReminders, isEmpty);
      expect(fakeNotifications.cancelCount, 1);
    });

    test('schedules reminders for active expenses when enabled', () async {
      final coordinator = container.read(reminderSyncCoordinatorProvider.notifier);

      final profile = UserProfile.guest(
        id: UserProfileId.fromTrusted('guest-1'),
        now: fixedNow,
        notificationsEnabled: true,
      );

      final active = Expense(
        id: const ExpenseId.fromTrusted('e-active'),
        title: 'Electricity',
        amount: const Money.fromCents(6500),
        recurrence: Monthly(20),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      );

      final optOut = Expense(
        id: const ExpenseId.fromTrusted('e-optout'),
        title: 'Micro Sub',
        amount: const Money.fromCents(99),
        recurrence: Monthly(20),
        categoryIds: const [catId],
        startDate: DateTime(2026),
        reminderEnabled: false,
      );

      await coordinator.syncReminders(profile: profile, expenses: [active, optOut]);

      expect(fakeNotifications.scheduledReminders, hasLength(1));
      final rem = fakeNotifications.scheduledReminders.first;
      expect(rem.expenseId, equals(active.id));
      expect(rem.scheduledAt, equals(DateTime(2026, 10, 19, 9)));
    });

    test('setNotificationsEnabled succeeds when permission granted', () async {
      final coordinator = container.read(reminderSyncCoordinatorProvider.notifier);
      fakeNotifications.permissionGranted = true;

      final result = await coordinator.setNotificationsEnabled(enable: true);
      expect(result, isTrue);

      final profile = await store.userProfiles.getProfile();
      expect(profile?.notificationsEnabled, isTrue);
    });

    test('setNotificationsEnabled fails when permission denied', () async {
      final coordinator = container.read(reminderSyncCoordinatorProvider.notifier);
      fakeNotifications.permissionGranted = false;

      final result = await coordinator.setNotificationsEnabled(enable: true);
      expect(result, isFalse);

      final profile = await store.userProfiles.getProfile();
      expect(profile?.notificationsEnabled, isFalse);
    });

    test('setReminderDaysBefore updates user profile', () async {
      final coordinator = container.read(reminderSyncCoordinatorProvider.notifier);

      await coordinator.setReminderDaysBefore(3);

      final profile = await store.userProfiles.getProfile();
      expect(profile?.reminderDaysBefore, 3);
    });

    test('setReminderTime updates user profile hour and minute', () async {
      final coordinator = container.read(reminderSyncCoordinatorProvider.notifier);

      await coordinator.setReminderTime(hour: 10, minute: 30);

      final profile = await store.userProfiles.getProfile();
      expect(profile?.reminderHour, 10);
      expect(profile?.reminderMinute, 30);
    });

    test('toggleExpenseReminder toggles flag on stored expense', () async {
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-toggle'),
        title: 'Gym',
        amount: const Money.fromCents(4000),
        recurrence: Monthly(1),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      );
      await store.expenses.saveExpense(expense);

      final coordinator = container.read(reminderSyncCoordinatorProvider.notifier);
      await coordinator.toggleExpenseReminder(expense.id);

      final updated = await store.expenses.getExpenseById(expense.id);
      expect(updated?.reminderEnabled, isFalse);

      await coordinator.toggleExpenseReminder(expense.id);
      final updated2 = await store.expenses.getExpenseById(expense.id);
      expect(updated2?.reminderEnabled, isTrue);
    });

    test('build initializes notification service and registers tap handler', () async {
      container.read(reminderSyncCoordinatorProvider);
      await pumpEventQueue();

      expect(fakeNotifications.tappedCallback, isNotNull);
    });
  });
}
