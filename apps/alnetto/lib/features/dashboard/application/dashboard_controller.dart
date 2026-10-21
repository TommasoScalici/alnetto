import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dashboard_controller.g.dart';

/// Controller providing reactive state and actions for the Dashboard screen.
@riverpod
class DashboardController extends _$DashboardController {
  DateTime? _selectedDate;
  Budget? _latestBudget;
  List<Expense> _latestExpenses = const [];
  List<Category> _latestCategories = const [];
  bool _hasBudget = false;
  bool _hasExpenses = false;
  bool _hasCategories = false;
  StreamController<DashboardState>? _controller;

  @override
  Stream<DashboardState> build() {
    final budgetRepo = ref.watch(budgetRepositoryProvider);
    final expenseRepo = ref.watch(expenseRepositoryProvider);
    final categoryRepo = ref.watch(categoryRepositoryProvider);
    final clock = ref.watch(clockProvider);

    _controller = StreamController<DashboardState>();
    ref.onDispose(() => _controller?.close());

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
      unawaited(subBudget.cancel());
      unawaited(subExpenses.cancel());
      unawaited(subCategories.cancel());
    });

    return _controller!.stream;
  }

  void _emitIfReady(Clock clock) {
    if (_hasBudget &&
        _hasExpenses &&
        _hasCategories &&
        _controller != null &&
        !_controller!.isClosed) {
      _controller!.add(
        _computeState(
          budget: _latestBudget,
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
    _emitIfReady(clock);
  }

  /// Resets month navigation to the real-time calendar month.
  void resetToCurrentMonth() {
    _selectedDate = null;
    final clock = ref.read(clockProvider);
    _emitIfReady(clock);
  }

  /// Computes [DashboardState] deterministically from domain entity snapshots.
  DashboardState _computeState({
    required Budget? budget,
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

    final currency = budget?.monthlyLimit.currency ?? Currency.eur;

    // Filter active expenses: not paused, already started, not expired
    final activeExpenses = [
      for (final e in expenses)
        if (e.isActiveAt(evalDate)) e,
    ];

    // Total monthly normalized cost
    final totalMonthly = activeExpenses.fold(
      Money.zero(currency),
      (sum, e) => sum + e.monthlyEquivalent,
    );

    // Calculate BudgetStatus if budget exists
    BudgetStatus? budgetStatus;
    if (budget != null) {
      budgetStatus = BudgetStatus.calculate(
        totalExpenses: totalMonthly,
        budgetLimit: budget.monthlyLimit,
      );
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

    final debitedThisMonth = activeExpenses.debitedThisMonthAt(evalDate, currency: currency);
    final remainingThisMonth = activeExpenses.remainingThisMonthAt(evalDate, currency: currency);

    return DashboardState(
      referenceDate: evalDate,
      isCurrentMonth: isCurrent,
      activeBudget: budget,
      totalMonthlyExpenses: totalMonthly,
      debitedThisMonth: debitedThisMonth,
      remainingThisMonth: remainingThisMonth,
      budgetStatus: budgetStatus,
      upcomingExpenses: upcomingExpenses,
      allExpenses: expenses,
      categoriesById: categoriesById,
    );
  }

  /// Sets or updates the active monthly budget limit.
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
