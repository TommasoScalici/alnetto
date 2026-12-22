import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Pure calculation helper responsible for synchronizing recurrence cadence rules,
/// start dates, and installment end dates within [ExpenseFormState].
abstract final class ExpenseCadenceSynchronizer {
  /// Maximum planning horizon in years for fixed-term installment plans.
  static const int maxHorizonYears = 50;

  /// Maximum allowed installments for [recurrence] within [maxHorizonYears].
  static int maxInstallmentsFor(Recurrence recurrence) => switch (recurrence) {
    Weekly() => maxHorizonYears * 52,
    Monthly() => maxHorizonYears * 12,
    EveryNMonths(:final intervalMonths) => (maxHorizonYears * 12 ~/ intervalMonths).clamp(1, 600),
    Yearly() => maxHorizonYears,
  };

  /// Aligns start date and end date when the user selects a new [Recurrence] cadence rule.
  static ExpenseFormState onRecurrenceChanged(ExpenseFormState current, Recurrence recurrence) {
    final DateTime updatedStartDate;
    switch (recurrence) {
      case Monthly(:final dayOfMonth) || EveryNMonths(:final dayOfMonth):
        final clamped = CalendarUtils.clampDayOfMonth(
          current.startDate.year,
          current.startDate.month,
          dayOfMonth,
        );
        updatedStartDate = DateTime(current.startDate.year, current.startDate.month, clamped);
      case Weekly(:final weekday):
        final diff = weekday - current.startDate.weekday;
        updatedStartDate = DateTime(
          current.startDate.year,
          current.startDate.month,
          current.startDate.day + diff,
        );
      case Yearly(:final month, :final dayOfMonth):
        final clamped = CalendarUtils.clampDayOfMonth(current.startDate.year, month, dayOfMonth);
        updatedStartDate = DateTime(current.startDate.year, month, clamped);
    }

    final updatedEndDate = current.recalculateEndDate(
      recurrence: recurrence,
      startDate: updatedStartDate,
    );
    return current.copyWith(
      recurrence: recurrence,
      startDate: updatedStartDate,
      endDate: updatedEndDate,
    );
  }

  /// Updates the debit day of the month for monthly or multi-month recurrences, syncing startDate.
  static ExpenseFormState onDebitDayChanged(ExpenseFormState current, int dayOfMonth) {
    if (dayOfMonth < 1 || dayOfMonth > 31) return current;

    final updatedRecurrence = switch (current.recurrence) {
      Monthly() => Monthly(dayOfMonth),
      EveryNMonths(:final intervalMonths) => EveryNMonths(
        intervalMonths: intervalMonths,
        dayOfMonth: dayOfMonth,
      ),
      Weekly() || Yearly() => Monthly(dayOfMonth),
    };

    final clampedDay = CalendarUtils.clampDayOfMonth(
      current.startDate.year,
      current.startDate.month,
      dayOfMonth,
    );
    final updatedStartDate = DateTime(current.startDate.year, current.startDate.month, clampedDay);
    final updatedEndDate = current.recalculateEndDate(
      recurrence: updatedRecurrence,
      startDate: updatedStartDate,
    );

    return current.copyWith(
      recurrence: updatedRecurrence,
      startDate: updatedStartDate,
      endDate: updatedEndDate,
    );
  }

  /// Updates the target weekday for [Weekly] recurrences (1 = Monday, 7 = Sunday), syncing startDate.
  static ExpenseFormState onWeeklyDayChanged(ExpenseFormState current, int dayOfWeek) {
    if (dayOfWeek < 1 || dayOfWeek > 7) return current;

    final updatedRecurrence = Weekly(dayOfWeek);
    final diff = dayOfWeek - current.startDate.weekday;
    final updatedStartDate = DateTime(
      current.startDate.year,
      current.startDate.month,
      current.startDate.day + diff,
    );
    final updatedEndDate = current.recalculateEndDate(
      recurrence: updatedRecurrence,
      startDate: updatedStartDate,
    );

    return current.copyWith(
      recurrence: updatedRecurrence,
      startDate: updatedStartDate,
      endDate: updatedEndDate,
    );
  }

  /// Updates the month and day of the month for [Yearly] recurrences, syncing startDate.
  static ExpenseFormState onYearlyMonthAndDayChanged(
    ExpenseFormState current, {
    required int month,
    required int dayOfMonth,
  }) {
    if (month < 1 || month > 12 || dayOfMonth < 1 || dayOfMonth > 31) return current;

    final clampedDay = CalendarUtils.clampDayOfMonth(current.startDate.year, month, dayOfMonth);
    final updatedRecurrence = Yearly(month: month, dayOfMonth: clampedDay);
    final updatedStartDate = DateTime(current.startDate.year, month, clampedDay);
    final updatedEndDate = current.recalculateEndDate(
      recurrence: updatedRecurrence,
      startDate: updatedStartDate,
    );

    return current.copyWith(
      recurrence: updatedRecurrence,
      startDate: updatedStartDate,
      endDate: updatedEndDate,
    );
  }

  /// Updates the start date of the contract and synchronizes recurrence parameters.
  static ExpenseFormState onStartDateChanged(ExpenseFormState current, DateTime date) {
    final normalizedDate = CalendarUtils.dateOnly(date);

    final updatedRecurrence = switch (current.recurrence) {
      Monthly() => Monthly(normalizedDate.day),
      EveryNMonths(:final intervalMonths) => EveryNMonths(
        intervalMonths: intervalMonths,
        dayOfMonth: normalizedDate.day,
      ),
      Weekly() => Weekly(normalizedDate.weekday),
      Yearly() => Yearly(month: normalizedDate.month, dayOfMonth: normalizedDate.day),
    };

    final updatedEndDate = current.recalculateEndDate(
      recurrence: updatedRecurrence,
      startDate: normalizedDate,
    );
    return current.copyWith(
      recurrence: updatedRecurrence,
      startDate: normalizedDate,
      endDate: updatedEndDate,
    );
  }

  /// Updates the target number of installments and adjusts the end date accordingly.
  static ExpenseFormState onInstallmentsChanged(ExpenseFormState current, int installments) {
    if (installments < 1) return current;
    final bounded = installments.clamp(1, maxInstallmentsFor(current.recurrence));
    final endDate = current.recurrence.calculateEndDate(
      startDate: current.startDate,
      installments: bounded,
    );
    return current.copyWith(endDate: endDate);
  }
}
