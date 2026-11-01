import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'analytics_controller.g.dart';

/// Controller managing statistical aggregations, category partitions, and tag exposures.
@riverpod
class AnalyticsController extends _$AnalyticsController {
  AnalyticsBreakdownMode _currentMode = AnalyticsBreakdownMode.primaryOnly;
  CategoryId? _selectedCategoryId;
  int _selectedMonthIndex = 0;
  List<Expense>? _latestExpenses;
  List<Category>? _latestCategories;
  Budget? _latestBudget;
  Money? _latestBaseIncome;
  List<MonthlyIncomeOverride>? _latestOverrides;
  bool _budgetLoaded = false;
  bool _baseIncomeLoaded = false;
  bool _overridesLoaded = false;

  @override
  Stream<AnalyticsState> build() {
    final expenseRepo = ref.watch(expenseRepositoryProvider);
    final categoryRepo = ref.watch(categoryRepositoryProvider);
    final budgetRepo = ref.watch(budgetRepositoryProvider);
    final incomeRepo = ref.watch(incomeRepositoryProvider);
    final clock = ref.watch(clockProvider);

    final streamController = StreamController<AnalyticsState>();

    void emitIfReady() {
      if (_latestExpenses != null &&
          _latestCategories != null &&
          _budgetLoaded &&
          _baseIncomeLoaded &&
          _overridesLoaded &&
          !streamController.isClosed) {
        final now = clock.now();
        final activeExpenses = _latestExpenses!.activeAt(now).toList(growable: false);
        final categoriesById = {for (final c in _latestCategories!) c.id: c};
        final overridesMap = {for (final o in _latestOverrides!) o.yearMonth: o};

        final totalMonthly = activeExpenses.totalMonthlyEquivalent();
        final totalYearly = totalMonthly * 12;

        // 1. Primary Category Partition (100% mathematical partitioning)
        final primaryPartition = activeExpenses.partitionByPrimaryCategory();
        final primaryShares = <CategoryShare>[];
        for (final entry in primaryPartition.entries) {
          if (!entry.value.isPositive) continue;
          final category = categoriesById[entry.key];
          if (category == null) continue;

          final count = activeExpenses.wherePrimaryCategory(entry.key).length;
          final percentage = totalMonthly.isZero
              ? 0.0
              : entry.value.minorUnits / totalMonthly.minorUnits;

          primaryShares.add(
            CategoryShare(
              category: category,
              monthlyAmount: entry.value,
              percentage: percentage,
              expenseCount: count,
            ),
          );
        }
        primaryShares.sort((a, b) => b.monthlyAmount.compareTo(a.monthlyAmount));

        // 2. All Tags Exposure (inclusive cross-category commitments)
        final allTagsExposure = activeExpenses.exposureByAllTags();
        final tagShares = <CategoryShare>[];
        for (final entry in allTagsExposure.entries) {
          if (!entry.value.isPositive) continue;
          final category = categoriesById[entry.key];
          if (category == null) continue;

          final count = activeExpenses.whereCategory(entry.key).length;
          final percentage = totalMonthly.isZero
              ? 0.0
              : entry.value.minorUnits / totalMonthly.minorUnits;

          tagShares.add(
            CategoryShare(
              category: category,
              monthlyAmount: entry.value,
              percentage: percentage,
              expenseCount: count,
            ),
          );
        }
        tagShares.sort((a, b) => b.monthlyAmount.compareTo(a.monthlyAmount));

        // 3. Multi-month cashflow projection (12 months starting from now)
        final currency =
            _latestBaseIncome?.currency ??
            _latestOverrides?.firstOrNull?.amount.currency ??
            _latestBudget?.monthlyLimit.currency ??
            Currency.eur;
        final cashflow = CashflowProjectionCalculator.projectMonths(
          expenses: _latestExpenses!,
          startMonth: now,
          currency: currency,
        );

        streamController.add(
          AnalyticsState(
            totalMonthly: totalMonthly,
            totalYearly: totalYearly,
            primaryCategoryBreakdown: primaryShares,
            tagExposureBreakdown: tagShares,
            mode: _currentMode,
            now: now,
            selectedCategoryId: _selectedCategoryId,
            selectedMonthIndex: _selectedMonthIndex,
            cashflowProjection: cashflow,
            activeBudget: _latestBudget,
            baseIncome: _latestBaseIncome,
            incomeOverrides: overridesMap,
          ),
        );
      }
    }

    final subExpenses = expenseRepo.watchExpenses().listen((expenses) {
      _latestExpenses = expenses;
      emitIfReady();
    }, onError: streamController.addError);

    final subCategories = categoryRepo.watchCategories().listen((categories) {
      _latestCategories = categories;
      emitIfReady();
    }, onError: streamController.addError);

    final subBudget = budgetRepo.watchCurrentBudget().listen((budget) {
      _latestBudget = budget;
      _budgetLoaded = true;
      emitIfReady();
    }, onError: streamController.addError);

    final subBaseIncome = incomeRepo.watchBaseIncome().listen((income) {
      _latestBaseIncome = income;
      _baseIncomeLoaded = true;
      emitIfReady();
    }, onError: streamController.addError);

    final subOverrides = incomeRepo.watchOverrides().listen((overrides) {
      _latestOverrides = overrides;
      _overridesLoaded = true;
      emitIfReady();
    }, onError: streamController.addError);

    ref.onDispose(() {
      unawaited(subExpenses.cancel());
      unawaited(subCategories.cancel());
      unawaited(subBudget.cancel());
      unawaited(subBaseIncome.cancel());
      unawaited(subOverrides.cancel());
      unawaited(streamController.close());
    });

    return streamController.stream;
  }

  /// Toggles or updates the selected category for Donut Chart highlighting.
  void selectCategory(CategoryId? categoryId) {
    if (_selectedCategoryId == categoryId) {
      _selectedCategoryId = null;
    } else {
      _selectedCategoryId = categoryId;
    }

    final current = state.asData?.value;
    if (current != null) {
      state = AsyncData(current.copyWith(selectedCategoryId: _selectedCategoryId));
    }
  }

  /// Selects a specific month in the 12-month cashflow timeline.
  void selectMonth(int index) {
    if (_selectedMonthIndex == index) return;
    _selectedMonthIndex = index;

    final current = state.asData?.value;
    if (current != null) {
      state = AsyncData(current.copyWith(selectedMonthIndex: index));
    }
  }

  /// Changes the active analytics breakdown viewing mode.
  void setMode(AnalyticsBreakdownMode mode) {
    if (_currentMode == mode) return;
    _currentMode = mode;
    final current = state.asData?.value;
    if (current != null) {
      state = AsyncData(current.copyWith(mode: mode));
    }
  }
}
