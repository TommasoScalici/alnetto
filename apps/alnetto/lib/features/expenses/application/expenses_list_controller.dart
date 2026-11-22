import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto/features/expenses/application/expenses_list_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'expenses_list_controller.g.dart';

/// Controller providing reactive filtered expense list state and query actions.
@riverpod
class ExpensesListController extends _$ExpensesListController {
  ExpensesFilterState _filter = const ExpensesFilterState();
  StreamController<ExpensesListState>? _streamController;
  List<Expense>? _latestExpenses;
  List<Category>? _latestCategories;
  bool _hasExpenses = false;
  bool _hasCategories = false;

  @override
  Stream<ExpensesListState> build() {
    _filter = const ExpensesFilterState();
    _hasExpenses = false;
    _hasCategories = false;

    final expenseRepo = ref.watch(expenseRepositoryProvider);
    final categoryRepo = ref.watch(categoryRepositoryProvider);
    final clock = ref.watch(clockProvider);

    final controller = StreamController<ExpensesListState>();
    _streamController = controller;

    void emitIfReady() {
      if (_hasExpenses && _hasCategories && !controller.isClosed) {
        controller.add(
          _computeState(
            expenses: _latestExpenses ?? const [],
            categories: _latestCategories ?? const [],
            filter: _filter,
            now: clock.now(),
          ),
        );
      }
    }

    final subExpenses = expenseRepo.watchExpenses().listen((e) {
      _latestExpenses = e;
      _hasExpenses = true;
      emitIfReady();
    }, onError: controller.addError);

    final subCategories = categoryRepo.watchCategories().listen((c) {
      _latestCategories = c;
      _hasCategories = true;
      emitIfReady();
    }, onError: controller.addError);

    ref.onDispose(() {
      _streamController = null;
      unawaited(subExpenses.cancel());
      unawaited(subCategories.cancel());
      unawaited(controller.close());
    });

    return controller.stream;
  }

  /// Updates the free-text search query and refreshes filtered results.
  void setSearchQuery(String query) {
    if (_filter.searchQuery == query) return;
    _filter = _filter.copyWith(searchQuery: query);
    _recomputeAndEmit();
  }

  /// Updates the active lifecycle status filter criterion.
  void setLifecycleFilter(ExpenseLifecycleFilter lifecycleFilter) {
    if (_filter.lifecycleFilter == lifecycleFilter) return;
    _filter = _filter.copyWith(lifecycleFilter: lifecycleFilter);
    _recomputeAndEmit();
  }

  /// Sets or clears the active category filter.
  void setSelectedCategory(CategoryId? categoryId) {
    if (_filter.selectedCategoryId == categoryId) return;
    _filter = _filter.copyWith(selectedCategoryId: () => categoryId);
    _recomputeAndEmit();
  }

  /// Clears all active filters and resets back to the default state.
  void resetFilters() {
    if (!_filter.hasActiveFilters) return;
    _filter = const ExpensesFilterState();
    _recomputeAndEmit();
  }

  /// Toggles the paused status of the given [expense] using domain lifecycle methods.
  Future<void> togglePauseExpense(Expense expense) async {
    final repo = ref.read(expenseRepositoryProvider);
    final clock = ref.read(clockProvider);
    final now = clock.now();
    if (expense.isEndedAt(now)) return;
    final updated = expense.isPausedAt(now)
        ? expense.resumeAt(now)
        : expense.pauseAt(
            now,
            intervalId: ExpensePauseIntervalId('epi_${now.microsecondsSinceEpoch}'),
            createdAt: now,
          );
    await repo.saveExpense(updated);
  }

  /// Deletes the expense identified by [id].
  Future<void> deleteExpense(ExpenseId id) async {
    final repo = ref.read(expenseRepositoryProvider);
    await repo.deleteExpense(id);
  }

  void _recomputeAndEmit() {
    final ctrl = _streamController;
    if (_hasExpenses && _hasCategories && ctrl != null && !ctrl.isClosed) {
      final clock = ref.read(clockProvider);
      ctrl.add(
        _computeState(
          expenses: _latestExpenses ?? const [],
          categories: _latestCategories ?? const [],
          filter: _filter,
          now: clock.now(),
        ),
      );
    }
  }

  static ExpensesListState _computeState({
    required List<Expense> expenses,
    required List<Category> categories,
    required ExpensesFilterState filter,
    required DateTime now,
  }) {
    final categoriesById = {for (final c in categories) c.id: c};

    final filtered = expenses.where((e) => filter.matches(e, now)).toList(growable: false);

    final countedExpenses = switch (filter.lifecycleFilter) {
      ExpenseLifecycleFilter.all || ExpenseLifecycleFilter.active => filtered.accrualActiveAt(now),
      ExpenseLifecycleFilter.paused ||
      ExpenseLifecycleFilter.ended => filtered.where((e) => e.totalInstallments != 0),
    };
    final currency = countedExpenses.firstOrNull?.amount.currency ?? Currency.eur;
    final totalMonthly = countedExpenses.totalMonthlyEquivalent(currency: currency);

    return ExpensesListState(
      allExpenses: expenses,
      filteredExpenses: filtered,
      categoriesById: categoriesById,
      filter: filter,
      totalFilteredMonthlyEquivalent: totalMonthly,
      now: now,
    );
  }
}
