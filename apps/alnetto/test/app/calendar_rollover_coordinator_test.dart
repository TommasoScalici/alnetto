import 'dart:ui' show PlatformDispatcher;

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/calendar_rollover_coordinator.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/analytics/application/analytics_controller.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/expenses/application/expenses_list_controller.dart';
import 'package:alnetto/features/home_widget/application/home_widget_sync_coordinator.dart';
import 'package:alnetto/features/home_widget/data/fake_home_widget_service.dart';
import 'package:alnetto/features/settings/application/reminder_sync_coordinator.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  group('CalendarRolloverCoordinator', () {
    late AlNettoDataStore store;
    late FakeClock clock;
    late FakeHomeWidgetService fakeHomeWidget;
    late FakeNotificationService fakeNotifications;

    const catId = CategoryId.fromTrusted('cat-utilities');

    Future<void> seedFinancialData({required DateTime initialNow}) async {
      await ensureDefaultCategoriesSeeded(store.categories);
      final seeded = await ensureDefaultProfileSeeded(store.userProfiles, clock: clock);
      await store.userProfiles.saveProfile(
        seeded.copyWith(notificationsEnabled: true, updatedAt: initialNow),
      );
      await store.incomes.setBaseIncome(const Money.fromCents(200000));
      await store.incomes.setOverride(
        MonthlyIncomeOverride(
          id: const IncomeOverrideId.fromTrusted('ovr-oct'),
          yearMonth: const YearMonth.fromTrusted(2026, 10),
          amount: const Money.fromCents(300000),
          createdAt: initialNow,
          updatedAt: initialNow,
        ),
      );
      await store.incomes.setOverride(
        MonthlyIncomeOverride(
          id: const IncomeOverrideId.fromTrusted('ovr-nov'),
          yearMonth: const YearMonth.fromTrusted(2026, 11),
          amount: const Money.fromCents(250000),
          createdAt: initialNow,
          updatedAt: initialNow,
        ),
      );
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-1'),
          title: 'Luce & Gas',
          amount: const Money.fromCents(50000),
          recurrence: Monthly(20),
          categoryIds: const [catId],
          startDate: DateTime(2026),
        ),
      );
    }

    ProviderContainer buildContainer() {
      return ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          homeWidgetServiceProvider.overrideWithValue(fakeHomeWidget),
          notificationServiceProvider.overrideWithValue(fakeNotifications),
        ],
      );
    }

    Future<void> flushStreams() async {
      await pumpEventQueue();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await pumpEventQueue();
    }

    setUp(() async {
      await initializeDateFormatting('it');
      clock = FakeClock(DateTime(2026, 10, 31, 10));
      store = AlNettoDataStore.inMemory(clock: clock);
      fakeHomeWidget = FakeHomeWidgetService();
      fakeNotifications = FakeNotificationService();
    });

    tearDown(() async {
      fakeHomeWidget.dispose();
      await store.close();
    });

    test('same-day checkDateRollover is a no-op and does not rebuild monthly income', () async {
      await seedFinancialData(initialNow: clock.now());
      final container = buildContainer();
      addTearDown(container.dispose);

      var incomeEmitCount = 0;
      final rolloverSub = container.listen(calendarRolloverCoordinatorProvider, (_, _) {});
      final incomeSub = container.listen(currentMonthlyIncomeProvider, (_, next) {
        if (next.hasValue) incomeEmitCount++;
      }, fireImmediately: true);
      addTearDown(rolloverSub.close);
      addTearDown(incomeSub.close);

      await flushStreams();
      expect(container.read(calendarRolloverCoordinatorProvider), DateTime(2026, 10, 31));
      expect(incomeEmitCount, 1);

      clock.advance(const Duration(hours: 13, minutes: 55));
      final rolledOver = container
          .read(calendarRolloverCoordinatorProvider.notifier)
          .checkDateRollover();

      await flushStreams();
      expect(rolledOver, isFalse);
      expect(container.read(calendarRolloverCoordinatorProvider), DateTime(2026, 10, 31));
      expect(incomeEmitCount, 1);
    });

    test(
      'end-of-month midnight rollover refreshes monthly income, controllers, widget, and reminders',
      () async {
        clock = FakeClock(DateTime(2026, 10, 31, 23, 55));
        await store.close();
        store = AlNettoDataStore.inMemory(clock: clock);
        await seedFinancialData(initialNow: clock.now());

        final container = buildContainer();
        addTearDown(container.dispose);

        final subs = [
          container.listen(calendarRolloverCoordinatorProvider, (_, _) {}),
          container.listen(currentMonthlyIncomeProvider, (_, _) {}),
          container.listen(dashboardControllerProvider, (_, _) {}),
          container.listen(analyticsControllerProvider, (_, _) {}),
          container.listen(expensesListControllerProvider, (_, _) {}),
          container.listen(homeWidgetSyncCoordinatorProvider, (_, _) {}),
          container.listen(reminderSyncCoordinatorProvider, (_, _) {}),
        ];
        addTearDown(() {
          for (final sub in subs) {
            sub.close();
          }
        });

        await flushStreams();

        expect(
          container.read(currentMonthlyIncomeProvider).requireValue.effectiveIncome,
          const Money.fromCents(300000),
        );
        expect(
          container.read(dashboardControllerProvider).requireValue.referenceDate,
          DateTime(2026, 10, 31, 23, 55),
        );
        expect(
          container.read(analyticsControllerProvider).requireValue.cashflowProjection.first.month,
          10,
        );
        expect(
          container.read(expensesListControllerProvider).requireValue.now,
          DateTime(2026, 10, 31, 23, 55),
        );
        final scheduleCountBefore = fakeNotifications.scheduleCount;

        // Cross midnight into November 1st.
        clock.advance(const Duration(minutes: 10));
        final rolledOver = container
            .read(calendarRolloverCoordinatorProvider.notifier)
            .checkDateRollover();
        await flushStreams();

        expect(rolledOver, isTrue);
        expect(container.read(calendarRolloverCoordinatorProvider), DateTime(2026, 11));

        final novIncome = container.read(currentMonthlyIncomeProvider).requireValue;
        expect(novIncome.yearMonth, const YearMonth.fromTrusted(2026, 11));
        expect(novIncome.effectiveIncome, const Money.fromCents(250000));

        final dashNov = container.read(dashboardControllerProvider).requireValue;
        expect(dashNov.referenceDate, DateTime(2026, 11, 1, 0, 5));
        expect(dashNov.monthlyIncome?.effectiveIncome, const Money.fromCents(250000));

        final analyticsNov = container.read(analyticsControllerProvider).requireValue;
        expect(analyticsNov.now, DateTime(2026, 11, 1, 0, 5));
        expect(analyticsNov.cashflowProjection.first.month, 11);

        final listNov = container.read(expensesListControllerProvider).requireValue;
        expect(listNov.now, DateTime(2026, 11, 1, 0, 5));

        expect(fakeHomeWidget.latestSnapshot?.spentPercentage, 20); // 50000 / 250000 = 20%
        expect(fakeNotifications.scheduleCount, greaterThan(scheduleCountBefore));
        expect(fakeNotifications.scheduledReminders.first.dueDate, DateTime(2026, 11, 20));
      },
    );

    test(
      'same-month day rollover updates state and refreshes date-sensitive controllers',
      () async {
        clock = FakeClock(DateTime(2026, 10, 14, 23, 50));
        await store.close();
        store = AlNettoDataStore.inMemory(clock: clock);
        await seedFinancialData(initialNow: clock.now());

        final container = buildContainer();
        addTearDown(container.dispose);

        final rolloverSub = container.listen(calendarRolloverCoordinatorProvider, (_, _) {});
        final dashSub = container.listen(dashboardControllerProvider, (_, _) {});
        final listSub = container.listen(expensesListControllerProvider, (_, _) {});
        addTearDown(rolloverSub.close);
        addTearDown(dashSub.close);
        addTearDown(listSub.close);

        await flushStreams();

        clock.advance(const Duration(minutes: 20));
        final rolledOver = container
            .read(calendarRolloverCoordinatorProvider.notifier)
            .checkDateRollover();
        await flushStreams();

        expect(rolledOver, isTrue);
        expect(container.read(calendarRolloverCoordinatorProvider), DateTime(2026, 10, 15));
        expect(
          container.read(dashboardControllerProvider).requireValue.referenceDate,
          DateTime(2026, 10, 15, 0, 10),
        );
        expect(
          container.read(expensesListControllerProvider).requireValue.now,
          DateTime(2026, 10, 15, 0, 10),
        );
      },
    );

    test(
      'same-month day rollover explicitly refreshes HomeWidgetSnapshot due date label',
      () async {
        clock = FakeClock(DateTime(2026, 10, 19, 23, 50));
        await store.close();
        store = AlNettoDataStore.inMemory(clock: clock);
        await seedFinancialData(initialNow: clock.now());

        final container = buildContainer();
        addTearDown(container.dispose);

        final subs = [
          container.listen(calendarRolloverCoordinatorProvider, (_, _) {}),
          container.listen(homeWidgetSyncCoordinatorProvider, (_, _) {}),
        ];
        addTearDown(() {
          for (final sub in subs) {
            sub.close();
          }
        });

        await flushStreams();
        final platformLocaleCode = PlatformDispatcher.instance.locale.languageCode == 'it'
            ? 'it'
            : 'en';
        final expectedL10n = lookupAppLocalizations(Locale(platformLocaleCode));
        expect(
          fakeHomeWidget.latestSnapshot?.nextExpenseDueDateFormatted,
          expectedL10n.dashboardDueDateTomorrow,
        );
        final updatesBefore = fakeHomeWidget.updateCount;

        // Cross midnight from Oct 19 to Oct 20 (due date of exp-1).
        clock.advance(const Duration(minutes: 20));
        final rolledOver = container
            .read(calendarRolloverCoordinatorProvider.notifier)
            .checkDateRollover();
        await flushStreams();

        expect(rolledOver, isTrue);
        expect(fakeHomeWidget.updateCount, greaterThan(updatesBefore));
        expect(
          fakeHomeWidget.latestSnapshot?.nextExpenseDueDateFormatted,
          expectedL10n.dashboardDueDateToday,
        );
      },
    );

    testWidgets('AppLifecycleState.resumed triggers automatic rollover after midnight', (
      tester,
    ) async {
      clock = FakeClock(DateTime(2026, 10, 31, 23, 55));
      await store.close();
      store = AlNettoDataStore.inMemory(clock: clock);
      await seedFinancialData(initialNow: clock.now());

      late WidgetRef capturedRef;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            clockProvider.overrideWithValue(clock),
            dataStoreProvider.overrideWithValue(store),
            homeWidgetServiceProvider.overrideWithValue(fakeHomeWidget),
            notificationServiceProvider.overrideWithValue(fakeNotifications),
          ],
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                ref
                  ..watch(calendarRolloverCoordinatorProvider)
                  ..watch(currentMonthlyIncomeProvider)
                  ..watch(dashboardControllerProvider);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      await tester.runAsync(flushStreams);
      await tester.pump();

      expect(capturedRef.read(calendarRolloverCoordinatorProvider), DateTime(2026, 10, 31));
      expect(
        capturedRef.read(currentMonthlyIncomeProvider).requireValue.effectiveIncome,
        const Money.fromCents(300000),
      );

      clock.advance(const Duration(minutes: 10));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();

      // Pausing must not trigger rollover.
      expect(capturedRef.read(calendarRolloverCoordinatorProvider), DateTime(2026, 10, 31));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.runAsync(flushStreams);
      await tester.pump();

      expect(capturedRef.read(calendarRolloverCoordinatorProvider), DateTime(2026, 11));
      expect(
        capturedRef.read(currentMonthlyIncomeProvider).requireValue.effectiveIncome,
        const Money.fromCents(250000),
      );
      expect(
        capturedRef.read(dashboardControllerProvider).requireValue.referenceDate,
        DateTime(2026, 11, 1, 0, 5),
      );

      // Unmount ProviderScope and flush Drift's zero-duration stream cleanup timers.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });
}
