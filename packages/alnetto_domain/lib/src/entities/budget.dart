import 'package:alnetto_domain/src/ids/budget_id.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/time/calendar_utils.dart';
import 'package:meta/meta.dart';

/// Immutable domain entity representing an overall or category-level budget limit.
@immutable
final class Budget {
  /// Creates a validated [Budget].
  ///
  /// Normalizes [effectiveFrom] and optional [effectiveTo] to date-only at midnight.
  /// Throws [ArgumentError] if:
  /// - [monthlyLimit] is negative
  /// - [effectiveTo] precedes [effectiveFrom].
  new({
    required this.id,
    required this.monthlyLimit,
    required DateTime effectiveFrom,
    DateTime? effectiveTo,
  }) : effectiveFrom = CalendarUtils.dateOnly(effectiveFrom),
       effectiveTo = effectiveTo != null
           ? CalendarUtils.dateOnly(effectiveTo, asUtc: effectiveFrom.isUtc)
           : null {
    if (monthlyLimit.isNegative) {
      throw ArgumentError.value(
        monthlyLimit,
        'monthlyLimit',
        'Budget monthly limit cannot be negative.',
      );
    }
    if (this.effectiveTo != null && this.effectiveTo!.isBefore(this.effectiveFrom)) {
      throw ArgumentError.value(
        effectiveTo,
        'effectiveTo',
        'Budget effectiveTo cannot be before effectiveFrom.',
      );
    }
  }

  /// Creates a [Budget] without runtime validation for fixtures and seed data.
  const new fromTrusted({
    required this.id,
    required this.monthlyLimit,
    required this.effectiveFrom,
    this.effectiveTo,
  });

  static const Object _sentinel = Object();

  /// Unique identifier of the budget configuration.
  final BudgetId id;

  /// Maximum target spending cap per monthly cycle.
  final Money monthlyLimit;

  /// Starting date for this budget rule (normalized to midnight).
  final DateTime effectiveFrom;

  /// Optional expiration or superseded date for this budget rule (normalized to midnight).
  final DateTime? effectiveTo;

  /// Checks whether this budget has expired on or before [date].
  bool isEndedAt(DateTime date) {
    if (effectiveTo == null) {
      return false;
    }
    final normalized = CalendarUtils.dateOnly(date, asUtc: effectiveFrom.isUtc);
    return normalized.isAfter(effectiveTo!);
  }

  /// Checks whether this budget has not yet taken effect relative to [date].
  bool isUpcomingAt(DateTime date) {
    final normalized = CalendarUtils.dateOnly(date, asUtc: effectiveFrom.isUtc);
    return normalized.isBefore(effectiveFrom);
  }

  /// Checks whether this budget is in effect on [date].
  bool isActiveAt(DateTime date) => !isUpcomingAt(date) && !isEndedAt(date);

  /// Creates a modified copy of this [Budget].
  Budget copyWith({
    BudgetId? id,
    Money? monthlyLimit,
    DateTime? effectiveFrom,
    Object? effectiveTo = _sentinel,
  }) {
    final effectiveEffectiveTo = identical(effectiveTo, _sentinel)
        ? this.effectiveTo
        : effectiveTo as DateTime?;

    return Budget(
      id: id ?? this.id,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      effectiveTo: effectiveEffectiveTo,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Budget &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          monthlyLimit == other.monthlyLimit &&
          effectiveFrom == other.effectiveFrom &&
          effectiveTo == other.effectiveTo;

  @override
  int get hashCode => Object.hash(id, monthlyLimit, effectiveFrom, effectiveTo);

  @override
  String toString() =>
      'Budget(id: $id, monthlyLimit: $monthlyLimit, effectiveFrom: $effectiveFrom, effectiveTo: $effectiveTo)';
}
