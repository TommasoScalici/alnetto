import 'package:alnetto_domain/src/entities/monthly_income_override.dart';
import 'package:alnetto_domain/src/money/currency.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/time/year_month.dart';
import 'package:meta/meta.dart';

/// Immutable domain aggregate representing the evaluated income for a specific calendar month.
///
/// Follows the core AlNetto income evaluation rule:
/// `EffectiveIncome(M) = Override(M) ?? BaseMonthlyIncome ?? Money.zero()`
@immutable
final class MonthlyIncome {
  /// Creates a [MonthlyIncome] evaluation.
  const MonthlyIncome({required this.yearMonth, this.baseIncome, this.incomeOverride});

  /// Target calendar year and month.
  final YearMonth yearMonth;

  /// Default baseline monthly salary configured in user profile, if any.
  final Money? baseIncome;

  /// Specific one-time override configured for this month, if any.
  final MonthlyIncomeOverride? incomeOverride;

  /// The effective disposable income to use for all financial calculations in this month.
  Money get effectiveIncome =>
      incomeOverride?.amount ?? baseIncome ?? Money.zero(baseIncome?.currency ?? Currency.eur);

  /// True if this month's income has an explicit override.
  bool get isOverridden => incomeOverride != null;

  /// True if the user has a positive effective income or an explicit monthly override
  /// (including a zero-amount override).
  bool get hasIncome => effectiveIncome.isPositive || isOverridden;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlyIncome &&
          runtimeType == other.runtimeType &&
          yearMonth == other.yearMonth &&
          baseIncome == other.baseIncome &&
          incomeOverride == other.incomeOverride;

  @override
  int get hashCode => Object.hash(yearMonth, baseIncome, incomeOverride);

  @override
  String toString() =>
      'MonthlyIncome(yearMonth: $yearMonth, effective: $effectiveIncome, isOverridden: $isOverridden)';
}
