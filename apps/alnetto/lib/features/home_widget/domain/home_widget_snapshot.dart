import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Immutable snapshot DTO representing the serialized state sent to the Android Home Screen Widget.
@immutable
final class HomeWidgetSnapshot {
  /// Creates a [HomeWidgetSnapshot].
  const HomeWidgetSnapshot({
    required this.hasBudget,
    required this.hasExpenses,
    required this.remainingAmountFormatted,
    required this.remainingLabel,
    required this.totalMonthlyExpensesFormatted,
    required this.totalMonthlyExpensesLabel,
    required this.budgetLimitFormatted,
    required this.budgetLimitLabel,
    required this.spentRatio,
    required this.spentPercentage,
    required this.budgetStatus,
    required this.budgetStatusLabel,
    required this.hasNextUpcomingExpense,
    required this.currencySymbol,
    required this.emptyExpensesLabel,
    required this.emptyBudgetLabel,
    required this.addExpenseLabel,
    required this.updatedAtMillis,
    this.nextExpenseTitle,
    this.nextExpenseAmountFormatted,
    this.nextExpenseDueDateFormatted,
    this.nextExpenseId,
  });

  /// Factory creating a snapshot directly from domain entities and active localization.
  factory HomeWidgetSnapshot.fromDomain({
    required Money totalMonthlyExpenses,
    required bool hasExpenses,
    required String locale,
    required AppLocalizations l10n,
    required DateTime now,
    Budget? activeBudget,
    BudgetStatus? budgetStatus,
    MonthlyIncome? monthlyIncome,
    SafeToSpendStatus? safeToSpendStatus,
    Expense? nextExpense,
  }) {
    final hasEffectiveIncome = monthlyIncome != null && monthlyIncome.hasIncome;
    final benchmarkAmount = hasEffectiveIncome
        ? monthlyIncome.effectiveIncome
        : activeBudget?.monthlyLimit;
    final hasBudgetOrIncome = benchmarkAmount != null;

    final currencySymbol = totalMonthlyExpenses.currency.symbol;
    final totalFormatted = CurrencyFormatter.format(totalMonthlyExpenses, locale: locale);

    final String remainingFormatted;
    final String budgetLimitFormatted;
    final double spentRatio;
    final int spentPercentage;
    final String statusKey;
    final String statusLabel;

    if (benchmarkAmount != null) {
      final margin = benchmarkAmount - totalMonthlyExpenses;
      remainingFormatted = CurrencyFormatter.format(margin, locale: locale);
      budgetLimitFormatted = CurrencyFormatter.format(benchmarkAmount, locale: locale);

      if (benchmarkAmount.isZero || benchmarkAmount.isNegative) {
        spentRatio = 1.0;
        spentPercentage = 100;
      } else {
        spentRatio = (totalMonthlyExpenses.minorUnits / benchmarkAmount.minorUnits).clamp(0.0, 1.0);
        spentPercentage = ((totalMonthlyExpenses.minorUnits / benchmarkAmount.minorUnits) * 100)
            .round();
      }

      if (safeToSpendStatus != null) {
        switch (safeToSpendStatus) {
          case ComfortableMargin():
            statusKey = 'under_budget';
            statusLabel = l10n.homeWidgetStatusUnderBudget;
          case ConstrainedMargin():
            statusKey = 'near_limit';
            statusLabel = l10n.homeWidgetStatusNearLimit;
          case Deficit():
            statusKey = 'over_budget';
            statusLabel = l10n.homeWidgetStatusOverBudget;
        }
      } else {
        switch (budgetStatus) {
          case UnderBudget():
            statusKey = 'under_budget';
            statusLabel = l10n.homeWidgetStatusUnderBudget;
          case NearLimit():
            statusKey = 'near_limit';
            statusLabel = l10n.homeWidgetStatusNearLimit;
          case OverBudget():
            statusKey = 'over_budget';
            statusLabel = l10n.homeWidgetStatusOverBudget;
          case null:
            statusKey = 'no_budget';
            statusLabel = l10n.homeWidgetStatusNoBudget;
        }
      }
    } else {
      remainingFormatted = totalFormatted;
      budgetLimitFormatted = '—';
      spentRatio = 0.0;
      spentPercentage = 0;
      statusKey = 'no_budget';
      statusLabel = l10n.homeWidgetStatusNoBudget;
    }

    final hasNext = nextExpense != null;
    final String? nextTitle;
    final String? nextAmount;
    String? nextDueDate;
    final String? nextId;

    if (nextExpense != null) {
      nextTitle = nextExpense.title;
      nextAmount = CurrencyFormatter.format(nextExpense.amount, locale: locale);
      nextId = nextExpense.id.value;

      final dueDate = nextExpense.nextDueDate(from: now, includeToday: true);
      if (dueDate == null) {
        nextDueDate = '';
      } else if (DateUtils.isSameDay(dueDate, now)) {
        nextDueDate = l10n.dashboardDueDateToday;
      } else if (DateUtils.isSameDay(dueDate, now.add(const Duration(days: 1)))) {
        nextDueDate = l10n.dashboardDueDateTomorrow;
      } else {
        try {
          nextDueDate = DateFormat.MMMd(locale).format(dueDate);
        } on Object catch (_) {
          nextDueDate = '${dueDate.day}/${dueDate.month}';
        }
      }
    } else {
      nextTitle = null;
      nextAmount = null;
      nextDueDate = null;
      nextId = null;
    }

    return HomeWidgetSnapshot(
      hasBudget: hasBudgetOrIncome,
      hasExpenses: hasExpenses,
      remainingAmountFormatted: remainingFormatted,
      remainingLabel: l10n.homeWidgetRemainingLabel,
      totalMonthlyExpensesFormatted: totalFormatted,
      totalMonthlyExpensesLabel: l10n.homeWidgetExpensesLabel,
      budgetLimitFormatted: budgetLimitFormatted,
      budgetLimitLabel: l10n.homeWidgetBudgetLabel,
      spentRatio: spentRatio,
      spentPercentage: spentPercentage,
      budgetStatus: statusKey,
      budgetStatusLabel: statusLabel,
      hasNextUpcomingExpense: hasNext,
      nextExpenseTitle: nextTitle,
      nextExpenseAmountFormatted: nextAmount,
      nextExpenseDueDateFormatted: nextDueDate,
      nextExpenseId: nextId,
      currencySymbol: currencySymbol,
      emptyExpensesLabel: l10n.homeWidgetEmptyExpenses,
      emptyBudgetLabel: l10n.homeWidgetEmptyBudget,
      addExpenseLabel: l10n.homeWidgetAddExpenseTooltip,
      updatedAtMillis: now.millisecondsSinceEpoch,
    );
  }

  /// Indicates if an active monthly budget limit is configured.
  final bool hasBudget;

  /// Indicates if any recurring expenses exist in the system.
  final bool hasExpenses;

  /// Formatted localized remaining budget margin ("Al Netto") or monthly expenses if no budget.
  final String remainingAmountFormatted;

  /// Localized label for remaining amount.
  final String remainingLabel;

  /// Formatted localized monthly expense total.
  final String totalMonthlyExpensesFormatted;

  /// Localized label for total monthly expenses.
  final String totalMonthlyExpensesLabel;

  /// Formatted localized budget limit.
  final String budgetLimitFormatted;

  /// Localized label for budget limit.
  final String budgetLimitLabel;

  /// Spent fraction between 0.0 and 1.0 for progress indicators.
  final double spentRatio;

  /// Spent percentage (0 to 100+).
  final int spentPercentage;

  /// Machine-readable budget status key (`under_budget`, `near_limit`, `over_budget`, `no_budget`).
  final String budgetStatus;

  /// Human-readable localized budget status label.
  final String budgetStatusLabel;

  /// Indicates if an upcoming recurring expense exists.
  final bool hasNextUpcomingExpense;

  /// Next upcoming expense title.
  final String? nextExpenseTitle;

  /// Next upcoming expense amount formatted with currency.
  final String? nextExpenseAmountFormatted;

  /// Next upcoming expense due date string.
  final String? nextExpenseDueDateFormatted;

  /// Next upcoming expense ID for deep linking.
  final String? nextExpenseId;

  /// Currency symbol (e.g. €).
  final String currencySymbol;

  /// Empty expenses message.
  final String emptyExpensesLabel;

  /// Empty budget message.
  final String emptyBudgetLabel;

  /// Add expense button label/tooltip.
  final String addExpenseLabel;

  /// Timestamp in milliseconds when the snapshot was generated.
  final int updatedAtMillis;

  /// Converts the snapshot into key-value map for `home_widget` SharedPreferences persistence.
  Map<String, Object?> toWidgetData() => <String, Object?>{
    'has_budget': hasBudget,
    'has_expenses': hasExpenses,
    'remaining_amount': remainingAmountFormatted,
    'remaining_label': remainingLabel,
    'total_expenses': totalMonthlyExpensesFormatted,
    'total_expenses_label': totalMonthlyExpensesLabel,
    'budget_limit': budgetLimitFormatted,
    'budget_limit_label': budgetLimitLabel,
    'spent_ratio': spentRatio,
    'spent_percentage': spentPercentage,
    'budget_status': budgetStatus,
    'budget_status_label': budgetStatusLabel,
    'has_next_expense': hasNextUpcomingExpense,
    if (nextExpenseTitle != null) 'next_expense_title': nextExpenseTitle,
    if (nextExpenseAmountFormatted != null) 'next_expense_amount': nextExpenseAmountFormatted,
    if (nextExpenseDueDateFormatted != null) 'next_expense_due_date': nextExpenseDueDateFormatted,
    if (nextExpenseId != null) 'next_expense_id': nextExpenseId,
    'currency_symbol': currencySymbol,
    'empty_expenses_label': emptyExpensesLabel,
    'empty_budget_label': emptyBudgetLabel,
    'add_expense_label': addExpenseLabel,
    'updated_at_millis': updatedAtMillis,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HomeWidgetSnapshot &&
          runtimeType == other.runtimeType &&
          hasBudget == other.hasBudget &&
          hasExpenses == other.hasExpenses &&
          remainingAmountFormatted == other.remainingAmountFormatted &&
          remainingLabel == other.remainingLabel &&
          totalMonthlyExpensesFormatted == other.totalMonthlyExpensesFormatted &&
          totalMonthlyExpensesLabel == other.totalMonthlyExpensesLabel &&
          budgetLimitFormatted == other.budgetLimitFormatted &&
          budgetLimitLabel == other.budgetLimitLabel &&
          spentRatio == other.spentRatio &&
          spentPercentage == other.spentPercentage &&
          budgetStatus == other.budgetStatus &&
          budgetStatusLabel == other.budgetStatusLabel &&
          hasNextUpcomingExpense == other.hasNextUpcomingExpense &&
          nextExpenseTitle == other.nextExpenseTitle &&
          nextExpenseAmountFormatted == other.nextExpenseAmountFormatted &&
          nextExpenseDueDateFormatted == other.nextExpenseDueDateFormatted &&
          nextExpenseId == other.nextExpenseId &&
          currencySymbol == other.currencySymbol &&
          emptyExpensesLabel == other.emptyExpensesLabel &&
          emptyBudgetLabel == other.emptyBudgetLabel &&
          addExpenseLabel == other.addExpenseLabel &&
          updatedAtMillis == other.updatedAtMillis;

  @override
  int get hashCode => Object.hashAll([
    hasBudget,
    hasExpenses,
    remainingAmountFormatted,
    remainingLabel,
    totalMonthlyExpensesFormatted,
    totalMonthlyExpensesLabel,
    budgetLimitFormatted,
    budgetLimitLabel,
    spentRatio,
    spentPercentage,
    budgetStatus,
    budgetStatusLabel,
    hasNextUpcomingExpense,
    nextExpenseTitle,
    nextExpenseAmountFormatted,
    nextExpenseDueDateFormatted,
    nextExpenseId,
    currencySymbol,
    emptyExpensesLabel,
    emptyBudgetLabel,
    addExpenseLabel,
    updatedAtMillis,
  ]);
}
