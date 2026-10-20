import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dashboard_controller.g.dart';

/// Controller providing reactive state and actions for the Dashboard screen.
@riverpod
class DashboardController extends _$DashboardController {
  @override
  Stream<DashboardState> build() {
    final budgetRepo = ref.watch(budgetRepositoryProvider);
    final expenseRepo = ref.watch(expenseRepositoryProvider);
    final categoryRepo = ref.watch(categoryRepositoryProvider);
    final clock = ref.watch(clockProvider);

    final controller = StreamController<DashboardState>();
    ref.onDispose(controller.close);

    Budget? latestBudget;
    List<Expense>? latestExpenses;
    List<Category>? latestCategories;
    var hasBudget = false;
    var hasExpenses = false;
    var hasCategories = false;

    void emitIfReady() {
      if (hasBudget && hasExpenses && hasCategories && !controller.isClosed) {
        controller.add(
          _computeState(
            budget: latestBudget,
            expenses: latestExpenses!,
            categories: latestCategories!,
            now: clock.now(),
          ),
        );
      }
    }

    final subBudget = budgetRepo.watchCurrentBudget().listen((b) {
      latestBudget = b;
      hasBudget = true;
      emitIfReady();
    }, onError: controller.addError);

    final subExpenses = expenseRepo.watchExpenses().listen((e) {
      latestExpenses = e;
      hasExpenses = true;
      emitIfReady();
    }, onError: controller.addError);

    final subCategories = categoryRepo.watchCategories().listen((c) {
      latestCategories = c;
      hasCategories = true;
      emitIfReady();
    }, onError: controller.addError);

    ref.onDispose(() {
      unawaited(subBudget.cancel());
      unawaited(subExpenses.cancel());
      unawaited(subCategories.cancel());
    });

    return controller.stream;
  }

  /// Computes [DashboardState] deterministically from domain entity snapshots.
  DashboardState _computeState({
    required Budget? budget,
    required List<Expense> expenses,
    required List<Category> categories,
    required DateTime now,
  }) {
    final currency = budget?.monthlyLimit.currency ?? Currency.eur;

    // Filter active expenses: not paused, already started, not expired
    final activeExpenses = [
      for (final e in expenses)
        if (e.isActiveAt(now)) e,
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
        if (!e.isPaused && !e.isEndedAt(now))
          (expense: e, nextDueDate: e.nextDueDate(from: now, includeToday: true)),
    ];

    final sortedCandidates = [
      for (final item in candidateExpenses)
        if (item.nextDueDate != null) item,
    ]..sort((a, b) => a.nextDueDate!.compareTo(b.nextDueDate!));

    final upcomingExpenses = [for (final item in sortedCandidates) item.expense];

    // Map categories by ID
    final categoriesById = {for (final c in categories) c.id: c};

    final debitedThisMonth = activeExpenses.debitedThisMonthAt(now, currency: currency);
    final remainingThisMonth = activeExpenses.remainingThisMonthAt(now, currency: currency);

    return DashboardState(
      referenceDate: now,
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
