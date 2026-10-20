import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Contextual options selector for [Weekly] cadence.
class WeeklyRecurrenceOptions extends StatelessWidget {
  /// Creates a [WeeklyRecurrenceOptions].
  const WeeklyRecurrenceOptions({
    required this.weekly,
    required this.locale,
    required this.onChanged,
    super.key,
  });

  /// The active weekly recurrence configuration.
  final Weekly weekly;

  /// Active BCP 47 locale string.
  final String locale;

  /// Callback when weekly configuration changes.
  final ValueChanged<Recurrence> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.expenseFormRecurrenceDayOfWeek, style: context.text.bodyMedium),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: List.generate(7, (index) {
            final weekday = index + 1;
            final sampleDate = DateTime(2026, 1, 4 + weekday);
            final dayLabel = DateFormat.E(locale).format(sampleDate);
            return ChoiceChip(
              label: Text(dayLabel),
              selected: weekly.weekday == weekday,
              onSelected: (selected) {
                if (selected) onChanged(Weekly(weekday));
              },
            );
          }),
        ),
      ],
    );
  }
}

/// Dropdown selector for day of the month (1-31).
class DayOfMonthField extends StatelessWidget {
  /// Creates a [DayOfMonthField].
  const DayOfMonthField({
    required this.label,
    required this.selectedDay,
    required this.onChanged,
    super.key,
  });

  /// Input label.
  final String label;

  /// Selected day of month (1-31).
  final int selectedDay;

  /// Callback when day is selected.
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: selectedDay,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      items: List.generate(31, (index) {
        final day = index + 1;
        return DropdownMenuItem<int>(value: day, child: Text('$day'));
      }),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}

/// Contextual options selector for [EveryNMonths] cadence.
class EveryNMonthsRecurrenceOptions extends StatelessWidget {
  /// Creates an [EveryNMonthsRecurrenceOptions].
  const EveryNMonthsRecurrenceOptions({required this.everyN, required this.onChanged, super.key});

  /// The active multi-month recurrence configuration.
  final EveryNMonths everyN;

  /// Callback when configuration changes.
  final ValueChanged<Recurrence> onChanged;

  static const _supportedIntervals = [2, 3, 4, 6, 12];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentInterval = _supportedIntervals.contains(everyN.intervalMonths)
        ? everyN.intervalMonths
        : 2;

    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<int>(
            initialValue: currentInterval,
            decoration: InputDecoration(
              labelText: l10n.expenseFormRecurrenceIntervalMonths,
              border: const OutlineInputBorder(),
            ),
            items: _supportedIntervals
                .map((months) {
                  return DropdownMenuItem<int>(value: months, child: Text('$months'));
                })
                .toList(growable: false),
            onChanged: (value) {
              if (value != null) {
                onChanged(EveryNMonths(intervalMonths: value, dayOfMonth: everyN.dayOfMonth));
              }
            },
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: DayOfMonthField(
            label: l10n.expenseFormRecurrenceDayOfMonth,
            selectedDay: everyN.dayOfMonth,
            onChanged: (day) =>
                onChanged(EveryNMonths(intervalMonths: everyN.intervalMonths, dayOfMonth: day)),
          ),
        ),
      ],
    );
  }
}

/// Contextual options selector for [Yearly] cadence.
class YearlyRecurrenceOptions extends StatelessWidget {
  /// Creates a [YearlyRecurrenceOptions].
  const YearlyRecurrenceOptions({
    required this.yearly,
    required this.locale,
    required this.onChanged,
    super.key,
  });

  /// The active yearly recurrence configuration.
  final Yearly yearly;

  /// Active BCP 47 locale string.
  final String locale;

  /// Callback when yearly configuration changes.
  final ValueChanged<Recurrence> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<int>(
            initialValue: yearly.month,
            decoration: InputDecoration(
              labelText: l10n.expenseFormRecurrenceMonthOfYear,
              border: const OutlineInputBorder(),
            ),
            items: List.generate(12, (index) {
              final month = index + 1;
              final sampleDate = DateTime(2026, month);
              final monthLabel = DateFormat.MMM(locale).format(sampleDate);
              return DropdownMenuItem<int>(value: month, child: Text(monthLabel));
            }),
            onChanged: (month) {
              if (month != null) {
                onChanged(Yearly(month: month, dayOfMonth: yearly.dayOfMonth));
              }
            },
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: DayOfMonthField(
            label: l10n.expenseFormRecurrenceDayOfMonth,
            selectedDay: yearly.dayOfMonth,
            onChanged: (day) => onChanged(Yearly(month: yearly.month, dayOfMonth: day)),
          ),
        ),
      ],
    );
  }
}
