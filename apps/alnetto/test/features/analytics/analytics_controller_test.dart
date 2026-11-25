import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/analytics/application/analytics_controller.dart';
import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AnalyticsState Unit Tests', () {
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

    test('exposes activeBreakdown and topCategory according to mode', () {
      final shareCasa = CategoryShare(
        category: catCasa,
        monthlyAmount: const Money.fromCents(50000),
        percentage: 0.8,
        expenseCount: 1,
      );
      final shareSvago = CategoryShare(
        category: catSvago,
        monthlyAmount: const Money.fromCents(12500),
        percentage: 0.2,
        expenseCount: 2,
      );

      final state = AnalyticsState(
        totalMonthly: const Money.fromCents(62500),
        totalYearly: const Money.fromCents(750000),
        primaryCategoryBreakdown: [shareCasa, shareSvago],
        tagExposureBreakdown: [shareCasa],
        mode: AnalyticsBreakdownMode.primaryOnly,
        now: DateTime(2026, 6, 15),
      );

      expect(state.hasExpenses, isTrue);
      expect(state.topCategory, equals(shareCasa));
      expect(state.activeBreakdown, equals([shareCasa, shareSvago]));

      final toggled = state.copyWith(mode: AnalyticsBreakdownMode.allTags);
      expect(toggled.activeBreakdown, equals([shareCasa]));
    });

    test('equality and hashCode support structural comparison', () {
      const share1 = CategoryShare(
        category: kFixtureCategoryHousing,
        monthlyAmount: Money.fromCents(50000),
        percentage: 1,
        expenseCount: 1,
      );
      const share2 = CategoryShare(
        category: kFixtureCategoryHousing,
        monthlyAmount: Money.fromCents(50000),
        percentage: 1,
        expenseCount: 1,
      );

      expect(share1, equals(share2));
      expect(share1.hashCode, equals(share2.hashCode));
      expect(share1.toString(), contains('Housing'));
    });
  });

  group('AnalyticsController Integration Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );
    final catMutuo = Category(
      id: const CategoryId.fromTrusted('cat-mutuo'),
      name: 'Mutuo',
      iconKey: 'account_balance',
      colorKey: 'blue',
    );
    final catSvago = Category(
      id: const CategoryId.fromTrusted('cat-svago'),
      name: 'Svago',
      iconKey: 'movie',
      colorKey: 'sky',
    );

    final expAffitto = Expense(
      id: const ExpenseId.fromTrusted('exp-affitto'),
      title: 'Affitto',
      amount: const Money.fromCents(60000),
      recurrence: Monthly(1),
      categoryIds: [catCasa.id],
      startDate: DateTime(2026),
    );

    final expPrestito = Expense(
      id: const ExpenseId.fromTrusted('exp-prestito'),
      title: 'Mutuo Prima Casa',
      amount: const Money.fromCents(40000),
      recurrence: Monthly(5),
      categoryIds: [catMutuo.id, catCasa.id],
      startDate: DateTime(2026),
    );

    final expPaused = Expense(
      id: const ExpenseId.fromTrusted('exp-paused'),
      title: 'Palestra Sospesa',
      amount: const Money.fromCents(5000),
      recurrence: Monthly(1),
      categoryIds: [catSvago.id],
      startDate: DateTime(2026),
      isPaused: true,
    );

    setUp(() async {
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      store = AlNettoDataStore.inMemory(clock: fakeClock);

      await store.categories.saveCategory(catCasa);
      await store.categories.saveCategory(catMutuo);
      await store.categories.saveCategory(catSvago);
    });

    tearDown(() async {
      await store.close();
    });

    ProviderContainer createContainer() {
      final container = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(fakeClock),
        ],
      );
      final sub = container.listen(analyticsControllerProvider, (_, _) {});
      addTearDown(sub.close);
      addTearDown(container.dispose);
      return container;
    }

    test('emits zero totals when no expenses are saved', () async {
      final container = createContainer();
      final state = await container.read(analyticsControllerProvider.future);

      expect(state.hasExpenses, isFalse);
      expect(state.totalMonthly, equals(const Money.fromCents(0)));
      expect(state.totalYearly, equals(const Money.fromCents(0)));
      expect(state.primaryCategoryBreakdown, isEmpty);
      expect(state.tagExposureBreakdown, isEmpty);
    });

    test(
      'calculates 100% primary partition and cross-tag exposures excluding paused expenses',
      () async {
        await store.expenses.saveExpense(expAffitto);
        await store.expenses.saveExpense(expPrestito);
        await store.expenses.saveExpense(expPaused);

        final container = createContainer();
        final state = await container.read(analyticsControllerProvider.future);

        expect(state.hasExpenses, isTrue);
        // Total monthly: 600.00 + 400.00 = 1000.00 (paused excluded)
        expect(state.totalMonthly, equals(const Money.fromCents(100000)));
        // Total yearly: 1000.00 * 12 = 12000.00
        expect(state.totalYearly, equals(const Money.fromCents(1200000)));

        // 1. Primary Category Partition
        expect(state.primaryCategoryBreakdown.length, equals(2));
        final primaryAffitto = state.primaryCategoryBreakdown.first;
        expect(primaryAffitto.category.id, equals(catCasa.id));
        expect(primaryAffitto.monthlyAmount, equals(const Money.fromCents(60000)));
        expect(primaryAffitto.percentage, closeTo(0.60, 0.001));
        expect(primaryAffitto.expenseCount, equals(1));

        final primaryPrestito = state.primaryCategoryBreakdown.last;
        expect(primaryPrestito.category.id, equals(catMutuo.id));
        expect(primaryPrestito.monthlyAmount, equals(const Money.fromCents(40000)));
        expect(primaryPrestito.percentage, closeTo(0.40, 0.001));
        expect(primaryPrestito.expenseCount, equals(1));

        // 2. All Tags Exposure
        // Casa is primary for Affitto (600) and secondary for Prestito (400) -> 1000.00 total exposure
        expect(state.tagExposureBreakdown.length, equals(2));
        final tagCasa = state.tagExposureBreakdown.first;
        expect(tagCasa.category.id, equals(catCasa.id));
        expect(tagCasa.monthlyAmount, equals(const Money.fromCents(100000)));
        expect(tagCasa.percentage, closeTo(1.0, 0.001));
        expect(tagCasa.expenseCount, equals(2));

        final tagMutuo = state.tagExposureBreakdown.last;
        expect(tagMutuo.category.id, equals(catMutuo.id));
        expect(tagMutuo.monthlyAmount, equals(const Money.fromCents(40000)));
        expect(tagMutuo.percentage, closeTo(0.40, 0.001));
        expect(tagMutuo.expenseCount, equals(1));
      },
    );

    test('toggles breakdown mode between primaryOnly and allTags', () async {
      await store.expenses.saveExpense(expAffitto);
      final container = createContainer();
      await container.read(analyticsControllerProvider.future);

      container.read(analyticsControllerProvider.notifier).setMode(AnalyticsBreakdownMode.allTags);

      final state = container.read(analyticsControllerProvider).asData!.value;
      expect(state.mode, equals(AnalyticsBreakdownMode.allTags));
    });

    test('selects and toggles selected category', () async {
      await store.expenses.saveExpense(expAffitto);
      final container = createContainer();
      await container.read(analyticsControllerProvider.future);

      // 1. Select catCasa
      container.read(analyticsControllerProvider.notifier).selectCategory(catCasa.id);
      var state = container.read(analyticsControllerProvider).asData!.value;
      expect(state.selectedCategoryId, equals(catCasa.id));
      expect(state.isCategorySelected, isTrue);
      expect(state.selectedCategoryShare?.category.id, equals(catCasa.id));

      // 2. Select same catCasa -> toggles to null
      container.read(analyticsControllerProvider.notifier).selectCategory(catCasa.id);
      state = container.read(analyticsControllerProvider).asData!.value;
      expect(state.selectedCategoryId, isNull);
      expect(state.isCategorySelected, isFalse);
      expect(state.selectedCategoryShare, isNull);
    });

    test('selects month index for 12-month cashflow timeline', () async {
      await store.expenses.saveExpense(expAffitto);
      final container = createContainer();
      final initialState = await container.read(analyticsControllerProvider.future);

      expect(initialState.cashflowProjection.length, equals(12));
      expect(initialState.selectedMonthIndex, equals(0));

      container.read(analyticsControllerProvider.notifier).selectMonth(4);

      final updatedState = container.read(analyticsControllerProvider).asData!.value;
      expect(updatedState.selectedMonthIndex, equals(4));
      expect(updatedState.selectedCashflowPoint, isNotNull);
    });

    test('consumes effective monthly income from IncomeRepository', () async {
      final container = createContainer();

      await store.incomes.setBaseIncome(const Money.fromCents(250000));
      await store.expenses.saveExpense(expAffitto);

      final state = await container.read(analyticsControllerProvider.future);

      expect(state.monthlyIncome, isNotNull);
      expect(state.monthlyIncome?.effectiveIncome, equals(const Money.fromCents(250000)));
      expect(state.effectiveIncome, equals(const Money.fromCents(250000)));
    });

    test('evaluates dynamic multi-month income across projections with overrides', () async {
      final container = createContainer();

      // Base income: 2,000 €
      await store.incomes.setBaseIncome(const Money.fromCents(200000));
      // Override for month + 2 (August 2026 if reference is June 2026): 3,500 € (e.g. bonus / premio)
      final ymAugust = YearMonth(2026, 8);
      await store.incomes.setOverride(
        MonthlyIncomeOverride(
          id: const IncomeOverrideId.fromTrusted('ovr_2026_08'),
          yearMonth: ymAugust,
          amount: const Money.fromCents(350000),
          createdAt: fakeClock.now(),
          updatedAt: fakeClock.now(),
          notes: 'Bonus estivo',
        ),
      );
      await store.expenses.saveExpense(expAffitto);

      final state = await container.read(analyticsControllerProvider.future);

      // Current month (June 2026) has base income 2,000 €
      expect(state.effectiveIncome, equals(const Money.fromCents(200000)));
      expect(state.incomeForMonth(YearMonth(2026, 6)), equals(const Money.fromCents(200000)));

      // August 2026 has override 3,500 €
      expect(state.incomeForMonth(ymAugust), equals(const Money.fromCents(350000)));
      expect(
        state.monthlyIncomeFor(ymAugust).effectiveIncome,
        equals(const Money.fromCents(350000)),
      );

      // Future month without override falls back to base income 2,000 €
      expect(state.incomeForMonth(YearMonth(2026, 9)), equals(const Money.fromCents(200000)));

      // Select month index 2 (June=0, July=1, August=2)
      container.read(analyticsControllerProvider.notifier).selectMonth(2);
      final updatedState = container.read(analyticsControllerProvider).asData!.value;
      expect(updatedState.selectedCashflowPoint?.month, equals(8));
      expect(updatedState.selectedMonthIncome, equals(const Money.fromCents(350000)));
    });

    test('maintains exact mid-month accrual parity between Dashboard, Analytics, and Cashflow baseline', () async {
      final now = fakeClock.now(); // 2026-06-15
      final pausedGym = Expense(
        id: const ExpenseId.fromTrusted('exp-gym-paused'),
        title: 'Palestra',
        amount: const Money.fromCents(5000),
        recurrence: Monthly(5),
        categoryIds: [catSvago.id],
        startDate: DateTime(2026),
      ).pauseAt(now, intervalId: ExpensePauseIntervalId('epi-gym'), createdAt: now);

      final terminatedStream = Expense(
        id: const ExpenseId.fromTrusted('exp-stream-ended'),
        title: 'Streaming',
        amount: const Money.fromCents(4000),
        recurrence: Monthly(5),
        categoryIds: [catSvago.id],
        startDate: DateTime(2026),
      ).terminateAt(now);

      final internetOld = Expense(
        id: const ExpenseId.fromTrusted('exp-net-old'),
        title: 'Fibra',
        amount: const Money.fromCents(3000),
        recurrence: Monthly(2),
        categoryIds: [catCasa.id],
        startDate: DateTime(2026),
      );
      final succession = ContractSuccession.execute(
        oldExpense: internetOld,
        effectiveDate: now,
        newAmount: const Money.fromCents(3500),
        newExpenseId: const ExpenseId.fromTrusted('exp-net-new'),
      );

      final upcoming = Expense(
        id: const ExpenseId.fromTrusted('exp-upcoming'),
        title: 'Club',
        amount: const Money.fromCents(2500),
        recurrence: Monthly(20),
        categoryIds: [catSvago.id],
        startDate: DateTime(2026, 6, 20),
      );

      for (final e in [
        expAffitto,
        pausedGym,
        terminatedStream,
        succession.retiredExpense,
        succession.newExpense,
        upcoming,
      ]) {
        await store.expenses.saveExpense(e);
      }

      final container = createContainer();
      final dashSub = container.listen(dashboardControllerProvider, (_, _) {});
      addTearDown(dashSub.close);

      final analyticsState = await container.read(analyticsControllerProvider.future);
      final dashboardState = await container.read(dashboardControllerProvider.future);

      // Active on Jun 15: Affitto (600) + New Fibra (35) = 635.00 EUR
      expect(dashboardState.accrualTotalExpenses, equals(const Money.fromCents(63500)));
      expect(analyticsState.totalMonthly, equals(dashboardState.accrualTotalExpenses));
      expect(
        analyticsState.cashflowProjection.first.normalizedBaseline,
        equals(dashboardState.accrualTotalExpenses),
      );
      // CashFlow retains Jun 1..5 debits (600 + 50 + 40 + 30) + upcoming Jun 20 (25) = 745.00 EUR
      expect(dashboardState.cashFlowTotalExpenses, equals(const Money.fromCents(74500)));
    });
  });
}
