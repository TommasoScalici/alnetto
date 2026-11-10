import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart' hide Category;

/// Immutable presentation state representing all details of a single [Expense].
@immutable
final class ExpenseDetailState {
  /// Creates an [ExpenseDetailState].
  ExpenseDetailState({
    required this.expense,
    required this.primaryCategory,
    required List<Category> secondaryCategories,
    required this.now,
  }) : secondaryCategories = List.unmodifiable(secondaryCategories);

  /// The persisted expense entity.
  final Expense expense;

  /// The primary category entity, if found in store.
  final Category? primaryCategory;

  /// Ordered list of secondary category entities (tags).
  final List<Category> secondaryCategories;

  /// Reference date for temporal evaluation.
  final DateTime now;

  /// Monetary cost per recurrence cycle.
  Money get amount => expense.amount;

  /// Normalized monthly financial equivalent cost.
  Money get monthlyEquivalent => expense.monthlyEquivalent;

  /// Recurrence periodicity rule.
  Recurrence get recurrence => expense.recurrence;

  /// Whether the expense is temporarily suspended at [now].
  bool get isPaused => expense.isPausedAt(now);

  /// Whether the expense contract has reached its termination date on or before [now].
  bool get isEnded => expense.isEndedAt(now);

  /// Contract start date.
  DateTime get startDate => expense.startDate;

  /// Optional contract expiration or loan termination date.
  DateTime? get endDate => expense.endDate;

  /// Optional contract notes and free-text details.
  String? get notes => expense.notes;

  /// Whether this expense is a finite installment or loan plan.
  bool get isInstallment => !isEnded && expense.endDate != null;

  /// Total scheduled installment occurrences, or `null` if indefinite.
  int? get totalInstallments => expense.totalInstallments;

  /// Number of completed installments at [now].
  int get completedInstallments => expense.completedInstallmentsAt(now);

  /// Number of pending installments remaining, or 0 if indefinite.
  int get remainingInstallments => totalInstallments != null
      ? (totalInstallments! - completedInstallments).clamp(0, totalInstallments!)
      : 0;

  /// Completion progress ratio (0.0 to 1.0) of installments at [now].
  double? get installmentProgress => expense.installmentProgressAt(now);

  /// Total contractual commitment amount across all installments.
  Money? get totalContractAmount => expense.totalContractAmount;

  /// Next calculated payment due date relative to [now].
  DateTime? get nextDueDate => expense.nextDueDate(from: now, includeToday: true);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseDetailState &&
          runtimeType == other.runtimeType &&
          expense == other.expense &&
          primaryCategory == other.primaryCategory &&
          now == other.now &&
          listEquals(secondaryCategories, other.secondaryCategories);

  @override
  int get hashCode =>
      Object.hash(expense, primaryCategory, now, Object.hashAll(secondaryCategories));
}
