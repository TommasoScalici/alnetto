import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/home_widget/application/home_widget_sync_coordinator.dart';
import 'package:alnetto/features/home_widget/data/fake_home_widget_service.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  group('HomeWidgetSyncCoordinator dual-snapshot', () {
    late AlNettoDataStore store;
    late FakeClock clock;
    late FakeHomeWidgetService fakeHomeWidget;
    late FakeNotificationService fakeNotifications;

    const catId = CategoryId.fromTrusted('cat-insurance');

    setUp(() async {
      await initializeDateFormatting('it');
      await initializeDateFormatting('en');
      clock = FakeClock(DateTime(2026, 10, 15, 10));
      store = AlNettoDataStore.inMemory(clock: clock);
      fakeHomeWidget = FakeHomeWidgetService();
      fakeNotifications = FakeNotificationService();

      await ensureDefaultCategoriesSeeded(store.categories);
      final seeded = await ensureDefaultProfileSeeded(store.userProfiles, clock: clock);
      await store.userProfiles.saveProfile(
        seeded.withTelemetryConsent(analyticsConsent: false, crashlyticsConsent: false),
      );
      await store.incomes.setBaseIncome(const Money.fromCents(200000)); // 2,000.00 EUR
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-yearly-auto'),
          title: 'Assicurazione Auto',
          amount: const Money.fromCents(60000), // 600.00 EUR/year -> 50.00 EUR/month accrual
          recurrence: Yearly(month: 10, dayOfMonth: 20),
          categoryIds: const [catId],
          startDate: DateTime(2026),
        ),
      );
    });

    tearDown(() async {
      fakeHomeWidget.dispose();
      await store.close();
    });

    test('publishes distinct accrual and cashFlow metrics in October and November', () async {
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          homeWidgetServiceProvider.overrideWithValue(fakeHomeWidget),
          notificationServiceProvider.overrideWithValue(fakeNotifications),
        ],
      );
      addTearDown(container.dispose);

      final coordinator = container.read(homeWidgetSyncCoordinatorProvider.notifier);
      await coordinator.syncHomeWidget(localeOverride: 'it');

      final octData = fakeHomeWidget.latestSnapshot!.toWidgetData();
      expect(
        octData['total_expenses'],
        CurrencyFormatter.format(const Money.fromCents(5000), locale: 'it'),
      );
      expect(
        octData['cash_flow_total_expenses'],
        CurrencyFormatter.format(const Money.fromCents(60000), locale: 'it'),
      );
      expect(octData['spent_percentage'], 3);
      expect(octData['cash_flow_spent_percentage'], 30);

      // Advance into November: accrual remains 50.00 EUR, cash flow drops to 0.00 EUR.
      clock.advance(const Duration(days: 20));
      await coordinator.syncHomeWidget(localeOverride: 'en');

      final novData = fakeHomeWidget.latestSnapshot!.toWidgetData();
      expect(
        novData['total_expenses'],
        CurrencyFormatter.format(const Money.fromCents(5000), locale: 'en'),
      );
      expect(
        novData['cash_flow_total_expenses'],
        CurrencyFormatter.format(const Money.zero(), locale: 'en'),
      );
      expect(novData['cash_flow_spent_percentage'], 0);
      expect(novData['mode_accrual_short_label'], 'Avg');
      expect(novData['mode_cash_flow_short_label'], 'Cash');
      expect(novData['mode_accrual_label'], 'Amortized');
      expect(novData['mode_cash_flow_label'], 'Monthly cash');
      expect(novData['expenses_prefix'], 'Expenses');
      expect(novData['next_due_label'], 'Next due');
      expect(novData['no_upcoming_expense_label'], 'No upcoming expense');
    });
  });
}
