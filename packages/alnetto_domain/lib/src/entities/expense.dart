import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/ids/expense_id.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/recurrence/recurrence.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';
import 'package:meta/meta.dart';

export 'package:alnetto_domain/src/entities/expense_collection.dart';

/// Immutable domain entity representing a recurring expense.
@immutable
final class Expense {
  /// Creates a validated [Expense].
  ///
  /// Normalizes [startDate] and optional [endDate] to date-only at midnight.
  /// Throws [ArgumentError] if:
  /// - [title] is blank
  /// - [amount] is not strictly positive
  /// - [categoryIds] is empty or contains duplicate categories
  /// - [endDate] is before [startDate].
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
    String? notes,
  }) : categoryIds = List.unmodifiable(categoryIds),
       startDate = CalendarUtils.dateOnly(startDate),
       endDate = endDate != null ? CalendarUtils.dateOnly(endDate, asUtc: startDate.isUtc) : null,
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

  /// Number of scheduled billing occurrences falling strictly within [month] (1-12) of [year].
  ///
  /// Returns `0` if [isPaused] is `true`, or if [year]/[month] falls entirely before [startDate]
  /// or after [endDate].
  int occurrencesInMonth(int year, int month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Month must be between 1 and 12.');
    }
    if (isPaused) {
      return 0;
    }

    final isUtc = startDate.isUtc;
    final monthStart = isUtc ? DateTime.utc(year, month) : DateTime(year, month);
    final lastDay = CalendarUtils.daysInMonth(year, month);
    final monthEnd = isUtc ? DateTime.utc(year, month, lastDay) : DateTime(year, month, lastDay);

    if (monthEnd.isBefore(startDate) || (endDate != null && monthStart.isAfter(endDate!))) {
      return 0;
    }

    final effectiveStart = startDate.isAfter(monthStart) ? startDate : monthStart;
    final effectiveEnd = (endDate != null && endDate!.isBefore(monthEnd)) ? endDate! : monthEnd;
    if (effectiveEnd.isBefore(effectiveStart)) {
      return 0;
    }

    final firstDue = nextDueDate(from: effectiveStart, includeToday: true);
    if (firstDue == null || firstDue.isAfter(effectiveEnd)) {
      return 0;
    }

    return switch (recurrence) {
      Weekly() => 1 + (effectiveEnd.difference(firstDue).inDays ~/ 7),
      Monthly() || EveryNMonths() || Yearly() => 1,
    };
  }

  /// Total actual cash outflow billed in [month] (1-12) of [year].
  Money cashOutflowInMonth(int year, int month) {
    final count = occurrencesInMonth(year, month);
    return count == 0 ? Money.zero(amount.currency) : amount * count;
  }

  /// Number of scheduled billing occurrences falling strictly within the month of [date]
  /// on or prior to [date].
  ///
  /// Returns `0` if [isPaused] is `true`, or if [date] falls before [startDate]
  /// or after [endDate].
  int occurrencesDebitedInMonth(DateTime date) {
    if (isPaused) {
      return 0;
    }

    final isUtc = startDate.isUtc;
    final normalizedDate = CalendarUtils.dateOnly(date, asUtc: isUtc);
    final monthStart = isUtc
        ? DateTime.utc(normalizedDate.year, normalizedDate.month)
        : DateTime(normalizedDate.year, normalizedDate.month);

    if (normalizedDate.isBefore(startDate) || (endDate != null && monthStart.isAfter(endDate!))) {
      return 0;
    }

    final effectiveStart = startDate.isAfter(monthStart) ? startDate : monthStart;
    final effectiveEnd = (endDate != null && endDate!.isBefore(normalizedDate))
        ? endDate!
        : normalizedDate;
    if (effectiveEnd.isBefore(effectiveStart)) {
      return 0;
    }

    final firstDue = nextDueDate(from: effectiveStart, includeToday: true);
    if (firstDue == null || firstDue.isAfter(effectiveEnd)) {
      return 0;
    }

    return switch (recurrence) {
      Weekly() => 1 + (effectiveEnd.difference(firstDue).inDays ~/ 7),
      Monthly() || EveryNMonths() || Yearly() => 1,
    };
  }

  /// Total actual cash outflow billed in the month of [date] on or prior to [date].
  Money cashDebitedInMonth(DateTime date) {
    final count = occurrencesDebitedInMonth(date);
    return count == 0 ? Money.zero(amount.currency) : amount * count;
  }

  /// Total scheduled cash outflow in the month of [date] remaining pending debit after [date].
  Money cashRemainingInMonth(DateTime date) {
    final total = cashOutflowInMonth(date.year, date.month);
    final debited = cashDebitedInMonth(date);
    return total - debited;
  }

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
    Object? notes = _sentinel,
  }) {
    final effectiveEndDate = identical(endDate, _sentinel) ? this.endDate : endDate as DateTime?;
    final effectiveNotes = identical(notes, _sentinel) ? this.notes : notes as String?;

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
    notes,
  );

  @override
  String toString() =>
      'Expense(id: $id, title: $title, amount: $amount, recurrence: $recurrence, '
      'categoryIds: $categoryIds, startDate: $startDate, endDate: $endDate, '
      'isPaused: $isPaused, reminderEnabled: $reminderEnabled, notes: $notes)';
}
