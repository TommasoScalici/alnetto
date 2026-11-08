import 'package:alnetto_domain/src/entities/monthly_income.dart';
import 'package:alnetto_domain/src/entities/monthly_income_override.dart';
import 'package:alnetto_domain/src/ids/income_override_id.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/time/year_month.dart';

/// Centralized test fixtures for income model and safe to spend calculations.
abstract final class IncomeFixtures {
  /// Canonical reference monthly base salary (2.400,00 EUR).
  static const Money referenceBaseIncome = Money.fromCents(240000);

  /// Reference December override representing 13esima (3.800,00 EUR).
  static final MonthlyIncomeOverride referenceOverrideDec = MonthlyIncomeOverride(
    id: const IncomeOverrideId.fromTrusted('ovr-ref-dec'),
    yearMonth: YearMonth(2026, 12),
    amount: const Money.fromCents(380000),
    notes: 'Tredicesima',
    createdAt: DateTime(2026, 12),
    updatedAt: DateTime(2026, 12),
  );

  /// Reference evaluated monthly income for November 2026 (base income, no override).
  static final MonthlyIncome referenceMonthlyIncomeNov = MonthlyIncome(
    yearMonth: YearMonth(2026, 11),
    baseIncome: referenceBaseIncome,
  );

  /// Reference evaluated monthly income for December 2026 (overridden with 13esima).
  static final MonthlyIncome referenceMonthlyIncomeDec = MonthlyIncome(
    yearMonth: YearMonth(2026, 12),
    baseIncome: referenceBaseIncome,
    incomeOverride: referenceOverrideDec,
  );
}
