import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart' show immutable;

/// Immutable UI state representing the monthly financial health overview on Dashboard.
@immutable
final class DashboardState {
  /// Creates a [DashboardState].
  DashboardState({
    required this.referenceDate,
    required List<Expense> upcomingExpenses,
    required List<Expense> allExpenses,
    required Map<CategoryId, Category> categoriesById,
    this.displayMode = DashboardDisplayMode.accrual,
    this.isCurrentMonth = true,
    this.monthlyIncome,
    this.upcomingWindowDays = UserProfile.defaultUpcomingWindowDays,
    this.upcomingTotalAmount,
    int? activeExpenseCount,
    this.nextScheduledExpense,
    this.nextScheduledDueDate,
    Money? totalMonthlyExpenses,
    Money? debitedThisMonth,
    Money? remainingThisMonth,
    SafeToSpendStatus? safeToSpendStatus,
    Money? accrualTotalExpenses,
    Money? accrualDebitedThisMonth,
    Money? accrualRemainingThisMonth,
    SafeToSpendStatus? accrualSafeToSpendStatus,
    Money? cashFlowTotalExpenses,
    Money? cashFlowDebitedThisMonth,
    Money? cashFlowRemainingThisMonth,
    SafeToSpendStatus? cashFlowSafeToSpendStatus,
  }) : upcomingExpenses = List.unmodifiable(upcomingExpenses),
       allExpenses = List.unmodifiable(allExpenses),
       categoriesById = Map.unmodifiable(categoriesById),
       activeExpenseCount = activeExpenseCount ?? upcomingExpenses.length,
       accrualTotalExpenses = accrualTotalExpenses ?? totalMonthlyExpenses ?? const Money.zero(),
       accrualDebitedThisMonth = accrualDebitedThisMonth ?? debitedThisMonth ?? const Money.zero(),
       accrualRemainingThisMonth =
           accrualRemainingThisMonth ?? remainingThisMonth ?? const Money.zero(),
       accrualSafeToSpendStatus = accrualSafeToSpendStatus ?? safeToSpendStatus,
       cashFlowTotalExpenses = cashFlowTotalExpenses ?? totalMonthlyExpenses ?? const Money.zero(),
       cashFlowDebitedThisMonth =
           cashFlowDebitedThisMonth ?? debitedThisMonth ?? const Money.zero(),
       cashFlowRemainingThisMonth =
           cashFlowRemainingThisMonth ?? remainingThisMonth ?? const Money.zero(),
       cashFlowSafeToSpendStatus = cashFlowSafeToSpendStatus ?? safeToSpendStatus;

  /// Reference date at which metrics are evaluated.
  final DateTime referenceDate;

  /// Currently active calculation and display perspective.
  final DashboardDisplayMode displayMode;

  /// Whether [referenceDate] corresponds to the real-time calendar month.
  final bool isCurrentMonth;

  /// Evaluated monthly income aggregate (base salary and optional override).
  final MonthlyIncome? monthlyIncome;

  /// Accrual mode: Normalized total monthly expenses across all active recurring contracts.
  final Money accrualTotalExpenses;

  /// Accrual mode: Portion of recurring expenses already debited in the current month.
  final Money accrualDebitedThisMonth;

  /// Accrual mode: Remaining portion of recurring expenses pending debit in the current month.
  final Money accrualRemainingThisMonth;

  /// Accrual mode: Evaluated Safe to Spend status.
  final SafeToSpendStatus? accrualSafeToSpendStatus;

  /// Cash-flow mode: Literal out-of-pocket cash debits occurring in the calendar month.
  final Money cashFlowTotalExpenses;

  /// Cash-flow mode: Literal cash debited on or prior to [referenceDate] in the calendar month.
  final Money cashFlowDebitedThisMonth;

  /// Cash-flow mode: Remaining literal cash scheduled for debit in the calendar month.
  final Money cashFlowRemainingThisMonth;

  /// Cash-flow mode: Evaluated Safe to Spend status based on actual cash outflow.
  final SafeToSpendStatus? cashFlowSafeToSpendStatus;

  /// Total monthly expenses in the active [displayMode].
  Money get totalMonthlyExpenses =>
      displayMode.isAccrual ? accrualTotalExpenses : cashFlowTotalExpenses;

  /// Portion of recurring expenses already debited in the active [displayMode].
  Money get debitedThisMonth =>
      displayMode.isAccrual ? accrualDebitedThisMonth : cashFlowDebitedThisMonth;

  /// Remaining portion of recurring expenses pending debit in the active [displayMode].
  Money get remainingThisMonth =>
      displayMode.isAccrual ? accrualRemainingThisMonth : cashFlowRemainingThisMonth;

  /// Evaluated "Safe to Spend" status in the active [displayMode].
  SafeToSpendStatus? get safeToSpendStatus =>
      displayMode.isAccrual ? accrualSafeToSpendStatus : cashFlowSafeToSpendStatus;

  /// Active recurring expenses sorted ascending by next due date within the window.
  final List<Expense> upcomingExpenses;

  /// Configured upcoming bills window in days (default: 7).
  final int upcomingWindowDays;

  /// Sum of [upcomingExpenses] nominal amounts when sharing a single currency, else `null`.
  final Money? upcomingTotalAmount;

  /// Total count of active (non-paused, non-ended) recurring expenses.
  final int activeExpenseCount;

  /// Earliest active recurring expense overall, regardless of [upcomingWindowDays].
  final Expense? nextScheduledExpense;

  /// Next due date of [nextScheduledExpense], or `null` if none.
  final DateTime? nextScheduledDueDate;

  /// All stored recurring expenses.
  final List<Expense> allExpenses;

  /// Lookup map of categories keyed by their [CategoryId] for fast O(1) resolution.
  final Map<CategoryId, Category> categoriesById;

  /// Indicates whether any recurring expenses exist in the system.
  bool get hasExpenses => allExpenses.isNotEmpty;

  /// Indicates whether there are active expenses with upcoming due dates in the window.
  bool get hasUpcomingExpenses => upcomingExpenses.isNotEmpty;

  /// The next upcoming expense due relative to [referenceDate], or `null` if none.
  Expense? get nextUpcomingExpense =>
      nextScheduledExpense ?? (upcomingExpenses.isNotEmpty ? upcomingExpenses.first : null);

  /// Net disposable spending capacity ("Al Netto per te") in the active [displayMode].
  Money? get safeToSpend => safeToSpendStatus?.safeToSpend;

  /// Effective income evaluated for this month (override or base salary).
  Money get effectiveIncome => monthlyIncome?.effectiveIncome ?? const Money.zero();

  /// Whether the user has configured an active income.
  bool get hasIncome => monthlyIncome != null && monthlyIncome!.hasIncome;

  /// Whether this month's income is explicitly overridden.
  bool get isIncomeOverridden => monthlyIncome?.isOverridden ?? false;

  /// Fraction of monthly income committed to recurring expenses (0.0 to 1.0+).
  double get incomeCommittedRatio {
    if (!hasIncome || totalMonthlyExpenses.isNegative) return 0;
    if (effectiveIncome.isZero) return totalMonthlyExpenses.isPositive ? 2.0 : 0.0;
    return (totalMonthlyExpenses.minorUnits / effectiveIncome.minorUnits).clamp(0.0, 2.0);
  }

  /// Fractional ratio of recurring expenses already debited in the current month (0.0 to 1.0).
  double get debitedRatio {
    if (totalMonthlyExpenses.isZero || totalMonthlyExpenses.isNegative) return 0;
    return (debitedThisMonth.minorUnits / totalMonthlyExpenses.minorUnits).clamp(0, 1).toDouble();
  }

  /// Resolves the primary category for the given [expense], falling back to `null` if not found.
  Category? primaryCategoryOf(Expense expense) => categoriesById[expense.primaryCategory];

  /// Creates a copy of this state with updated values.
  DashboardState copyWith({
    DateTime? referenceDate,
    bool? isCurrentMonth,
    DashboardDisplayMode? displayMode,
    MonthlyIncome? Function()? monthlyIncome,
    SafeToSpendStatus? Function()? safeToSpendStatus,
    Money? totalMonthlyExpenses,
    Money? debitedThisMonth,
    Money? remainingThisMonth,
    Money? accrualTotalExpenses,
    Money? accrualDebitedThisMonth,
    Money? accrualRemainingThisMonth,
    SafeToSpendStatus? Function()? accrualSafeToSpendStatus,
    Money? cashFlowTotalExpenses,
    Money? cashFlowDebitedThisMonth,
    Money? cashFlowRemainingThisMonth,
    SafeToSpendStatus? Function()? cashFlowSafeToSpendStatus,
    List<Expense>? upcomingExpenses,
    int? upcomingWindowDays,
    Money? Function()? upcomingTotalAmount,
    int? activeExpenseCount,
    Expense? Function()? nextScheduledExpense,
    DateTime? Function()? nextScheduledDueDate,
    List<Expense>? allExpenses,
    Map<CategoryId, Category>? categoriesById,
  }) {
    return DashboardState(
      referenceDate: referenceDate ?? this.referenceDate,
      isCurrentMonth: isCurrentMonth ?? this.isCurrentMonth,
      displayMode: displayMode ?? this.displayMode,
      monthlyIncome: monthlyIncome != null ? monthlyIncome() : this.monthlyIncome,
      upcomingWindowDays: upcomingWindowDays ?? this.upcomingWindowDays,
      upcomingTotalAmount: upcomingTotalAmount != null
          ? upcomingTotalAmount()
          : this.upcomingTotalAmount,
      activeExpenseCount: activeExpenseCount ?? this.activeExpenseCount,
      nextScheduledExpense: nextScheduledExpense != null
          ? nextScheduledExpense()
          : this.nextScheduledExpense,
      nextScheduledDueDate: nextScheduledDueDate != null
          ? nextScheduledDueDate()
          : this.nextScheduledDueDate,
      accrualTotalExpenses:
          accrualTotalExpenses ?? totalMonthlyExpenses ?? this.accrualTotalExpenses,
      accrualDebitedThisMonth:
          accrualDebitedThisMonth ?? debitedThisMonth ?? this.accrualDebitedThisMonth,
      accrualRemainingThisMonth:
          accrualRemainingThisMonth ?? remainingThisMonth ?? this.accrualRemainingThisMonth,
      accrualSafeToSpendStatus: accrualSafeToSpendStatus != null
          ? accrualSafeToSpendStatus()
          : (safeToSpendStatus != null ? safeToSpendStatus() : this.accrualSafeToSpendStatus),
      cashFlowTotalExpenses:
          cashFlowTotalExpenses ?? totalMonthlyExpenses ?? this.cashFlowTotalExpenses,
      cashFlowDebitedThisMonth:
          cashFlowDebitedThisMonth ?? debitedThisMonth ?? this.cashFlowDebitedThisMonth,
      cashFlowRemainingThisMonth:
          cashFlowRemainingThisMonth ?? remainingThisMonth ?? this.cashFlowRemainingThisMonth,
      cashFlowSafeToSpendStatus: cashFlowSafeToSpendStatus != null
          ? cashFlowSafeToSpendStatus()
          : (safeToSpendStatus != null ? safeToSpendStatus() : this.cashFlowSafeToSpendStatus),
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
    if (other.displayMode != displayMode) return false;
    if (other.isCurrentMonth != isCurrentMonth) return false;
    if (other.monthlyIncome != monthlyIncome) return false;
    if (other.accrualTotalExpenses != accrualTotalExpenses) return false;
    if (other.accrualDebitedThisMonth != accrualDebitedThisMonth) return false;
    if (other.accrualRemainingThisMonth != accrualRemainingThisMonth) return false;
    if (other.accrualSafeToSpendStatus != accrualSafeToSpendStatus) return false;
    if (other.cashFlowTotalExpenses != cashFlowTotalExpenses) return false;
    if (other.cashFlowDebitedThisMonth != cashFlowDebitedThisMonth) return false;
    if (other.cashFlowRemainingThisMonth != cashFlowRemainingThisMonth) return false;
    if (other.cashFlowSafeToSpendStatus != cashFlowSafeToSpendStatus) return false;
    if (other.upcomingWindowDays != upcomingWindowDays) return false;
    if (other.upcomingTotalAmount != upcomingTotalAmount) return false;
    if (other.activeExpenseCount != activeExpenseCount) return false;
    if (other.nextScheduledExpense != nextScheduledExpense) return false;
    if (other.nextScheduledDueDate != nextScheduledDueDate) return false;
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
    displayMode,
    isCurrentMonth,
    monthlyIncome,
    accrualTotalExpenses,
    accrualDebitedThisMonth,
    accrualRemainingThisMonth,
    accrualSafeToSpendStatus,
    cashFlowTotalExpenses,
    cashFlowDebitedThisMonth,
    cashFlowRemainingThisMonth,
    cashFlowSafeToSpendStatus,
    upcomingWindowDays,
    upcomingTotalAmount,
    activeExpenseCount,
    nextScheduledExpense,
    nextScheduledDueDate,
    Object.hashAll(upcomingExpenses),
    Object.hashAll(allExpenses),
    Object.hashAll(categoriesById.keys),
  );
}
