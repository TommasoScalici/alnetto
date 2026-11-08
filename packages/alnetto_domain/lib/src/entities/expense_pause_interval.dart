import 'package:alnetto_domain/src/ids/expense_id.dart';
import 'package:alnetto_domain/src/ids/expense_pause_interval_id.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';
import 'package:meta/meta.dart';

/// Immutable domain entity representing a formal temporal pause interval for a recurring expense.
///
/// Preserves contractual and historical integrity across months by defining
/// exact date boundaries when the expense billing was (or is) suspended.
@immutable
final class ExpensePauseInterval {
  /// Creates a validated [ExpensePauseInterval].
  ///
  /// Normalizes [pausedFrom] and optional [pausedUntil] to date-only at midnight.
  /// Throws [ArgumentError] if [pausedUntil] is before [pausedFrom].
  new({
    required this.id,
    required this.expenseId,
    required DateTime pausedFrom,
    required this.createdAt,
    DateTime? pausedUntil,
  }) : pausedFrom = CalendarUtils.dateOnly(pausedFrom),
       pausedUntil = pausedUntil != null
           ? CalendarUtils.dateOnly(pausedUntil, asUtc: pausedFrom.isUtc)
           : null {
    if (this.pausedUntil != null && this.pausedUntil!.isBefore(this.pausedFrom)) {
      throw ArgumentError.value(
        pausedUntil,
        'pausedUntil',
        'pausedUntil date cannot be before pausedFrom date.',
      );
    }
  }

  /// Creates an [ExpensePauseInterval] without validation for fixtures and trusted sources.
  const new fromTrusted({
    required this.id,
    required this.expenseId,
    required this.pausedFrom,
    required this.createdAt,
    this.pausedUntil,
  });

  /// Unique identifier of the pause interval.
  final ExpensePauseIntervalId id;

  /// Identifier of the associated expense.
  final ExpenseId expenseId;

  /// Start date of the pause interval (inclusive, normalized to midnight).
  final DateTime pausedFrom;

  /// Optional scheduled resumption date of the pause interval (inclusive, normalized to midnight).
  ///
  /// When `null`, the expense is paused indefinitely until explicitly resumed.
  final DateTime? pausedUntil;

  /// Timestamp when this pause record was created.
  final DateTime createdAt;

  /// Determines whether this pause interval is indefinite without a scheduled resumption date.
  bool get isIndefinite => pausedUntil == null;

  /// Determines whether this pause interval has been closed with an explicit end date.
  bool get isClosed => pausedUntil != null;

  /// Determines whether [date] falls strictly within this pause window.
  bool isPausedAt(DateTime date) {
    final normalized = CalendarUtils.dateOnly(date, asUtc: pausedFrom.isUtc);
    final isAfterStart = !normalized.isBefore(pausedFrom);
    final isBeforeEnd = pausedUntil == null || !normalized.isAfter(pausedUntil!);
    return isAfterStart && isBeforeEnd;
  }

  /// Creates a copy of this [ExpensePauseInterval] with updated fields.
  ExpensePauseInterval copyWith({
    ExpensePauseIntervalId? id,
    ExpenseId? expenseId,
    DateTime? pausedFrom,
    DateTime? Function()? pausedUntil,
    DateTime? createdAt,
  }) {
    return ExpensePauseInterval(
      id: id ?? this.id,
      expenseId: expenseId ?? this.expenseId,
      pausedFrom: pausedFrom ?? this.pausedFrom,
      pausedUntil: pausedUntil != null ? pausedUntil() : this.pausedUntil,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpensePauseInterval &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          expenseId == other.expenseId &&
          pausedFrom == other.pausedFrom &&
          pausedUntil == other.pausedUntil &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(id, expenseId, pausedFrom, pausedUntil, createdAt);

  @override
  String toString() =>
      'ExpensePauseInterval(id: $id, expenseId: $expenseId, '
      'pausedFrom: $pausedFrom, pausedUntil: $pausedUntil, createdAt: $createdAt)';
}
