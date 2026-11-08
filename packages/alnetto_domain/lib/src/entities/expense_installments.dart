import 'package:alnetto_domain/src/entities/expense.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';

/// Extension providing installment commitment and progress calculations on [Expense].
extension ExpenseInstallmentsX on Expense {
  /// Total scheduled installment occurrences, or `null` if the expense recurs indefinitely.
  int? get totalInstallments => endDate == null
      ? null
      : recurrence.occurrencesBetween(startDate: startDate, endDate: endDate!);

  /// Number of completed installments on or before [date].
  int completedInstallmentsAt(DateTime date) {
    final normalized = CalendarUtils.dateOnly(date, asUtc: startDate.isUtc);
    if (normalized.isBefore(startDate)) return 0;
    final limit = endDate != null && normalized.isAfter(endDate!) ? endDate! : normalized;
    return recurrence.occurrencesBetween(startDate: startDate, endDate: limit);
  }

  /// Completion progress ratio (0.0 to 1.0) of installments at [date], or `null` if indefinite.
  double? installmentProgressAt(DateTime date) {
    final total = totalInstallments;
    if (total == null || total == 0) return null;
    return (completedInstallmentsAt(date) / total).clamp(0.0, 1.0);
  }

  /// Total contractual commitment amount across all installments, or `null` if indefinite.
  Money? get totalContractAmount {
    final total = totalInstallments;
    return total == null ? null : amount * total;
  }
}
