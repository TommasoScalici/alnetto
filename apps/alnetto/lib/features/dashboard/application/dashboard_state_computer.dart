import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Computes [DashboardState] deterministically from domain entity snapshots.
DashboardState computeDashboardState({
  required MonthlyIncome? income,
  required List<Expense> expenses,
  required List<Category> categories,
  required DateTime now,
  required DateTime? selectedDate,
  required DashboardDisplayMode displayMode,
  required int upcomingWindowDays,
}) {
  final isCurrent =
      selectedDate == null || (selectedDate.year == now.year && selectedDate.month == now.month);

  final currentMonthStart = DateTime(now.year, now.month);
  final isFuture = !isCurrent && selectedDate.isAfter(currentMonthStart);

  final DateTime summaryEvalDate;
  final DateTime upcomingEvalDate;
  if (isCurrent) {
    summaryEvalDate = now;
    upcomingEvalDate = now;
  } else {
    final lastDay = CalendarUtils.daysInMonth(selectedDate.year, selectedDate.month);
    if (selectedDate.isBefore(currentMonthStart)) {
      summaryEvalDate = DateTime(selectedDate.year, selectedDate.month, lastDay, 23, 59, 59);
      upcomingEvalDate = summaryEvalDate;
    } else {
      summaryEvalDate = DateTime(selectedDate.year, selectedDate.month, lastDay);
      upcomingEvalDate = DateTime(selectedDate.year, selectedDate.month);
    }
  }

  final accrualSummary = MonthlyFinancialSummary.compute(
    expenses: expenses,
    mode: DashboardDisplayMode.accrual,
    evalDate: summaryEvalDate,
    income: income,
    isFutureMonth: isFuture,
  );

  final cashFlowSummary = MonthlyFinancialSummary.compute(
    expenses: expenses,
    mode: DashboardDisplayMode.cashFlow,
    evalDate: summaryEvalDate,
    income: income,
    isFutureMonth: isFuture,
  );

  final candidateExpenses = [
    for (final e in expenses)
      if (!e.isPausedAt(upcomingEvalDate) && !e.isEndedAt(upcomingEvalDate))
        (expense: e, nextDueDate: e.nextDueDate(from: upcomingEvalDate, includeToday: true)),
  ];

  final sortedCandidates =
      [
        for (final item in candidateExpenses)
          if (item.nextDueDate != null) item,
      ]..sort((a, b) {
        final cmp = a.nextDueDate!.compareTo(b.nextDueDate!);
        return cmp != 0 ? cmp : a.expense.id.value.compareTo(b.expense.id.value);
      });

  final activeExpenseCount = sortedCandidates.length;
  final nextScheduledExpense = sortedCandidates.isNotEmpty ? sortedCandidates.first.expense : null;
  final nextScheduledDueDate = sortedCandidates.isNotEmpty
      ? sortedCandidates.first.nextDueDate
      : null;

  final evalDay = CalendarUtils.dateOnly(upcomingEvalDate);
  final windowCutoff = evalDay.add(Duration(days: upcomingWindowDays));

  final upcomingExpenses = [
    for (final item in sortedCandidates)
      if (isCurrent
          ? !CalendarUtils.dateOnly(item.nextDueDate!).isAfter(windowCutoff)
          : (item.nextDueDate!.year == selectedDate.year &&
                item.nextDueDate!.month == selectedDate.month))
        item.expense,
  ];

  Money? upcomingTotalAmount;
  if (upcomingExpenses.isNotEmpty) {
    final firstCurrency = upcomingExpenses.first.amount.currency;
    final sameCurrency = upcomingExpenses.every((e) => e.amount.currency == firstCurrency);
    if (sameCurrency) {
      final sumCents = upcomingExpenses.fold<int>(0, (sum, e) => sum + e.amount.minorUnits);
      upcomingTotalAmount = Money.fromCents(sumCents, firstCurrency);
    }
  }

  return DashboardState(
    referenceDate: upcomingEvalDate,
    displayMode: displayMode,
    isCurrentMonth: isCurrent,
    monthlyIncome: income,
    upcomingWindowDays: upcomingWindowDays,
    upcomingTotalAmount: upcomingTotalAmount,
    activeExpenseCount: activeExpenseCount,
    nextScheduledExpense: nextScheduledExpense,
    nextScheduledDueDate: nextScheduledDueDate,
    accrualTotalExpenses: accrualSummary.totalExpenses,
    accrualDebitedThisMonth: accrualSummary.debitedExpenses,
    accrualRemainingThisMonth: accrualSummary.remainingExpenses,
    accrualSafeToSpendStatus: accrualSummary.safeToSpendStatus,
    cashFlowTotalExpenses: cashFlowSummary.totalExpenses,
    cashFlowDebitedThisMonth: cashFlowSummary.debitedExpenses,
    cashFlowRemainingThisMonth: cashFlowSummary.remainingExpenses,
    cashFlowSafeToSpendStatus: cashFlowSummary.safeToSpendStatus,
    upcomingExpenses: upcomingExpenses,
    allExpenses: expenses,
    categoriesById: {for (final c in categories) c.id: c},
  );
}
