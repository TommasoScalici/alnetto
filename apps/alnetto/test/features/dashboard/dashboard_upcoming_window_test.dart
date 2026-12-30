import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_insight_banner.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_upcoming_list.dart';
import 'package:alnetto/features/settings/presentation/screens/settings_screen.dart';
import 'package:alnetto/features/settings/presentation/widgets/settings_dashboard_window_card.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  final catCasa = Category(
    id: const CategoryId.fromTrusted('cat-casa'),
    name: 'Casa',
    iconKey: 'home',
    colorKey: 'emerald',
  );

  final now = DateTime(2026, 6, 10);

  group('Dashboard upcoming window & SettingsDashboardWindowCard', () {
    testWidgets('renders quick window chips, header total, and triggers onWindowChanged', (
      tester,
    ) async {
      final exp1 = Expense(
        id: const ExpenseId.fromTrusted('exp-1'),
        title: 'Affitto',
        amount: const Money.fromCents(65000),
        recurrence: Monthly(15),
        categoryIds: [catCasa.id],
        startDate: DateTime(2026),
      );
      final exp2 = Expense(
        id: const ExpenseId.fromTrusted('exp-2'),
        title: 'Luce',
        amount: const Money.fromCents(4500),
        recurrence: Monthly(12),
        categoryIds: [catCasa.id],
        startDate: DateTime(2026),
      );

      int? selectedDays;

      await tester.pumpAlNetto(
        child: DashboardUpcomingList(
          upcomingExpenses: [exp1, exp2],
          categoriesById: {catCasa.id: catCasa},
          referenceDate: now,
          hasExpenses: true,
          upcomingTotalAmount: const Money.fromCents(69500),
          onWindowChanged: (days) => selectedDays = days,
        ),
      );

      expect(find.textContaining('2 · '), findsOneWidget);
      expect(find.textContaining('695,00'), findsOneWidget);
      expect(find.byKey(const Key('dashboard_window_chip_3')), findsOneWidget);
      expect(find.byKey(const Key('dashboard_window_chip_7')), findsOneWidget);
      expect(find.byKey(const Key('dashboard_window_chip_14')), findsOneWidget);
      expect(find.byKey(const Key('dashboard_window_chip_30')), findsOneWidget);

      await tester.tap(find.byKey(const Key('dashboard_window_chip_14')));
      expect(selectedDays, equals(14));
    });

    testWidgets('shows smart empty state with next scheduled expense beyond window', (
      tester,
    ) async {
      final futureExpense = Expense(
        id: const ExpenseId.fromTrusted('exp-future'),
        title: 'Netflix',
        amount: const Money.fromCents(1799),
        recurrence: Monthly(25),
        categoryIds: [catCasa.id],
        startDate: DateTime(2026),
      );

      await tester.pumpAlNetto(
        child: DashboardUpcomingList(
          upcomingExpenses: const [],
          categoriesById: {catCasa.id: catCasa},
          referenceDate: now,
          hasExpenses: true,
          nextScheduledExpense: futureExpense,
          nextScheduledDueDate: DateTime(2026, 6, 25),
          onWindowChanged: (_) {},
          onViewAllPressed: () {},
        ),
      );

      expect(find.text('Nessuna scadenza nei prossimi 7 giorni'), findsOneWidget);
      expect(find.textContaining('Prossimo addebito: Netflix'), findsOneWidget);
    });

    testWidgets(
      'DashboardInsightBanner uses nextScheduledExpense even when upcoming list is empty',
      (tester) async {
        final futureExpense = Expense(
          id: const ExpenseId.fromTrusted('exp-future'),
          title: 'Spotify',
          amount: const Money.fromCents(1099),
          recurrence: Monthly(25),
          categoryIds: [catCasa.id],
          startDate: DateTime(2026),
        );

        await tester.pumpAlNetto(
          child: DashboardInsightBanner(
            upcomingExpenses: const [],
            referenceDate: now,
            hasExpenses: true,
            nextScheduledExpense: futureExpense,
            nextScheduledDueDate: DateTime(2026, 6, 25),
          ),
        );

        expect(find.text('Nessuna spesa nei prossimi 15 giorni'), findsOneWidget);
        expect(find.textContaining('Spotify'), findsOneWidget);
      },
    );

    testWidgets(
      'SettingsDashboardWindowCard persists upcomingWindowDays to UserProfileRepository',
      (tester) async {
        final fakeClock = FakeClock(now);
        final store = AlNettoDataStore.inMemory(clock: fakeClock);
        addTearDown(store.close);
        await store.userProfiles.saveProfile(
          UserProfile.guest(id: const UserProfileId('guest'), now: now),
        );

        await tester.pumpAlNetto(
          store: store,
          clock: fakeClock,
          overrides: [
            currentProfileProvider.overrideWith((ref) => store.userProfiles.watchProfile()),
          ],
          child: const SettingsScreen(),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SettingsDashboardWindowCard), findsOneWidget);

        final chip30 = find.byKey(const Key('settings_dashboard_window_chip_30'));
        await tester.ensureVisible(chip30);
        await tester.tap(chip30);
        await tester.pumpAndSettle();

        final updatedProfile = await store.userProfiles.getProfile();
        expect(updatedProfile?.upcomingWindowDays, equals(30));
      },
    );
  });
}
