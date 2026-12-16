import 'package:alnetto/app/router/not_found_screen.dart';
import 'package:alnetto/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:alnetto/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_detail_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:alnetto/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/categories_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/settings_screen.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_alnetto.dart';

Future<AlNettoDataStore> _seedAccessibilityStore(Clock clock) async {
  final store = AlNettoDataStore.inMemory(clock: clock);
  const housingId = CategoryId.fromTrusted('cat-a11y-housing');
  const utilitiesId = CategoryId.fromTrusted('cat-a11y-utilities');
  await store.categories.saveCategory(
    Category(id: housingId, name: 'Affitto', iconKey: 'home', colorKey: 'primary'),
  );
  await store.categories.saveCategory(
    Category(id: utilitiesId, name: 'Luce', iconKey: 'bolt', colorKey: 'amber'),
  );
  final now = clock.now();

  await store.userProfiles.saveProfile(
    UserProfile(
      id: UserProfileId.fromTrusted('user-a11y'),
      isGuest: true,
      tier: SubscriptionTier.free,
      themeMode: ProfileThemeMode.system,
      cloudSyncEnabled: false,
      createdAt: now,
      updatedAt: now,
      analyticsConsent: false,
      crashlyticsConsent: false,
    ),
  );

  await store.incomes.setBaseIncome(const Money.fromCents(280000));

  await store.expenses.saveExpense(
    Expense(
      id: const ExpenseId.fromTrusted('exp-a11y-1'),
      title: 'Home Rent',
      amount: const Money.fromCents(75000),
      recurrence: Monthly(1),
      categoryIds: const [housingId],
      startDate: DateTime(2026),
      notes: 'Monthly lease payment',
    ),
  );

  await store.expenses.saveExpense(
    Expense(
      id: const ExpenseId.fromTrusted('exp-a11y-2'),
      title: 'Electricity Bill',
      amount: const Money.fromCents(9500),
      recurrence: EveryNMonths(intervalMonths: 2, dayOfMonth: 15),
      categoryIds: const [utilitiesId],
      startDate: DateTime(2026, 2, 15),
      isVariableAmount: true,
    ),
  );

  return store;
}

void main() {
  final fixedClock = FakeClock(DateTime(2026, 6, 10));

  Future<void> verifyScreenA11y(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final store = await _seedAccessibilityStore(fixedClock);
    addTearDown(store.close);

    await tester.pumpAlNetto(store: store, clock: fixedClock, child: screen);
    await tester.expectMeetsAccessibilityGuidelines();
  }

  group('All Screens Accessibility Guidelines (WCAG 2.1 AA)', () {
    testWidgets(
      'WelcomeScreen meets Android a11y guidelines',
      (tester) => verifyScreenA11y(tester, const WelcomeScreen()),
    );

    testWidgets(
      'DashboardScreen meets Android a11y guidelines',
      (tester) => verifyScreenA11y(tester, const DashboardScreen()),
    );

    testWidgets(
      'ExpensesScreen meets Android a11y guidelines',
      (tester) => verifyScreenA11y(tester, const ExpensesScreen()),
    );

    testWidgets(
      'ExpenseDetailScreen meets Android a11y guidelines',
      (tester) => verifyScreenA11y(tester, const ExpenseDetailScreen(expenseId: 'exp-a11y-1')),
    );

    testWidgets(
      'ExpenseFormScreen meets Android a11y guidelines',
      (tester) => verifyScreenA11y(tester, const ExpenseFormScreen()),
    );

    testWidgets(
      'AnalyticsScreen meets Android a11y guidelines',
      (tester) => verifyScreenA11y(tester, const AnalyticsScreen()),
    );

    testWidgets(
      'SettingsScreen meets Android a11y guidelines',
      (tester) => verifyScreenA11y(tester, const SettingsScreen()),
    );

    testWidgets(
      'CategoriesScreen meets Android a11y guidelines',
      (tester) => verifyScreenA11y(tester, const CategoriesScreen()),
    );

    testWidgets(
      'NotFoundScreen meets Android a11y guidelines',
      (tester) => verifyScreenA11y(tester, const NotFoundScreen()),
    );
  });
}
