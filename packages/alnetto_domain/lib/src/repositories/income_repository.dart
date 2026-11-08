import 'package:alnetto_domain/src/entities/monthly_income.dart';
import 'package:alnetto_domain/src/entities/monthly_income_override.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/time/year_month.dart';

/// Contract defining persistence and evaluation operations for user monthly income
/// (base monthly salary and month-specific overrides).
abstract interface class IncomeRepository {
  /// Emits reactive updates to the user's base monthly income setting.
  Stream<Money?> watchBaseIncome();

  /// Retrieves the user's base monthly income setting.
  Future<Money?> getBaseIncome();

  /// Updates or clears the user's base monthly income setting.
  Future<void> setBaseIncome(Money? income);

  /// Emits reactive updates to the income override for the specified [yearMonth].
  Stream<MonthlyIncomeOverride?> watchOverride(YearMonth yearMonth);

  /// Retrieves the income override for the specified [yearMonth], or `null` if none exists.
  Future<MonthlyIncomeOverride?> getOverride(YearMonth yearMonth);

  /// Emits reactive updates to all stored income overrides.
  Stream<List<MonthlyIncomeOverride>> watchOverrides();

  /// Retrieves all stored income overrides.
  Future<List<MonthlyIncomeOverride>> getOverrides();

  /// Persists an income override for a specific month (inserting or replacing existing).
  Future<void> setOverride(MonthlyIncomeOverride override);

  /// Deletes the income override for the specified [yearMonth], if one exists.
  Future<void> deleteOverride(YearMonth yearMonth);

  /// Emits reactive updates to the evaluated [MonthlyIncome] for [yearMonth]
  /// combining base income and any applicable override.
  Stream<MonthlyIncome> watchMonthlyIncome(YearMonth yearMonth);

  /// Retrieves the evaluated [MonthlyIncome] for [yearMonth].
  Future<MonthlyIncome> getMonthlyIncome(YearMonth yearMonth);
}
