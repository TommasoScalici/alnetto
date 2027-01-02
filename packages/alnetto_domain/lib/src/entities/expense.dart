import 'package:alnetto_domain/src/entities/expense_icon_keys.dart';
import 'package:alnetto_domain/src/entities/expense_lifecycle.dart';
import 'package:alnetto_domain/src/entities/expense_pause_interval.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/ids/expense_id.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/recurrence/recurrence.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';
import 'package:meta/meta.dart';

export 'package:alnetto_domain/src/entities/contract_succession.dart';
export 'package:alnetto_domain/src/entities/expense_cash_flow.dart';
export 'package:alnetto_domain/src/entities/expense_collection.dart';
export 'package:alnetto_domain/src/entities/expense_icon_keys.dart';
export 'package:alnetto_domain/src/entities/expense_installments.dart';
export 'package:alnetto_domain/src/entities/expense_lifecycle.dart';
export 'package:alnetto_domain/src/entities/expense_pause_interval.dart';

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
    String? iconKey,
    List<ExpensePauseInterval> pauseIntervals = const [],
    this.previousExpenseId,
  }) : categoryIds = List.unmodifiable(categoryIds),
       pauseIntervals = List.unmodifiable(pauseIntervals),
       startDate = CalendarUtils.dateOnly(startDate),
       endDate = endDate != null ? CalendarUtils.dateOnly(endDate, asUtc: startDate.isUtc) : null,
       lastBilledDate = lastBilledDate != null
           ? CalendarUtils.dateOnly(lastBilledDate, asUtc: startDate.isUtc)
           : null,
       notes = (notes != null && notes.trim().isNotEmpty) ? notes.trim() : null,
       iconKey = _normalizeIconKey(iconKey) {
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
    if (this.iconKey != null && this.iconKey!.length > ExpenseIconKeys.maxLength) {
      throw ArgumentError.value(
        iconKey,
        'iconKey',
        'Expense iconKey cannot exceed ${ExpenseIconKeys.maxLength} characters.',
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
    this.iconKey,
    this.pauseIntervals = const [],
    this.previousExpenseId,
  }) : assert(title != '', 'Expense title cannot be empty.');

  static const Object _sentinel = Object();

  static String? _normalizeIconKey(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim().toLowerCase();
    return trimmed.isEmpty ? null : trimmed;
  }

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

  /// Optional expense-level icon key (`null` = auto-detect from title,
  /// [ExpenseIconKeys.none] = explicitly disabled, otherwise explicit icon key).
  final String? iconKey;

  /// Chronological sequence of pause periods for this expense.
  final List<ExpensePauseInterval> pauseIntervals;

  /// Optional identifier linking to the predecessor contract in a contract succession chain.
  final ExpenseId? previousExpenseId;

  /// Normalized monthly financial equivalent cost for this expense.
  Money get monthlyEquivalent => recurrence.toMonthlyEquivalent(amount);

  /// Normalized yearly financial equivalent cost for this expense without intermediate monthly rounding.
  Money get yearlyEquivalent => recurrence.toYearlyEquivalent(amount);

  /// Calculates the next due payment date strictly relative to [from].
  ///
  /// Returns `null` if the expense is paused indefinitely or if no due dates exist before or at [endDate].
  /// If a scheduled due date falls within a temporary pause interval with a defined resume date
  /// ([ExpensePauseInterval.pausedUntil]), advances the calculation to find the first due date after the pause.
  /// When [from] precedes [startDate], the calculation starts from [startDate].
  DateTime? nextDueDate({required DateTime from, bool includeToday = false}) {
    if (pauseIntervals.isEmpty && isPaused) {
      return null;
    }

    final normalizedFrom = CalendarUtils.dateOnly(from, asUtc: startDate.isUtc);
    if (endDate != null && normalizedFrom.isAfter(endDate!)) {
      return null;
    }

    var searchFrom = normalizedFrom;
    var searchIncludeToday = includeToday;

    for (var i = 0; i < 50; i++) {
      if (endDate != null && searchFrom.isAfter(endDate!)) {
        return null;
      }

      final isPriorToStart = searchFrom.isBefore(startDate);
      final effectiveFrom = isPriorToStart ? startDate : searchFrom;
      final effectiveIncludeToday = isPriorToStart || searchIncludeToday;

      final candidate = recurrence.nextDueDate(
        from: effectiveFrom,
        anchorDate: startDate,
        includeToday: effectiveIncludeToday,
      );

      if (endDate != null && candidate.isAfter(endDate!)) {
        return null;
      }

      if (!isPausedAt(candidate)) {
        return candidate;
      }

      final coveringInterval = pauseIntervals.cast<ExpensePauseInterval?>().firstWhere(
        (interval) => interval != null && interval.isPausedAt(candidate),
        orElse: () => null,
      );

      if (coveringInterval == null || coveringInterval.pausedUntil == null) {
        return null;
      }

      searchFrom = CalendarUtils.addDays(coveringInterval.pausedUntil!, 1, asUtc: startDate.isUtc);
      searchIncludeToday = true;
    }

    return null;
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
    Object? iconKey = _sentinel,
    List<ExpensePauseInterval>? pauseIntervals,
    Object? previousExpenseId = _sentinel,
  }) {
    final effectiveEndDate = identical(endDate, _sentinel) ? this.endDate : endDate as DateTime?;
    final effectiveNotes = identical(notes, _sentinel) ? this.notes : notes as String?;
    final effectiveIconKey = identical(iconKey, _sentinel) ? this.iconKey : iconKey as String?;
    final effectiveLastBilledAmount = identical(lastBilledAmount, _sentinel)
        ? this.lastBilledAmount
        : lastBilledAmount as Money?;
    final effectiveLastBilledDate = identical(lastBilledDate, _sentinel)
        ? this.lastBilledDate
        : lastBilledDate as DateTime?;
    final effectivePreviousExpenseId = identical(previousExpenseId, _sentinel)
        ? this.previousExpenseId
        : previousExpenseId as ExpenseId?;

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
      iconKey: effectiveIconKey,
      pauseIntervals: pauseIntervals ?? this.pauseIntervals,
      previousExpenseId: effectivePreviousExpenseId,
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
          notes == other.notes &&
          iconKey == other.iconKey &&
          _listEquals(pauseIntervals, other.pauseIntervals) &&
          previousExpenseId == other.previousExpenseId;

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
    iconKey,
    Object.hashAll(pauseIntervals),
    previousExpenseId,
  );

  @override
  String toString() =>
      'Expense(id: $id, title: $title, amount: $amount, recurrence: $recurrence, '
      'categoryIds: $categoryIds, startDate: $startDate, endDate: $endDate, '
      'isPaused: $isPaused, reminderEnabled: $reminderEnabled, '
      'isVariableAmount: $isVariableAmount, lastBilledAmount: $lastBilledAmount, '
      'lastBilledDate: $lastBilledDate, notes: $notes, iconKey: $iconKey, '
      'pauseIntervals: $pauseIntervals, previousExpenseId: $previousExpenseId)';
}
