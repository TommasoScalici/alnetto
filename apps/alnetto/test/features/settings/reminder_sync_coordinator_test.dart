import 'dart:async';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/settings/application/reminder_sync_coordinator.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _SerializedSpyNotificationService extends FakeNotificationService {
  int inFlight = 0;
  int maxConcurrent = 0;
  final List<String> callLog = [];
  Completer<void>? scheduleStartedGate;
  Completer<void>? scheduleReleaseGate;

  @override
  Future<void> scheduleReminders({
    required List<ScheduledExpenseReminder> reminders,
    required ReminderTitleBuilder titleBuilder,
    required ReminderBodyBuilder bodyBuilder,
    String? channelName,
    String? channelDescription,
  }) async {
    inFlight++;
    if (inFlight > maxConcurrent) {
      maxConcurrent = inFlight;
    }
    callLog.add('schedule:${reminders.length}');
    scheduleStartedGate?.complete();
    if (scheduleReleaseGate != null) {
      await scheduleReleaseGate!.future;
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    try {
      await super.scheduleReminders(
        reminders: reminders,
        titleBuilder: titleBuilder,
        bodyBuilder: bodyBuilder,
        channelName: channelName,
        channelDescription: channelDescription,
      );
    } finally {
      inFlight--;
    }
  }

  @override
  Future<void> cancelAllReminders() async {
    inFlight++;
    if (inFlight > maxConcurrent) {
      maxConcurrent = inFlight;
    }
    callLog.add('cancel');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    try {
      await super.cancelAllReminders();
    } finally {
      inFlight--;
    }
  }
}

void main() {
  group('ReminderSyncCoordinator', () {
    late AlNettoDataStore store;
    late FakeClock clock;
    late FakeNotificationService fakeNotifications;
    late ProviderContainer container;

    final fixedNow = DateTime(2026, 10, 15, 8);
    const catId = CategoryId.fromTrusted('cat-utilities');

    ProviderContainer buildContainer(NotificationService service) {
      return ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          notificationServiceProvider.overrideWithValue(service),
        ],
      );
    }

    Expense buildExpense({
      required String id,
      required String title,
      int cents = 2990,
      int dueDay = 20,
    }) {
      return Expense(
        id: ExpenseId.fromTrusted(id),
        title: title,
        amount: Money.fromCents(cents),
        recurrence: Monthly(dueDay),
        categoryIds: const [catId],
        startDate: DateTime(2026),
      );
    }

    setUp(() async {
      clock = FakeClock(fixedNow);
      store = AlNettoDataStore.inMemory(clock: clock);
      fakeNotifications = FakeNotificationService();
      container = buildContainer(fakeNotifications);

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

    test('serializes concurrent syncReminders calls and prevents overlapping runs', () async {
      final spy = _SerializedSpyNotificationService();
      final localContainer = buildContainer(spy);
      addTearDown(localContainer.dispose);

      final coordinator = localContainer.read(reminderSyncCoordinatorProvider.notifier);
      final enabledProfile = UserProfile.guest(
        id: UserProfileId.fromTrusted('guest-1'),
        now: fixedNow,
        notificationsEnabled: true,
      );
      final expense = buildExpense(id: 'e-serial', title: 'Fibra');

      await Future.wait([
        coordinator.syncReminders(profile: enabledProfile, expenses: [expense]),
        coordinator.syncReminders(profile: enabledProfile, expenses: const []),
        coordinator.syncReminders(
          profile: enabledProfile.copyWith(notificationsEnabled: false),
          expenses: [expense],
        ),
      ]);

      expect(spy.maxConcurrent, equals(1));
      expect(spy.callLog, equals(['schedule:1', 'schedule:0', 'cancel']));
      expect(spy.scheduledReminders, isEmpty);
    });

    test('stream emissions do not re-initialize service or double-trigger sync', () async {
      final coordinatorSub = container.listen(reminderSyncCoordinatorProvider, (_, _) {});
      addTearDown(coordinatorSub.close);
      await Future.wait([
        container.read(currentProfileProvider.future),
        container.read(expensesStreamProvider.future),
      ]);
      await pumpEventQueue();
      expect(fakeNotifications.initializeCount, equals(1));
      expect(fakeNotifications.cancelCount, equals(1));
      final baseSchedules = fakeNotifications.scheduleCount;

      final profileEnabledGate = Completer<void>();
      final profileSub = container.listen(currentProfileProvider, (_, next) {
        if ((next.value?.notificationsEnabled ?? false) && !profileEnabledGate.isCompleted) {
          profileEnabledGate.complete();
        }
      });
      addTearDown(profileSub.close);

      final existingProfile = (await store.userProfiles.getProfile())!;
      await store.userProfiles.saveProfile(
        existingProfile.copyWith(notificationsEnabled: true, updatedAt: fixedNow),
      );
      await profileEnabledGate.future;
      await pumpEventQueue();
      expect(fakeNotifications.initializeCount, equals(1));
      expect(fakeNotifications.scheduleCount, equals(baseSchedules + 1));

      final expenseAddedGate = Completer<void>();
      final expenseSub = container.listen(expensesStreamProvider, (_, next) {
        if ((next.value?.length ?? 0) == 1 && !expenseAddedGate.isCompleted) {
          expenseAddedGate.complete();
        }
      });
      addTearDown(expenseSub.close);

      await store.expenses.saveExpense(
        buildExpense(id: 'e-stream', title: 'Palestra', cents: 4500),
      );
      await expenseAddedGate.future;
      await pumpEventQueue();
      expect(fakeNotifications.initializeCount, equals(1));
      expect(fakeNotifications.scheduleCount, equals(baseSchedules + 2));
      expect(fakeNotifications.scheduledReminders, hasLength(1));
    });

    test('localizes titles, ICU plural bodies, amounts, and Android channel metadata', () async {
      final coordinator = container.read(reminderSyncCoordinatorProvider.notifier);

      for (final days in [0, 1, 3]) {
        final profile = UserProfile.guest(
          id: UserProfileId.fromTrusted('guest-1'),
          now: fixedNow,
          notificationsEnabled: true,
          reminderDaysBefore: days,
        );
        final expense = buildExpense(
          id: 'e-$days',
          title: 'Electricity',
          cents: 6500,
          dueDay: 15 + days,
        );
        final id = ExpenseReminderCalculator.notificationIdFor(expense.id);

        await coordinator.syncReminders(
          profile: profile,
          expenses: [expense],
          localeOverride: 'it',
        );
        expect(fakeNotifications.lastChannelName, equals('Promemoria scadenze AlNetto'));
        expect(fakeNotifications.lastChannelDescription, contains('abbonamenti'));
        expect(fakeNotifications.scheduledTitles[id], equals('Scadenza imminente: Electricity'));
        final itBody = fakeNotifications.scheduledBodies[id]!;
        expect(itBody, contains(CurrencyFormatter.format(expense.amount, locale: 'it')));
        expect(itBody, contains(days == 0 ? 'Oggi' : (days == 1 ? 'Domani' : 'Tra 3 giorni')));

        await coordinator.syncReminders(
          profile: profile,
          expenses: [expense],
          localeOverride: 'en',
        );
        expect(fakeNotifications.lastChannelName, equals('AlNetto Expense Reminders'));
        expect(fakeNotifications.lastChannelDescription, contains('upcoming recurring'));
        expect(fakeNotifications.scheduledTitles[id], equals('Upcoming due date: Electricity'));
        final enBody = fakeNotifications.scheduledBodies[id]!;
        expect(enBody, contains('€65.00'));
        expect(
          enBody,
          contains(days == 0 ? 'due today' : (days == 1 ? 'due tomorrow' : 'due in 3 days')),
        );
      }
    });

    test('setNotificationsEnabled(false) waits for in-flight schedule before cancelling', () async {
      final spy = _SerializedSpyNotificationService()
        ..scheduleStartedGate = Completer<void>()
        ..scheduleReleaseGate = Completer<void>();
      final localContainer = buildContainer(spy);
      addTearDown(localContainer.dispose);

      final coordinator = localContainer.read(reminderSyncCoordinatorProvider.notifier);
      final enabledProfile = UserProfile.guest(
        id: UserProfileId.fromTrusted('guest-1'),
        now: fixedNow,
        notificationsEnabled: true,
      );
      final expense = buildExpense(id: 'e-race', title: 'Water', cents: 3200);

      final inFlightSync = coordinator.syncReminders(profile: enabledProfile, expenses: [expense]);
      await spy.scheduleStartedGate!.future;

      final disableFuture = coordinator.setNotificationsEnabled(enable: false);
      await pumpEventQueue();
      expect(spy.cancelCount, equals(0));

      spy.scheduleReleaseGate!.complete();
      await Future.wait([inFlightSync, disableFuture]);

      expect(spy.maxConcurrent, equals(1));
      expect(spy.callLog.last, equals('cancel'));
      expect(spy.cancelCount, greaterThanOrEqualTo(1));
      expect(spy.scheduledReminders, isEmpty);
    });
  });
}
