import 'package:alnetto_domain/src/ids/income_override_id.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/time/year_month.dart';
import 'package:meta/meta.dart';

/// Immutable domain entity representing a single month's income override
/// (e.g. 13esima, performance bonus, variable overtime).
@immutable
final class MonthlyIncomeOverride {
  /// Creates a validated [MonthlyIncomeOverride].
  ///
  /// Throws [ArgumentError] if [amount] is negative.
  MonthlyIncomeOverride({
    required this.id,
    required this.yearMonth,
    required this.amount,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
  }) {
    if (amount.isNegative) {
      throw ArgumentError.value(amount, 'amount', 'Income override amount cannot be negative.');
    }
  }

  /// Creates a [MonthlyIncomeOverride] without runtime validation for fixtures and trusted seed data.
  const MonthlyIncomeOverride.fromTrusted({
    required this.id,
    required this.yearMonth,
    required this.amount,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
  });

  /// Unique identifier of the override.
  final IncomeOverrideId id;

  /// Target calendar year and month of the override.
  final YearMonth yearMonth;

  /// Overridden income amount for the month.
  final Money amount;

  /// Optional contextual note (e.g. "Tredicesima", "Premio di produzione").
  final String? notes;

  /// Creation timestamp.
  final DateTime createdAt;

  /// Last modification timestamp.
  final DateTime updatedAt;

  /// Creates a copy of this entity with specified fields replaced.
  MonthlyIncomeOverride copyWith({
    IncomeOverrideId? id,
    YearMonth? yearMonth,
    Money? amount,
    String? notes,
    bool clearNotes = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MonthlyIncomeOverride(
      id: id ?? this.id,
      yearMonth: yearMonth ?? this.yearMonth,
      amount: amount ?? this.amount,
      notes: clearNotes ? null : (notes ?? this.notes),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlyIncomeOverride &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          yearMonth == other.yearMonth &&
          amount == other.amount &&
          notes == other.notes &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(id, yearMonth, amount, notes, createdAt, updatedAt);

  @override
  String toString() =>
      'MonthlyIncomeOverride(id: $id, yearMonth: $yearMonth, amount: $amount, notes: $notes)';
}
