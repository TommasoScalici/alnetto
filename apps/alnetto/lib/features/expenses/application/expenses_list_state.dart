import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart' hide Category;

/// Immutable presentation state consumed by the expenses screen.
@immutable
final class ExpensesListState {
  /// Creates an [ExpensesListState].
  ExpensesListState({
    required List<Expense> allExpenses,
    required List<Expense> filteredExpenses,
    required Map<CategoryId, Category> categoriesById,
    required this.filter,
    required this.totalFilteredMonthlyEquivalent,
    required this.now,
  }) : allExpenses = List.unmodifiable(allExpenses),
       filteredExpenses = List.unmodifiable(filteredExpenses),
       categoriesById = Map.unmodifiable(categoriesById);

  /// Unfiltered snapshot of all persisted expenses.
  final List<Expense> allExpenses;

  /// Expenses matching the active [filter] at [now].
  final List<Expense> filteredExpenses;

  /// Fast lookup map for categories by their [CategoryId].
  final Map<CategoryId, Category> categoriesById;

  /// The active filter configuration.
  final ExpensesFilterState filter;

  /// Monthly equivalent commitment total derived from [filteredExpenses].
  ///
  /// Under [ExpenseLifecycleFilter.all] and [ExpenseLifecycleFilter.active], includes only
  /// currently active accrual commitments (`accrualActiveAt(now)`). Under paused or ended filters,
  /// sums the filtered items excluding zero-installment aborted future contracts.
  final Money totalFilteredMonthlyEquivalent;

  /// Reference instant used for temporal calculations.
  final DateTime now;

  /// Number of expenses matching the active filter.
  int get filteredCount => filteredExpenses.length;

  /// Total number of stored expenses before filtering.
  int get totalCount => allExpenses.length;

  /// Whether there are any expenses saved in the database.
  bool get hasExpenses => allExpenses.isNotEmpty;

  /// Whether the active filter returned at least one matching expense.
  bool get hasFilteredResults => filteredExpenses.isNotEmpty;

  /// Resolves the primary category entity for [expense].
  Category? primaryCategoryOf(Expense expense) => categoriesById[expense.primaryCategory];

  /// Resolves all existing secondary tag categories for [expense].
  List<Category> secondaryCategoriesOf(Expense expense) {
    return expense.secondaryCategories
        .map((id) => categoriesById[id])
        .whereType<Category>()
        .toList(growable: false);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpensesListState &&
          runtimeType == other.runtimeType &&
          filter == other.filter &&
          totalFilteredMonthlyEquivalent == other.totalFilteredMonthlyEquivalent &&
          now == other.now &&
          _listEquals(allExpenses, other.allExpenses) &&
          _listEquals(filteredExpenses, other.filteredExpenses);

  @override
  int get hashCode => Object.hash(
    filter,
    totalFilteredMonthlyEquivalent,
    now,
    Object.hashAll(allExpenses),
    Object.hashAll(filteredExpenses),
  );

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
