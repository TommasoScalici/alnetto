import 'package:alnetto_domain/src/exceptions/domain_exception.dart';
import 'package:alnetto_domain/src/ids/category_id.dart';
import 'package:alnetto_domain/src/ids/expense_id.dart';
import 'package:alnetto_domain/src/money/currency.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/recurrence/recurrence.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';
import 'package:meta/meta.dart';

/// Immutable domain entity representing a recurring expense.
@immutable
final class Expense {
  /// Creates a validated [Expense].
  ///
  /// Normalizes [startDate] and optional [endDate] to date-only at midnight.
  /// Throws [ArgumentError] if:
  /// - [title] is blank
  /// - [amount] is not strictly positive
  /// - [endDate] is before [startDate].
  new({
    required this.id,
    required this.title,
    required this.amount,
    required this.recurrence,
    required this.categoryId,
    required DateTime startDate,
    DateTime? endDate,
    this.isPaused = false,
  }) : startDate = CalendarUtils.dateOnly(startDate),
       endDate = endDate != null ? CalendarUtils.dateOnly(endDate, asUtc: startDate.isUtc) : null {
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'Expense title cannot be empty.');
    }
    if (!amount.isPositive) {
      throw ArgumentError.value(amount, 'amount', 'Expense amount must be positive.');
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
    required this.categoryId,
    required this.startDate,
    this.endDate,
    this.isPaused = false,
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

  /// Identifier of the category this expense belongs to.
  final CategoryId categoryId;

  /// Date when the recurrence contract takes effect (normalized to midnight).
  final DateTime startDate;

  /// Optional date when the recurring expense terminates (normalized to midnight).
  final DateTime? endDate;

  /// Indicates whether the expense is temporarily suspended.
  final bool isPaused;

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

  /// Creates a modified copy of this [Expense].
  Expense copyWith({
    ExpenseId? id,
    String? title,
    Money? amount,
    Recurrence? recurrence,
    CategoryId? categoryId,
    DateTime? startDate,
    Object? endDate = _sentinel,
    bool? isPaused,
  }) {
    final effectiveEndDate = identical(endDate, _sentinel) ? this.endDate : endDate as DateTime?;

    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      recurrence: recurrence ?? this.recurrence,
      categoryId: categoryId ?? this.categoryId,
      startDate: startDate ?? this.startDate,
      endDate: effectiveEndDate,
      isPaused: isPaused ?? this.isPaused,
    );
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
          categoryId == other.categoryId &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          isPaused == other.isPaused;

  @override
  int get hashCode =>
      Object.hash(id, title, amount, recurrence, categoryId, startDate, endDate, isPaused);

  @override
  String toString() =>
      'Expense(id: $id, title: $title, amount: $amount, recurrence: $recurrence, '
      'categoryId: $categoryId, startDate: $startDate, endDate: $endDate, isPaused: $isPaused)';
}

/// Domain calculation and filter extensions on collections of [Expense].
extension ExpenseCollectionX on Iterable<Expense> {
  /// Calculates the total monthly financial equivalent for all expenses in this collection.
  ///
  /// Throws [CurrencyMismatchException] if any expense currency differs from [currency].
  Money totalMonthlyEquivalent({Currency currency = Currency.eur}) {
    return fold(Money.zero(currency), (total, expense) => total + expense.monthlyEquivalent);
  }

  /// Filters expenses that are active and effective at [date].
  Iterable<Expense> activeAt(DateTime date) => where((expense) => expense.isActiveAt(date));
}
