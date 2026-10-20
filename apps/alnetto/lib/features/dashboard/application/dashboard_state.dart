import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart' show immutable;

/// Immutable UI state representing the monthly financial health overview on Dashboard.
@immutable
final class DashboardState {
  /// Creates a [DashboardState].
  DashboardState({
    required this.referenceDate,
    required this.totalMonthlyExpenses,
    required this.debitedThisMonth,
    required this.remainingThisMonth,
    required List<Expense> upcomingExpenses,
    required List<Expense> allExpenses,
    required Map<CategoryId, Category> categoriesById,
    this.activeBudget,
    this.budgetStatus,
  }) : upcomingExpenses = List.unmodifiable(upcomingExpenses),
       allExpenses = List.unmodifiable(allExpenses),
       categoriesById = Map.unmodifiable(categoriesById);

  /// Reference date at which metrics are evaluated.
  final DateTime referenceDate;

  /// Currently configured active budget limit, or `null` if none is configured yet.
  final Budget? activeBudget;

  /// Normalized total monthly expenses across all currently active recurring contracts.
  final Money totalMonthlyExpenses;

  /// Portion of recurring expenses already debited in the current month on or prior to [referenceDate].
  final Money debitedThisMonth;

  /// Remaining portion of recurring expenses pending debit in the current month after [referenceDate].
  final Money remainingThisMonth;

  /// Evaluated budget health status ([UnderBudget], [NearLimit], or [OverBudget]),
  /// or `null` if [activeBudget] is not set.
  final BudgetStatus? budgetStatus;

  /// Active recurring expenses sorted ascending by next due date.
  final List<Expense> upcomingExpenses;

  /// All stored recurring expenses.
  final List<Expense> allExpenses;

  /// Lookup map of categories keyed by their [CategoryId] for fast O(1) resolution.
  final Map<CategoryId, Category> categoriesById;

  /// Indicates whether the user has configured an active monthly budget.
  bool get hasBudget => activeBudget != null;

  /// Indicates whether any recurring expenses exist in the system.
  bool get hasExpenses => allExpenses.isNotEmpty;

  /// Indicates whether there are active expenses with upcoming due dates.
  bool get hasUpcomingExpenses => upcomingExpenses.isNotEmpty;

  /// Resolves the primary category for the given [expense], falling back to `null` if not found.
  Category? primaryCategoryOf(Expense expense) => categoriesById[expense.primaryCategory];

  /// Creates a copy of this state with updated values.
  DashboardState copyWith({
    DateTime? referenceDate,
    Budget? Function()? activeBudget,
    Money? totalMonthlyExpenses,
    Money? debitedThisMonth,
    Money? remainingThisMonth,
    BudgetStatus? Function()? budgetStatus,
    List<Expense>? upcomingExpenses,
    List<Expense>? allExpenses,
    Map<CategoryId, Category>? categoriesById,
  }) {
    return DashboardState(
      referenceDate: referenceDate ?? this.referenceDate,
      activeBudget: activeBudget != null ? activeBudget() : this.activeBudget,
      totalMonthlyExpenses: totalMonthlyExpenses ?? this.totalMonthlyExpenses,
      debitedThisMonth: debitedThisMonth ?? this.debitedThisMonth,
      remainingThisMonth: remainingThisMonth ?? this.remainingThisMonth,
      budgetStatus: budgetStatus != null ? budgetStatus() : this.budgetStatus,
      upcomingExpenses: upcomingExpenses ?? this.upcomingExpenses,
      allExpenses: allExpenses ?? this.allExpenses,
      categoriesById: categoriesById ?? this.categoriesById,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DashboardState) return false;
    if (other.referenceDate != referenceDate) return false;
    if (other.activeBudget != activeBudget) return false;
    if (other.totalMonthlyExpenses != totalMonthlyExpenses) return false;
    if (other.debitedThisMonth != debitedThisMonth) return false;
    if (other.remainingThisMonth != remainingThisMonth) return false;
    if (other.budgetStatus != budgetStatus) return false;
    if (other.upcomingExpenses.length != upcomingExpenses.length) return false;
    for (var i = 0; i < upcomingExpenses.length; i++) {
      if (other.upcomingExpenses[i] != upcomingExpenses[i]) return false;
    }
    if (other.allExpenses.length != allExpenses.length) return false;
    for (var i = 0; i < allExpenses.length; i++) {
      if (other.allExpenses[i] != allExpenses[i]) return false;
    }
    if (other.categoriesById.length != categoriesById.length) return false;
    for (final entry in categoriesById.entries) {
      if (other.categoriesById[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    referenceDate,
    activeBudget,
    totalMonthlyExpenses,
    debitedThisMonth,
    remainingThisMonth,
    budgetStatus,
    Object.hashAll(upcomingExpenses),
    Object.hashAll(allExpenses),
    Object.hashAll(categoriesById.keys),
  );
}
