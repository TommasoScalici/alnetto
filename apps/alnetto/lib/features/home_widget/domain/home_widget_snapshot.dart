import 'package:alnetto/features/home_widget/domain/home_widget_mode_metrics.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

export 'package:alnetto/features/home_widget/domain/home_widget_mode_metrics.dart';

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
    required this.expensesPrefixLabel,
    required this.nextDueLabel,
    required this.noUpcomingExpenseLabel,
    required this.accrualModeLabel,
    required this.accrualModeShortLabel,
    required this.cashFlowModeLabel,
    required this.cashFlowModeShortLabel,
    this.nextExpenseTitle,
    this.nextExpenseAmountFormatted,
    this.nextExpenseDueDateFormatted,
    this.nextExpenseId,
    this.cashFlowMetrics,
  });

  /// Factory creating a dual-mode snapshot (`accrual` + `cashFlow`) directly from domain entities.
  factory HomeWidgetSnapshot.fromDomain({
    required Money totalMonthlyExpenses,
    required bool hasExpenses,
    required String locale,
    required AppLocalizations l10n,
    required DateTime now,
    MonthlyIncome? monthlyIncome,
    SafeToSpendStatus? safeToSpendStatus,
    Money? cashFlowTotalExpenses,
    SafeToSpendStatus? cashFlowSafeToSpendStatus,
    Expense? nextExpense,
  }) {
    final hasEffectiveIncome = monthlyIncome != null && monthlyIncome.hasIncome;
    final benchmarkAmount = hasEffectiveIncome ? monthlyIncome.effectiveIncome : null;
    final hasBudgetOrIncome = benchmarkAmount != null;

    final accrualMetrics = HomeWidgetModeMetrics.fromDomain(
      totalExpenses: totalMonthlyExpenses,
      benchmarkAmount: benchmarkAmount,
      safeToSpendStatus: safeToSpendStatus,
      locale: locale,
      l10n: l10n,
    );
    final cashFlowMetrics = cashFlowTotalExpenses != null
        ? HomeWidgetModeMetrics.fromDomain(
            totalExpenses: cashFlowTotalExpenses,
            benchmarkAmount: benchmarkAmount,
            safeToSpendStatus: cashFlowSafeToSpendStatus,
            locale: locale,
            l10n: l10n,
          )
        : accrualMetrics;

    final budgetLimitFormatted = benchmarkAmount != null
        ? CurrencyFormatter.format(benchmarkAmount, locale: locale)
        : '—';

    final hasNext = nextExpense != null;
    String? nextTitle;
    String? nextAmount;
    String? nextDueDate;
    String? nextId;

    if (nextExpense != null) {
      nextTitle = nextExpense.title;
      nextId = nextExpense.id.value;

      final dueDate = nextExpense.nextDueDate(from: now, includeToday: true);
      final displayAmount =
          nextExpense.isVariableAmount &&
              dueDate != null &&
              nextExpense.hasBillForMonth(dueDate.year, dueDate.month) &&
              nextExpense.lastBilledAmount != null
          ? nextExpense.lastBilledAmount!
          : nextExpense.amount;
      nextAmount = CurrencyFormatter.format(displayAmount, locale: locale);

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
    }

    return HomeWidgetSnapshot(
      hasBudget: hasBudgetOrIncome,
      hasExpenses: hasExpenses,
      remainingAmountFormatted: accrualMetrics.remainingAmountFormatted,
      remainingLabel: l10n.homeWidgetRemainingLabel,
      totalMonthlyExpensesFormatted: accrualMetrics.totalMonthlyExpensesFormatted,
      totalMonthlyExpensesLabel: l10n.homeWidgetExpensesLabel,
      budgetLimitFormatted: budgetLimitFormatted,
      budgetLimitLabel: l10n.homeWidgetBudgetLabel,
      spentRatio: accrualMetrics.spentRatio,
      spentPercentage: accrualMetrics.spentPercentage,
      budgetStatus: accrualMetrics.budgetStatus,
      budgetStatusLabel: accrualMetrics.budgetStatusLabel,
      hasNextUpcomingExpense: hasNext,
      nextExpenseTitle: nextTitle,
      nextExpenseAmountFormatted: nextAmount,
      nextExpenseDueDateFormatted: nextDueDate,
      nextExpenseId: nextId,
      currencySymbol: totalMonthlyExpenses.currency.symbol,
      emptyExpensesLabel: l10n.homeWidgetEmptyExpenses,
      emptyBudgetLabel: l10n.homeWidgetEmptyBudget,
      addExpenseLabel: l10n.homeWidgetAddExpenseTooltip,
      updatedAtMillis: now.millisecondsSinceEpoch,
      cashFlowMetrics: cashFlowMetrics,
      expensesPrefixLabel: l10n.homeWidgetExpensesPrefix,
      nextDueLabel: l10n.homeWidgetNextDueLabel,
      noUpcomingExpenseLabel: l10n.homeWidgetNoUpcomingExpense,
      accrualModeLabel: l10n.homeWidgetModeAccrualLabel,
      accrualModeShortLabel: l10n.homeWidgetModeAccrualShort,
      cashFlowModeLabel: l10n.homeWidgetModeCashFlowLabel,
      cashFlowModeShortLabel: l10n.homeWidgetModeCashFlowShort,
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

  /// Formatted localized monthly expense total (accrual).
  final String totalMonthlyExpensesFormatted;

  /// Localized label for total monthly expenses.
  final String totalMonthlyExpensesLabel;

  /// Formatted localized budget limit.
  final String budgetLimitFormatted;

  /// Localized label for budget limit.
  final String budgetLimitLabel;

  /// Spent fraction between 0.0 and 1.0 for progress indicators (accrual).
  final double spentRatio;

  /// Spent percentage (0 to 100+) for accrual mode.
  final int spentPercentage;

  /// Machine-readable budget status key (`under_budget`, `near_limit`, `over_budget`, `no_budget`).
  final String budgetStatus;

  /// Human-readable localized budget status label (accrual).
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

  /// Optional cash-flow mode metrics serialized alongside accrual metrics for 0 ms mode switching.
  final HomeWidgetModeMetrics? cashFlowMetrics;

  /// Localized prefix for the compact expenses summary (e.g. `Spese` / `Expenses`).
  final String expensesPrefixLabel;

  /// Localized header for the next upcoming expense card.
  final String nextDueLabel;

  /// Localized message shown when there is no upcoming expense.
  final String noUpcomingExpenseLabel;

  /// Localized full label for accrual mode (4x2 pill).
  final String accrualModeLabel;

  /// Localized short label for accrual mode (2x2 inline header).
  final String accrualModeShortLabel;

  /// Localized full label for cash-flow mode (4x2 pill).
  final String cashFlowModeLabel;

  /// Localized short label for cash-flow mode (2x2 inline header).
  final String cashFlowModeShortLabel;

  HomeWidgetModeMetrics get _effectiveCashFlowMetrics =>
      cashFlowMetrics ??
      HomeWidgetModeMetrics(
        remainingAmountFormatted: remainingAmountFormatted,
        totalMonthlyExpensesFormatted: totalMonthlyExpensesFormatted,
        spentRatio: spentRatio,
        spentPercentage: spentPercentage,
        budgetStatus: budgetStatus,
        budgetStatusLabel: budgetStatusLabel,
      );

  /// Converts the snapshot into key-value map for `home_widget` SharedPreferences persistence.
  Map<String, Object?> toWidgetData() {
    final cashFlow = _effectiveCashFlowMetrics;
    return <String, Object?>{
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
      'expenses_prefix': expensesPrefixLabel,
      'next_due_label': nextDueLabel,
      'no_upcoming_expense_label': noUpcomingExpenseLabel,
      'mode_accrual_label': accrualModeLabel,
      'mode_accrual_short_label': accrualModeShortLabel,
      'mode_cash_flow_label': cashFlowModeLabel,
      'mode_cash_flow_short_label': cashFlowModeShortLabel,
      'cash_flow_remaining_amount': cashFlow.remainingAmountFormatted,
      'cash_flow_total_expenses': cashFlow.totalMonthlyExpensesFormatted,
      'cash_flow_spent_ratio': cashFlow.spentRatio,
      'cash_flow_spent_percentage': cashFlow.spentPercentage,
      'cash_flow_budget_status': cashFlow.budgetStatus,
      'cash_flow_budget_status_label': cashFlow.budgetStatusLabel,
    };
  }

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
          updatedAtMillis == other.updatedAtMillis &&
          cashFlowMetrics == other.cashFlowMetrics &&
          expensesPrefixLabel == other.expensesPrefixLabel &&
          nextDueLabel == other.nextDueLabel &&
          noUpcomingExpenseLabel == other.noUpcomingExpenseLabel &&
          accrualModeLabel == other.accrualModeLabel &&
          accrualModeShortLabel == other.accrualModeShortLabel &&
          cashFlowModeLabel == other.cashFlowModeLabel &&
          cashFlowModeShortLabel == other.cashFlowModeShortLabel;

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
    cashFlowMetrics,
    expensesPrefixLabel,
    nextDueLabel,
    noUpcomingExpenseLabel,
    accrualModeLabel,
    accrualModeShortLabel,
    cashFlowModeLabel,
    cashFlowModeShortLabel,
  ]);
}
