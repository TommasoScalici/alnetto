import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto/features/engagement/domain/review_milestone.dart';
import 'package:alnetto/features/engagement/infrastructure/fake_in_app_review_service.dart';
import 'package:alnetto/features/engagement/infrastructure/in_app_review_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DashboardState', () {
    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );

    final expense = Expense(
      id: const ExpenseId.fromTrusted('exp-1'),
      title: 'Affitto',
      amount: const Money.fromCents(65000),
      recurrence: Monthly(5),
      categoryIds: [catCasa.id],
      startDate: DateTime(2026),
    );

    test('exposes unmodifiable collections and correct helper getters', () {
      final state = DashboardState(
        referenceDate: DateTime(2026, 6, 10),
        totalMonthlyExpenses: const Money.fromCents(65000),
        debitedThisMonth: const Money.fromCents(65000),
        remainingThisMonth: const Money.fromCents(0),
        upcomingExpenses: [expense],
        allExpenses: [expense],
        categoriesById: {catCasa.id: catCasa},
      );

      expect(state.referenceDate, equals(DateTime(2026, 6, 10)));
      expect(state.debitedThisMonth, equals(const Money.fromCents(65000)));
      expect(state.remainingThisMonth, equals(const Money.fromCents(0)));
      expect(state.hasIncome, isFalse);
      expect(state.hasExpenses, isTrue);
      expect(state.hasUpcomingExpenses, isTrue);
      expect(state.primaryCategoryOf(expense), equals(catCasa));

      expect(() => state.upcomingExpenses.add(expense), throwsUnsupportedError);
      expect(() => state.allExpenses.add(expense), throwsUnsupportedError);
      expect(() => state.categoriesById[catCasa.id] = catCasa, throwsUnsupportedError);
    });

    test('copyWith and value equality work correctly', () {
      final state1 = DashboardState(
        referenceDate: DateTime(2026, 6, 10),
        totalMonthlyExpenses: const Money.fromCents(65000),
        debitedThisMonth: const Money.fromCents(65000),
        remainingThisMonth: const Money.fromCents(0),
        upcomingExpenses: [expense],
        allExpenses: [expense],
        categoriesById: {catCasa.id: catCasa},
      );

      final state2 = state1.copyWith();
      expect(state1, equals(state2));
      expect(state1.hashCode, equals(state2.hashCode));

      final state3 = state1.copyWith(totalMonthlyExpenses: const Money.fromCents(70000));
      expect(state1, isNot(equals(state3)));
    });
  });

  group('DashboardController', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );

    final catUtenze = Category(
      id: const CategoryId.fromTrusted('cat-utenze'),
      name: 'Utenze',
      iconKey: 'bolt',
      colorKey: 'tertiary',
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 10));
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      await store.categories.saveCategory(catCasa);
      await store.categories.saveCategory(catUtenze);
    });

    tearDown(() async {
      await store.close();
    });

    ProviderContainer createContainer({InAppReviewService? reviewService}) {
      final container = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(fakeClock),
          if (reviewService != null) inAppReviewServiceProvider.overrideWithValue(reviewService),
        ],
      );
      final sub = container.listen(dashboardControllerProvider, (_, _) {});
      addTearDown(sub.close);
      addTearDown(container.dispose);
      return container;
    }

    test('initial state with no income and no expenses', () async {
      final container = createContainer();
      final state = await container.read(dashboardControllerProvider.future);

      expect(state.referenceDate, equals(fakeClock.now()));
      expect(state.debitedThisMonth, equals(const Money.fromCents(0)));
      expect(state.remainingThisMonth, equals(const Money.fromCents(0)));
      expect(state.hasIncome, isFalse);
      expect(state.totalMonthlyExpenses, equals(const Money.fromCents(0)));
      expect(state.safeToSpendStatus, isNull);
      expect(state.upcomingExpenses, isEmpty);
      expect(state.allExpenses, isEmpty);
      expect(state.categoriesById.length, equals(2));
    });

    test(
      'calculates debitedThisMonth and remainingThisMonth split based on clock referenceDate',
      () async {
        // Reference date: 2026-06-10
        // Already debited this month (due day 5): 100.00 EUR
        final expPast = Expense(
          id: const ExpenseId.fromTrusted('exp-past'),
          title: 'Palestra',
          amount: const Money.fromCents(10000),
          recurrence: Monthly(5),
          categoryIds: [catCasa.id],
          startDate: DateTime(2026),
        );
        // Pending debit this month (due day 20): 250.00 EUR
        final expFuture = Expense(
          id: const ExpenseId.fromTrusted('exp-future'),
          title: 'Assicurazione',
          amount: const Money.fromCents(25000),
          recurrence: Monthly(20),
          categoryIds: [catCasa.id],
          startDate: DateTime(2026),
        );

        await store.expenses.saveExpense(expPast);
        await store.expenses.saveExpense(expFuture);

        final container = createContainer();
        final state = await container.read(dashboardControllerProvider.future);

        expect(state.totalMonthlyExpenses, equals(const Money.fromCents(35000)));
        expect(state.debitedThisMonth, equals(const Money.fromCents(10000)));
        expect(state.remainingThisMonth, equals(const Money.fromCents(25000)));
      },
    );

    test('computes ComfortableMargin status and normalized monthly equivalent correctly', () async {
      // Set base income of 1000.00 EUR
      await store.incomes.setBaseIncome(const Money.fromCents(100000));

      // Add monthly expense 500.00 EUR (due day 15)
      final expMonthly = Expense(
        id: const ExpenseId.fromTrusted('exp-monthly'),
        title: 'Affitto',
        amount: const Money.fromCents(50000),
        recurrence: Monthly(15),
        categoryIds: [catCasa.id],
        startDate: DateTime(2026),
      );
      await store.expenses.saveExpense(expMonthly);

      final container = createContainer();
      final state = await container.read(dashboardControllerProvider.future);

      expect(state.hasIncome, isTrue);
      expect(state.totalMonthlyExpenses, equals(const Money.fromCents(50000)));
      expect(state.safeToSpendStatus, isA<ComfortableMargin>());
      expect(state.upcomingExpenses.length, equals(1));
      expect(state.upcomingExpenses.first.id, equals(expMonthly.id));
    });

    test('computes ConstrainedMargin status when expenses hit 85% warning threshold', () async {
      await store.incomes.setBaseIncome(const Money.fromCents(100000));

      // Add expense of 850.00 EUR
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-near'),
          title: 'Grande Rata',
          amount: const Money.fromCents(85000),
          recurrence: Monthly(20),
          categoryIds: [catCasa.id],
          startDate: DateTime(2026),
        ),
      );

      final container = createContainer();
      final state = await container.read(dashboardControllerProvider.future);
      expect(state.safeToSpendStatus, isA<ConstrainedMargin>());
    });

    test('computes Deficit status when expenses exceed income', () async {
      await store.incomes.setBaseIncome(const Money.fromCents(100000));

      // Add expense of 1200.00 EUR
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-over'),
          title: 'Spesa Eccessiva',
          amount: const Money.fromCents(120000),
          recurrence: Monthly(20),
          categoryIds: [catCasa.id],
          startDate: DateTime(2026),
        ),
      );

      final container = createContainer();
      final state = await container.read(dashboardControllerProvider.future);
      expect(state.safeToSpendStatus, isA<Deficit>());
    });

    test('sorts upcoming expenses ascending by next due date', () async {
      final exp1 = Expense(
        id: const ExpenseId.fromTrusted('exp-12'),
        title: 'Luce',
        amount: const Money.fromCents(5000),
        recurrence: Monthly(12),
        categoryIds: [catUtenze.id],
        startDate: DateTime(2026),
      );
      final exp2 = Expense(
        id: const ExpenseId.fromTrusted('exp-25'),
        title: 'Gas',
        amount: const Money.fromCents(4000),
        recurrence: Monthly(25),
        categoryIds: [catUtenze.id],
        startDate: DateTime(2026),
      );
      final exp3 = Expense(
        id: const ExpenseId.fromTrusted('exp-05'),
        title: 'Internet',
        amount: const Money.fromCents(3000),
        recurrence: Monthly(5),
        categoryIds: [catUtenze.id],
        startDate: DateTime(2026),
      );
      await store.expenses.saveExpense(exp1);
      await store.expenses.saveExpense(exp2);
      await store.expenses.saveExpense(exp3);

      final container = createContainer();
      var state = await container.read(dashboardControllerProvider.future);
      expect(state.upcomingWindowDays, equals(UserProfile.defaultUpcomingWindowDays));
      expect(state.upcomingExpenses.map((e) => e.id.value).toList(), equals(['exp-12']));
      expect(state.activeExpenseCount, equals(3));
      expect(state.nextScheduledExpense?.id, equals(exp1.id));

      await container.read(dashboardControllerProvider.notifier).setUpcomingWindowDays(30);
      await Future<void>.delayed(Duration.zero);
      state = container.read(dashboardControllerProvider).requireValue;
      expect(state.upcomingWindowDays, equals(30));
      expect(
        state.upcomingExpenses.map((e) => e.id.value).toList(),
        equals(['exp-12', 'exp-25', 'exp-05']),
      );
      expect(state.upcomingTotalAmount, equals(const Money.fromCents(12000)));
    });

    test('ignores paused and expired expenses in totalMonthlyExpenses calculation', () async {
      // Active expense: 100 EUR monthly
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-active'),
          title: 'Attivo',
          amount: const Money.fromCents(10000),
          recurrence: Monthly(15),
          categoryIds: [catCasa.id],
          startDate: DateTime(2026),
        ),
      );

      // Paused expense: 200 EUR monthly
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-paused'),
          title: 'In pausa',
          amount: const Money.fromCents(20000),
          recurrence: Monthly(15),
          categoryIds: [catCasa.id],
          startDate: DateTime(2026),
          isPaused: true,
        ),
      );

      // Expired expense (ended in May 2026): 300 EUR monthly
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-expired'),
          title: 'Scaduto',
          amount: const Money.fromCents(30000),
          recurrence: Monthly(15),
          categoryIds: [catCasa.id],
          startDate: DateTime(2026),
          endDate: DateTime(2026, 5, 31),
        ),
      );

      final container = createContainer();
      final state = await container.read(dashboardControllerProvider.future);
      expect(state.totalMonthlyExpenses, equals(const Money.fromCents(10000)));
      expect(state.allExpenses.length, equals(3));
      expect(state.upcomingExpenses.length, equals(1));
    });

    test('togglePauseExpense, deleteExpense actions mutate repository', () async {
      final container = createContainer();
      final controller = container.read(dashboardControllerProvider.notifier);

      // 1. togglePauseExpense
      final exp = Expense(
        id: const ExpenseId.fromTrusted('exp-toggle'),
        title: 'Da pausare',
        amount: const Money.fromCents(5000),
        recurrence: Monthly(15),
        categoryIds: [catCasa.id],
        startDate: DateTime(2026),
      );
      await store.expenses.saveExpense(exp);

      await controller.togglePauseExpense(exp.id);
      var fetched = await store.expenses.getExpenseById(exp.id);
      expect(fetched?.isPaused, isTrue);

      await controller.togglePauseExpense(exp.id);
      fetched = await store.expenses.getExpenseById(exp.id);
      expect(fetched?.isPaused, isFalse);

      // 2. deleteExpense
      await controller.deleteExpense(exp.id);
      fetched = await store.expenses.getExpenseById(exp.id);
      expect(fetched, isNull);
    });

    test('evaluates safeToSpendMonthClose at end of month with comfortable margin', () async {
      fakeClock.advance(const Duration(days: 16)); // Move from June 10 to June 26
      await store.incomes.setBaseIncome(const Money.fromCents(200000));
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-fixed'),
          title: 'Internet Fibra',
          amount: const Money.fromCents(3000),
          recurrence: Monthly(1),
          categoryIds: [catCasa.id],
          startDate: DateTime(2026),
        ),
      );

      final fakeReview = FakeInAppReviewService(clock: fakeClock);
      final container = createContainer(reviewService: fakeReview);
      final state = await container.read(dashboardControllerProvider.future);

      expect(state.accrualSafeToSpendStatus, isA<ComfortableMargin>());
      expect(fakeReview.requestedMilestones, contains(ReviewMilestone.safeToSpendMonthClose));
    });

    test('evaluates dashboardValueExperienced mid-month with >= 3 active expenses', () async {
      await store.incomes.setBaseIncome(const Money.fromCents(200000));
      for (var i = 1; i <= 3; i++) {
        await store.expenses.saveExpense(
          Expense(
            id: ExpenseId('exp-dash-$i'),
            title: 'Bill $i',
            amount: const Money.fromCents(5000),
            recurrence: Monthly(i),
            categoryIds: [catCasa.id],
            startDate: DateTime(2026),
          ),
        );
      }

      final fakeReview = FakeInAppReviewService(clock: fakeClock);
      final container = createContainer(reviewService: fakeReview);
      final state = await container.read(dashboardControllerProvider.future);

      expect(state.accrualSafeToSpendStatus, isA<ComfortableMargin>());
      expect(fakeReview.requestedMilestones, contains(ReviewMilestone.dashboardValueExperienced));
    });
  });
}
