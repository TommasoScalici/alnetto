import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart';

/// Available lifecycle status filter options for expenses.
enum ExpenseLifecycleFilter {
  /// Matches all expenses regardless of lifecycle status.
  all,

  /// Matches expenses that are currently active or scheduled to start in the future.
  active,

  /// Matches expenses that have been temporarily paused.
  paused,

  /// Matches expenses whose contract has ended (exceeded [Expense.endDate]).
  ended,
}

/// Available sort orderings for the expenses list.
enum ExpenseSortOrder {
  /// Upcoming due date ascending (active expenses first, paused/ended after).
  nextDueDate,

  /// Normalized monthly equivalent amount descending.
  amountDesc,

  /// Normalized monthly equivalent amount ascending.
  amountAsc,

  /// Expense title alphabetically (A-Z).
  titleAsc,
}

/// Immutable state containing the current search and filtering criteria for expenses.
@immutable
final class ExpensesFilterState {
  /// Creates an [ExpensesFilterState].
  const ExpensesFilterState({
    this.searchQuery = '',
    this.lifecycleFilter = ExpenseLifecycleFilter.all,
    this.selectedCategoryId,
    this.sortOrder = ExpenseSortOrder.nextDueDate,
  });

  /// Free-text search query matching expense title or notes.
  final String searchQuery;

  /// The active lifecycle filter criterion.
  final ExpenseLifecycleFilter lifecycleFilter;

  /// Optional category identifier to filter by primary category or secondary tags.
  final CategoryId? selectedCategoryId;

  /// Active sort order for filtered expenses.
  final ExpenseSortOrder sortOrder;

  /// Determines whether any non-default filter is currently applied.
  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      lifecycleFilter != ExpenseLifecycleFilter.all ||
      selectedCategoryId != null ||
      sortOrder != ExpenseSortOrder.nextDueDate;

  /// Number of active non-search filter criteria (lifecycle, category, and sort).
  int get activeCriteriaCount {
    var count = 0;
    if (lifecycleFilter != ExpenseLifecycleFilter.all) count++;
    if (selectedCategoryId != null) count++;
    if (sortOrder != ExpenseSortOrder.nextDueDate) count++;
    return count;
  }

  /// Creates a copy of this state with the given fields replaced.
  ExpensesFilterState copyWith({
    String? searchQuery,
    ExpenseLifecycleFilter? lifecycleFilter,
    CategoryId? Function()? selectedCategoryId,
    ExpenseSortOrder? sortOrder,
  }) {
    return ExpensesFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      lifecycleFilter: lifecycleFilter ?? this.lifecycleFilter,
      selectedCategoryId: selectedCategoryId != null
          ? selectedCategoryId()
          : this.selectedCategoryId,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  /// Determines whether [expense] satisfies all active filter criteria at [now].
  bool matches(Expense expense, DateTime now) {
    // 1. Lifecycle filter
    final matchesLifecycle = switch (lifecycleFilter) {
      ExpenseLifecycleFilter.all => true,
      ExpenseLifecycleFilter.active => !expense.isPausedAt(now) && !expense.isEndedAt(now),
      ExpenseLifecycleFilter.paused => expense.isPausedAt(now) && !expense.isEndedAt(now),
      ExpenseLifecycleFilter.ended => expense.isEndedAt(now),
    };

    if (!matchesLifecycle) {
      return false;
    }

    // 2. Category filter (checks primary category and secondary tags)
    if (selectedCategoryId != null && !expense.hasCategory(selectedCategoryId!)) {
      return false;
    }

    // 3. Search query filter
    final trimmedQuery = searchQuery.trim().toLowerCase();
    if (trimmedQuery.isNotEmpty) {
      final matchesTitle = expense.title.toLowerCase().contains(trimmedQuery);
      final matchesNotes = expense.notes?.toLowerCase().contains(trimmedQuery) ?? false;
      if (!matchesTitle && !matchesNotes) {
        return false;
      }
    }

    return true;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpensesFilterState &&
          runtimeType == other.runtimeType &&
          searchQuery == other.searchQuery &&
          lifecycleFilter == other.lifecycleFilter &&
          selectedCategoryId == other.selectedCategoryId &&
          sortOrder == other.sortOrder;

  @override
  int get hashCode => Object.hash(searchQuery, lifecycleFilter, selectedCategoryId, sortOrder);

  @override
  String toString() =>
      'ExpensesFilterState(query: "$searchQuery", lifecycle: $lifecycleFilter, '
      'category: $selectedCategoryId, sort: $sortOrder)';
}
