import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/ids/expense_id.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/recurrence/recurrence.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';
import 'package:meta/meta.dart';

export 'package:alnetto_domain/src/entities/expense_cash_flow.dart';
export 'package:alnetto_domain/src/entities/expense_collection.dart';

/// Immutable domain entity representing a recurring expense.
@immutable
final class Expense {
  /// Creates a validated [Expense].
  ///
  /// Normalizes [startDate], optional [endDate], and optional [lastBilledDate] to date-only at midnight.
  /// Throws [ArgumentError] if:
  /// - [title] is blank
  /// - [amount] is not strictly positive
  /// - [categoryIds] is empty or contains duplicate categories
  /// - [endDate] is before [startDate]
  /// - [lastBilledAmount] has mismatched currency or is negative.
  new({
    required this.id,
    required this.title,
    required this.amount,
    required this.recurrence,
    required List<CategoryId> categoryIds,
    required DateTime startDate,
    DateTime? endDate,
    this.isPaused = false,
    this.reminderEnabled = true,
    this.isVariableAmount = false,
    this.lastBilledAmount,
    DateTime? lastBilledDate,
    String? notes,
  }) : categoryIds = List.unmodifiable(categoryIds),
       startDate = CalendarUtils.dateOnly(startDate),
       endDate = endDate != null ? CalendarUtils.dateOnly(endDate, asUtc: startDate.isUtc) : null,
       lastBilledDate = lastBilledDate != null
           ? CalendarUtils.dateOnly(lastBilledDate, asUtc: startDate.isUtc)
           : null,
       notes = (notes != null && notes.trim().isNotEmpty) ? notes.trim() : null {
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'Expense title cannot be empty.');
    }
    if (!amount.isPositive) {
      throw ArgumentError.value(amount, 'amount', 'Expense amount must be positive.');
    }
    if (this.categoryIds.isEmpty) {
      throw ArgumentError.value(
        categoryIds,
        'categoryIds',
        'Expense must have at least one category.',
      );
    }
    if (this.categoryIds.toSet().length != this.categoryIds.length) {
      throw ArgumentError.value(
        categoryIds,
        'categoryIds',
        'Expense categoryIds must not contain duplicate categories.',
      );
    }
    if (this.endDate != null && this.endDate!.isBefore(this.startDate)) {
      throw ArgumentError.value(
        endDate,
        'endDate',
        'Expense end date cannot be before start date.',
      );
    }
    if (lastBilledAmount != null) {
      if (lastBilledAmount!.currency != amount.currency) {
        throw ArgumentError.value(
          lastBilledAmount,
          'lastBilledAmount',
          'lastBilledAmount currency must match expense amount currency.',
        );
      }
      if (lastBilledAmount!.isNegative) {
        throw ArgumentError.value(
          lastBilledAmount,
          'lastBilledAmount',
          'lastBilledAmount cannot be negative.',
        );
      }
    }
  }

  /// Creates an [Expense] without runtime validation for fixtures and seed data.
  const new fromTrusted({
    required this.id,
    required this.title,
    required this.amount,
    required this.recurrence,
    required this.categoryIds,
    required this.startDate,
    this.endDate,
    this.isPaused = false,
    this.reminderEnabled = true,
    this.isVariableAmount = false,
    this.lastBilledAmount,
    this.lastBilledDate,
    this.notes,
  }) : assert(title != '', 'Expense title cannot be empty.');

  static const Object _sentinel = Object();

  /// Unique identifier of the expense.
  final ExpenseId id;

  /// Human-readable title or label of the expense.
  final String title;

  /// Monetary cost per recurrence cycle.
  final Money amount;

  /// Cadence rule defining how frequently the expense recurs.
  final Recurrence recurrence;

  /// Ordered list of categories this expense belongs to.
  ///
  /// The list is guaranteed to be non-empty and unmodifiable.
  final List<CategoryId> categoryIds;

  /// Primary category used for 100% macro statistical partitioning.
  ///
  /// Corresponds to the first element in [categoryIds].
  CategoryId get primaryCategory => categoryIds.first;

  /// Secondary categories (tags) used for context, analytics gauges, and search filtering.
  Iterable<CategoryId> get secondaryCategories => categoryIds.skip(1);

  /// Determines whether this expense is tagged with the given [categoryId].
  bool hasCategory(CategoryId categoryId) => categoryIds.contains(categoryId);

  /// Date when the recurrence contract takes effect (normalized to midnight).
  final DateTime startDate;

  /// Optional date when the recurring expense terminates (normalized to midnight).
  final DateTime? endDate;

  /// Indicates whether the expense is temporarily suspended.
  final bool isPaused;

  /// Indicates whether upcoming deadline notifications are enabled for this specific expense.
  final bool reminderEnabled;

  /// Whether the recurring expense has a variable/floating amount (e.g. utility bills).
  final bool isVariableAmount;

  /// Optional amount of the last received bill.
  final Money? lastBilledAmount;

  /// Optional date of the last received bill (normalized to midnight).
  final DateTime? lastBilledDate;

  /// Optional free-text notes or contract details.
  final String? notes;

  /// Normalized monthly financial equivalent cost for this expense.
  Money get monthlyEquivalent => recurrence.toMonthlyEquivalent(amount);

  /// Determines whether the expense has terminated on or prior to [date].
  bool isEndedAt(DateTime date) {
    if (endDate == null) {
      return false;
    }
    final normalized = CalendarUtils.dateOnly(date, asUtc: startDate.isUtc);
    return normalized.isAfter(endDate!);
  }

  /// Determines whether the expense contract is scheduled in the future relative to [date].
  bool isUpcomingAt(DateTime date) {
    final normalized = CalendarUtils.dateOnly(date, asUtc: startDate.isUtc);
    return normalized.isBefore(startDate);
  }

  /// Determines whether the expense is active and effective at [date].
  ///
  /// Returns `false` if [isPaused] is `true`, if [date] precedes [startDate],
  /// or if [date] exceeds [endDate].
  bool isActiveAt(DateTime date) => !isPaused && !isUpcomingAt(date) && !isEndedAt(date);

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

  /// Determines whether the expense is due and debited in the month of [date] on or prior to [date].
  bool isDebitedAt(DateTime date) {
    if (isPaused) return false;
    return recurrence.isDueOrPastInMonth(date, startDate: startDate, endDate: endDate);
  }

  /// Calculates the next due payment date strictly relative to [from].
  ///
  /// Returns `null` if [isPaused] is `true` or if no due dates exist before or at [endDate].
  /// When [from] precedes [startDate], the calculation starts from [startDate].
  DateTime? nextDueDate({required DateTime from, bool includeToday = false}) {
    if (isPaused) {
      return null;
    }

    final normalizedFrom = CalendarUtils.dateOnly(from, asUtc: startDate.isUtc);
    if (endDate != null && normalizedFrom.isAfter(endDate!)) {
      return null;
    }

    final isPriorToStart = normalizedFrom.isBefore(startDate);
    final effectiveFrom = isPriorToStart ? startDate : normalizedFrom;
    final effectiveIncludeToday = isPriorToStart || includeToday;

    final next = recurrence.nextDueDate(
      from: effectiveFrom,
      anchorDate: startDate,
      includeToday: effectiveIncludeToday,
    );

    if (endDate != null && next.isAfter(endDate!)) {
      return null;
    }

    return next;
  }

  /// Whether this recurring expense follows a non-monthly cadence (e.g. [EveryNMonths] or [Yearly]).
  bool get isNonMonthly => recurrence is EveryNMonths || recurrence is Yearly;

  /// Creates a modified copy of this [Expense].
  Expense copyWith({
    ExpenseId? id,
    String? title,
    Money? amount,
    Recurrence? recurrence,
    List<CategoryId>? categoryIds,
    DateTime? startDate,
    Object? endDate = _sentinel,
    bool? isPaused,
    bool? reminderEnabled,
    bool? isVariableAmount,
    Object? lastBilledAmount = _sentinel,
    Object? lastBilledDate = _sentinel,
    Object? notes = _sentinel,
  }) {
    final effectiveEndDate = identical(endDate, _sentinel) ? this.endDate : endDate as DateTime?;
    final effectiveNotes = identical(notes, _sentinel) ? this.notes : notes as String?;
    final effectiveLastBilledAmount = identical(lastBilledAmount, _sentinel)
        ? this.lastBilledAmount
        : lastBilledAmount as Money?;
    final effectiveLastBilledDate = identical(lastBilledDate, _sentinel)
        ? this.lastBilledDate
        : lastBilledDate as DateTime?;

    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      recurrence: recurrence ?? this.recurrence,
      categoryIds: categoryIds ?? this.categoryIds,
      startDate: startDate ?? this.startDate,
      endDate: effectiveEndDate,
      isPaused: isPaused ?? this.isPaused,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      isVariableAmount: isVariableAmount ?? this.isVariableAmount,
      lastBilledAmount: effectiveLastBilledAmount,
      lastBilledDate: effectiveLastBilledDate,
      notes: effectiveNotes,
    );
  }

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (identical(a, b)) {
      return true;
    }
    if (a.length != b.length) {
      return false;
    }
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }
    return true;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Expense &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          amount == other.amount &&
          recurrence == other.recurrence &&
          _listEquals(categoryIds, other.categoryIds) &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          isPaused == other.isPaused &&
          reminderEnabled == other.reminderEnabled &&
          isVariableAmount == other.isVariableAmount &&
          lastBilledAmount == other.lastBilledAmount &&
          lastBilledDate == other.lastBilledDate &&
          notes == other.notes;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    amount,
    recurrence,
    Object.hashAll(categoryIds),
    startDate,
    endDate,
    isPaused,
    reminderEnabled,
    isVariableAmount,
    lastBilledAmount,
    lastBilledDate,
    notes,
  );

  @override
  String toString() =>
      'Expense(id: $id, title: $title, amount: $amount, recurrence: $recurrence, '
      'categoryIds: $categoryIds, startDate: $startDate, endDate: $endDate, '
      'isPaused: $isPaused, reminderEnabled: $reminderEnabled, '
      'isVariableAmount: $isVariableAmount, lastBilledAmount: $lastBilledAmount, '
      'lastBilledDate: $lastBilledDate, notes: $notes)';
}
