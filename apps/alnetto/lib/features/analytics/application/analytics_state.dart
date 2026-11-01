import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart' hide Category;

/// Mode determining which category calculation model is displayed.
enum AnalyticsBreakdownMode {
  /// 100% mathematical partition where each expense contributes only to its primary category.
  primaryOnly,

  /// Cross-category exposure including all secondary tags and categories.
  allTags,
}

/// Represents the monetary and percentage share of a specific category in analytics.
@immutable
final class CategoryShare {
  /// Creates a [CategoryShare].
  const CategoryShare({
    required this.category,
    required this.monthlyAmount,
    required this.percentage,
    required this.expenseCount,
  });

  /// The resolved category entity.
  final Category category;

  /// Normalized monthly financial equivalent allocated to this category.
  final Money monthlyAmount;

  /// Normalized proportion of total monthly spending (from 0.0 to 1.0).
  final double percentage;

  /// Number of active expenses contributing to this category share.
  final int expenseCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryShare &&
          runtimeType == other.runtimeType &&
          category == other.category &&
          monthlyAmount == other.monthlyAmount &&
          percentage == other.percentage &&
          expenseCount == other.expenseCount;

  @override
  int get hashCode => Object.hash(category, monthlyAmount, percentage, expenseCount);

  @override
  String toString() =>
      'CategoryShare(category: ${category.name}, amount: $monthlyAmount, '
      'percentage: ${(percentage * 100).toStringAsFixed(1)}%, count: $expenseCount)';
}

/// Immutable state containing monthly totals, annual projections, interactive selection,
/// and 12-month cashflow series.
@immutable
final class AnalyticsState {
  /// Creates an [AnalyticsState].
  AnalyticsState({
    required this.totalMonthly,
    required this.totalYearly,
    required List<CategoryShare> primaryCategoryBreakdown,
    required List<CategoryShare> tagExposureBreakdown,
    required this.mode,
    required this.now,
    this.selectedCategoryId,
    this.selectedMonthIndex = 0,
    List<MonthlyCashflowPoint> cashflowProjection = const [],
    this.activeBudget,
    this.monthlyIncome,
  }) : primaryCategoryBreakdown = List.unmodifiable(primaryCategoryBreakdown),
       tagExposureBreakdown = List.unmodifiable(tagExposureBreakdown),
       cashflowProjection = List.unmodifiable(cashflowProjection);

  static const Object _sentinel = Object();

  /// Normalized total monthly recurring expense cost.
  final Money totalMonthly;

  /// Projected annual recurring expense cost (total monthly multiplied by 12).
  final Money totalYearly;

  /// Ordered 100% mathematical partition by primary category.
  final List<CategoryShare> primaryCategoryBreakdown;

  /// Ordered cross-tag exposure including primary and secondary categories.
  final List<CategoryShare> tagExposureBreakdown;

  /// Active analytics viewing mode.
  final AnalyticsBreakdownMode mode;

  /// Reference clock instant used for temporal calculations.
  final DateTime now;

  /// Currently selected category for Donut Chart highlighting, or `null` for macro overview.
  final CategoryId? selectedCategoryId;

  /// Index of the selected month in [cashflowProjection] (0 = current month).
  final int selectedMonthIndex;

  /// Projected 12-month series of cashflow points and Month-over-Month metrics.
  final List<MonthlyCashflowPoint> cashflowProjection;

  /// Active monthly budget limit, or `null` if none is configured.
  final Budget? activeBudget;

  /// Evaluated monthly income aggregate (base salary and optional override).
  final MonthlyIncome? monthlyIncome;

  /// Effective monthly income benchmark (from [monthlyIncome] or fallback [activeBudget]).
  Money? get effectiveIncome => (monthlyIncome != null && monthlyIncome!.hasIncome)
      ? monthlyIncome!.effectiveIncome
      : activeBudget?.monthlyLimit;

  /// Active breakdown list according to [mode].
  List<CategoryShare> get activeBreakdown => switch (mode) {
    AnalyticsBreakdownMode.primaryOnly => primaryCategoryBreakdown,
    AnalyticsBreakdownMode.allTags => tagExposureBreakdown,
  };

  /// Whether there are active expenses with a positive monthly total.
  bool get hasExpenses => totalMonthly.isPositive;

  /// The category with the largest financial commitment in the active breakdown, if any.
  CategoryShare? get topCategory => activeBreakdown.isNotEmpty ? activeBreakdown.first : null;

  /// Currently selected category share according to [selectedCategoryId], if present in [activeBreakdown].
  CategoryShare? get selectedCategoryShare {
    if (selectedCategoryId == null) return null;
    for (final share in activeBreakdown) {
      if (share.category.id == selectedCategoryId) return share;
    }
    return null;
  }

  /// Currently selected monthly cashflow point according to [selectedMonthIndex].
  MonthlyCashflowPoint? get selectedCashflowPoint {
    if (cashflowProjection.isEmpty) return null;
    final index = selectedMonthIndex.clamp(0, cashflowProjection.length - 1);
    return cashflowProjection[index];
  }

  /// Whether a specific category slice or tile is actively selected.
  bool get isCategorySelected => selectedCategoryId != null;

  /// Creates a copy with selectively updated fields.
  AnalyticsState copyWith({
    Money? totalMonthly,
    Money? totalYearly,
    List<CategoryShare>? primaryCategoryBreakdown,
    List<CategoryShare>? tagExposureBreakdown,
    AnalyticsBreakdownMode? mode,
    DateTime? now,
    Object? selectedCategoryId = _sentinel,
    int? selectedMonthIndex,
    List<MonthlyCashflowPoint>? cashflowProjection,
    Object? activeBudget = _sentinel,
    Object? monthlyIncome = _sentinel,
  }) {
    final effectiveSelectedCategory = identical(selectedCategoryId, _sentinel)
        ? this.selectedCategoryId
        : selectedCategoryId as CategoryId?;

    final effectiveBudget = identical(activeBudget, _sentinel)
        ? this.activeBudget
        : activeBudget as Budget?;

    final effectiveIncome = identical(monthlyIncome, _sentinel)
        ? this.monthlyIncome
        : monthlyIncome as MonthlyIncome?;

    return AnalyticsState(
      totalMonthly: totalMonthly ?? this.totalMonthly,
      totalYearly: totalYearly ?? this.totalYearly,
      primaryCategoryBreakdown: primaryCategoryBreakdown ?? this.primaryCategoryBreakdown,
      tagExposureBreakdown: tagExposureBreakdown ?? this.tagExposureBreakdown,
      mode: mode ?? this.mode,
      now: now ?? this.now,
      selectedCategoryId: effectiveSelectedCategory,
      selectedMonthIndex: selectedMonthIndex ?? this.selectedMonthIndex,
      cashflowProjection: cashflowProjection ?? this.cashflowProjection,
      activeBudget: effectiveBudget,
      monthlyIncome: effectiveIncome,
    );
  }
}
