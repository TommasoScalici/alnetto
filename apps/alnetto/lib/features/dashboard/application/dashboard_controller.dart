import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/application/active_dashboard_display_mode.dart';
import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dashboard_controller.g.dart';

/// Controller providing reactive state and actions for the Dashboard screen.
@riverpod
class DashboardController extends _$DashboardController {
  DateTime? _selectedDate;
  DashboardDisplayMode _displayMode = DashboardDisplayMode.accrual;
  Budget? _latestBudget;
  MonthlyIncome? _latestIncome;
  List<Expense> _latestExpenses = const [];
  List<Category> _latestCategories = const [];
  bool _hasBudget = false;
  bool _hasIncome = false;
  bool _hasExpenses = false;
  bool _hasCategories = false;
  StreamController<DashboardState>? _controller;
  StreamSubscription<MonthlyIncome>? _subIncome;

  @override
  Stream<DashboardState> build() {
    final budgetRepo = ref.watch(budgetRepositoryProvider);
    final incomeRepo = ref.watch(incomeRepositoryProvider);
    final expenseRepo = ref.watch(expenseRepositoryProvider);
    final categoryRepo = ref.watch(categoryRepositoryProvider);
    final clock = ref.watch(clockProvider);
    final now = clock.now();

    _displayMode = ref.read(activeDashboardDisplayModeProvider);
    ref.listen<DashboardDisplayMode>(activeDashboardDisplayModeProvider, (previous, next) {
      if (_displayMode != next) {
        _displayMode = next;
        _emitIfReady(clock);
      }
    });

    _controller = StreamController<DashboardState>();
    ref.onDispose(() => _controller?.close());

    _subscribeToIncome(incomeRepo, _effectiveYearMonth(now), clock);

    final subBudget = budgetRepo.watchCurrentBudget().listen((b) {
      _latestBudget = b;
      _hasBudget = true;
      _emitIfReady(clock);
    }, onError: _controller?.addError);

    final subExpenses = expenseRepo.watchExpenses().listen((e) {
      _latestExpenses = e;
      _hasExpenses = true;
      _emitIfReady(clock);
    }, onError: _controller?.addError);

    final subCategories = categoryRepo.watchCategories().listen((c) {
      _latestCategories = c;
      _hasCategories = true;
      _emitIfReady(clock);
    }, onError: _controller?.addError);

    ref.onDispose(() {
      unawaited(_subIncome?.cancel());
      unawaited(subBudget.cancel());
      unawaited(subExpenses.cancel());
      unawaited(subCategories.cancel());
    });

    return _controller!.stream;
  }

  YearMonth _effectiveYearMonth(DateTime now) {
    final effective = _effectiveDate(now);
    return YearMonth(effective.year, effective.month);
  }

  void _subscribeToIncome(IncomeRepository repo, YearMonth ym, Clock clock) {
    unawaited(_subIncome?.cancel());
    _subIncome = repo.watchMonthlyIncome(ym).listen((income) {
      _latestIncome = income;
      _hasIncome = true;
      _emitIfReady(clock);
    }, onError: _controller?.addError);
  }

  void _emitIfReady(Clock clock) {
    if (_hasBudget &&
        _hasIncome &&
        _hasExpenses &&
        _hasCategories &&
        _controller != null &&
        !_controller!.isClosed) {
      _controller!.add(
        _computeState(
          budget: _latestBudget,
          income: _latestIncome,
          expenses: _latestExpenses,
          categories: _latestCategories,
          now: clock.now(),
        ),
      );
    }
  }

  DateTime _effectiveDate(DateTime now) => _selectedDate ?? now;

  /// Navigates view to the preceding month.
  void previousMonth() {
    final clock = ref.read(clockProvider);
    final now = clock.now();
    final prev = CalendarUtils.addMonths(_effectiveDate(now), -1);
    if (prev.year == now.year && prev.month == now.month) {
      _selectedDate = null;
    } else {
      _selectedDate = DateTime(prev.year, prev.month);
    }
    _subscribeToIncome(ref.read(incomeRepositoryProvider), _effectiveYearMonth(now), clock);
    _emitIfReady(clock);
  }

  /// Navigates view to the succeeding month.
  void nextMonth() {
    final clock = ref.read(clockProvider);
    final now = clock.now();
    final next = CalendarUtils.addMonths(_effectiveDate(now), 1);
    if (next.year == now.year && next.month == now.month) {
      _selectedDate = null;
    } else {
      _selectedDate = DateTime(next.year, next.month);
    }
    _subscribeToIncome(ref.read(incomeRepositoryProvider), _effectiveYearMonth(now), clock);
    _emitIfReady(clock);
  }

  /// Resets month navigation to the real-time calendar month.
  void resetToCurrentMonth() {
    _selectedDate = null;
    final clock = ref.read(clockProvider);
    _subscribeToIncome(ref.read(incomeRepositoryProvider), _effectiveYearMonth(clock.now()), clock);
    _emitIfReady(clock);
  }

  /// Sets the calculation and display mode for the dashboard (accrual vs cashFlow).
  void setDisplayMode(DashboardDisplayMode mode) {
    unawaited(ref.read(activeDashboardDisplayModeProvider.notifier).setMode(mode));
  }

  /// Computes [DashboardState] deterministically from domain entity snapshots.
  DashboardState _computeState({
    required Budget? budget,
    required MonthlyIncome? income,
    required List<Expense> expenses,
    required List<Category> categories,
    required DateTime now,
  }) {
    final isCurrent =
        _selectedDate == null ||
        (_selectedDate!.year == now.year && _selectedDate!.month == now.month);

    final DateTime evalDate;
    if (isCurrent) {
      evalDate = now;
    } else {
      final selected = _selectedDate!;
      if (selected.isBefore(DateTime(now.year, now.month))) {
        final lastDay = CalendarUtils.daysInMonth(selected.year, selected.month);
        evalDate = DateTime(selected.year, selected.month, lastDay, 23, 59, 59);
      } else {
        evalDate = DateTime(selected.year, selected.month);
      }
    }

    final currency =
        income?.effectiveIncome.currency ?? budget?.monthlyLimit.currency ?? Currency.eur;

    // Filter active expenses: not paused, already started, not expired
    final activeExpenses = [
      for (final e in expenses)
        if (e.isActiveAt(evalDate)) e,
    ];

    // 1. Accrual mode (Spalmato / Media)
    final accrualTotal = activeExpenses.totalMonthlyEquivalent(currency: currency);
    final accrualDebited = activeExpenses.debitedThisMonthAt(evalDate, currency: currency);
    final accrualRemaining = activeExpenses.remainingThisMonthAt(evalDate, currency: currency);

    SafeToSpendStatus? accrualSafeToSpendStatus;
    if (income != null && income.hasIncome) {
      accrualSafeToSpendStatus = SafeToSpendStatus.calculate(
        totalExpenses: accrualTotal,
        effectiveIncome: income.effectiveIncome,
      );
    } else if (budget != null) {
      accrualSafeToSpendStatus = SafeToSpendStatus.calculate(
        totalExpenses: accrualTotal,
        effectiveIncome: budget.monthlyLimit,
      );
    }

    // 2. Cash flow mode (Cassa Mese / Esborso effettivo)
    final cashFlowTotal = activeExpenses.totalCashOutflowInMonth(
      evalDate.year,
      evalDate.month,
      currency: currency,
    );
    final cashFlowDebited = activeExpenses.cashDebitedThisMonthAt(evalDate, currency: currency);
    final cashFlowRemaining = activeExpenses.cashRemainingThisMonthAt(evalDate, currency: currency);

    SafeToSpendStatus? cashFlowSafeToSpendStatus;
    if (income != null && income.hasIncome) {
      cashFlowSafeToSpendStatus = SafeToSpendStatus.calculate(
        totalExpenses: cashFlowTotal,
        effectiveIncome: income.effectiveIncome,
      );
    } else if (budget != null) {
      cashFlowSafeToSpendStatus = SafeToSpendStatus.calculate(
        totalExpenses: cashFlowTotal,
        effectiveIncome: budget.monthlyLimit,
      );
    }

    // Calculate legacy BudgetStatus based on active displayMode total
    final activeTotal = _displayMode.isAccrual ? accrualTotal : cashFlowTotal;
    BudgetStatus? budgetStatus;
    final benchmark = income?.hasIncome == true ? income!.effectiveIncome : budget?.monthlyLimit;
    if (benchmark != null) {
      budgetStatus = BudgetStatus.calculate(totalExpenses: activeTotal, budgetLimit: benchmark);
    }

    // Sort upcoming expenses by their next due date
    final candidateExpenses = [
      for (final e in expenses)
        if (!e.isPaused && !e.isEndedAt(evalDate))
          (expense: e, nextDueDate: e.nextDueDate(from: evalDate, includeToday: true)),
    ];

    final sortedCandidates = [
      for (final item in candidateExpenses)
        if (item.nextDueDate != null) item,
    ]..sort((a, b) => a.nextDueDate!.compareTo(b.nextDueDate!));

    final upcomingExpenses = [for (final item in sortedCandidates) item.expense];

    // Map categories by ID
    final categoriesById = {for (final c in categories) c.id: c};

    return DashboardState(
      referenceDate: evalDate,
      displayMode: _displayMode,
      isCurrentMonth: isCurrent,
      monthlyIncome: income,
      activeBudget: budget,
      accrualTotalExpenses: accrualTotal,
      accrualDebitedThisMonth: accrualDebited,
      accrualRemainingThisMonth: accrualRemaining,
      accrualSafeToSpendStatus: accrualSafeToSpendStatus,
      cashFlowTotalExpenses: cashFlowTotal,
      cashFlowDebitedThisMonth: cashFlowDebited,
      cashFlowRemainingThisMonth: cashFlowRemaining,
      cashFlowSafeToSpendStatus: cashFlowSafeToSpendStatus,
      budgetStatus: budgetStatus,
      upcomingExpenses: upcomingExpenses,
      allExpenses: expenses,
      categoriesById: categoriesById,
    );
  }

  /// Sets or updates the persistent base monthly salary in user settings.
  Future<void> setBaseIncome(Money? income) async {
    final incomeRepo = ref.read(incomeRepositoryProvider);
    await incomeRepo.setBaseIncome(income);
  }

  /// Sets a one-time quick income override for the currently viewed calendar month.
  Future<void> setIncomeOverride(Money amount, {String? notes}) async {
    final clock = ref.read(clockProvider);
    final now = clock.now();
    final ym = _effectiveYearMonth(now);
    final incomeRepo = ref.read(incomeRepositoryProvider);

    final existing = await incomeRepo.getOverride(ym);
    final override = MonthlyIncomeOverride(
      id: existing?.id ?? IncomeOverrideId('ovr-${now.microsecondsSinceEpoch}'),
      yearMonth: ym,
      amount: amount,
      notes: notes,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    await incomeRepo.setOverride(override);
  }

  /// Removes the income override for the currently viewed calendar month,
  /// reverting to the user's base monthly salary.
  Future<void> deleteIncomeOverride() async {
    final clock = ref.read(clockProvider);
    final ym = _effectiveYearMonth(clock.now());
    final incomeRepo = ref.read(incomeRepositoryProvider);
    await incomeRepo.deleteOverride(ym);
  }

  /// Sets or updates the active monthly budget limit (legacy bridge).
  Future<void> setBudget(Money monthlyLimit) async {
    final clock = ref.read(clockProvider);
    final now = clock.now();
    final budgetRepo = ref.read(budgetRepositoryProvider);

    final current = await budgetRepo.getCurrentBudget();
    final newBudget = Budget(
      id: current?.id ?? BudgetId('bgt-${now.microsecondsSinceEpoch}'),
      monthlyLimit: monthlyLimit,
      effectiveFrom: current?.effectiveFrom ?? now,
    );

    await budgetRepo.setBudget(newBudget);
    // Also sync base income
    await setBaseIncome(monthlyLimit);
  }

  /// Clears or deletes the active budget.
  Future<void> clearBudget() async {
    final budgetRepo = ref.read(budgetRepositoryProvider);
    final current = await budgetRepo.getCurrentBudget();
    if (current != null) {
      await budgetRepo.deleteBudget(current.id);
    }
  }

  /// Toggles the paused status of an expense.
  Future<void> togglePauseExpense(ExpenseId id) async {
    final expenseRepo = ref.read(expenseRepositoryProvider);
    final expense = await expenseRepo.getExpenseById(id);
    if (expense != null) {
      final updated = expense.copyWith(isPaused: !expense.isPaused);
      await expenseRepo.saveExpense(updated);
    }
  }

  /// Deletes an expense.
  Future<void> deleteExpense(ExpenseId id) async {
    final expenseRepo = ref.read(expenseRepositoryProvider);
    await expenseRepo.deleteExpense(id);
  }
}
