import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/presentation/widgets/day_of_month_strip.dart';
import 'package:alnetto/features/expenses/presentation/widgets/weekday_and_yearly_strips.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Recurrence cadence mode for segmented selection.
enum CadenceMode {
  /// Monthly recurrence.
  monthly,

  /// Recurrence occurring every N months.
  everyNMonths,

  /// Weekly recurrence.
  weekly,

  /// Yearly recurrence.
  yearly,
}

/// Interactive recurrence cadence selector with 2x2 layout and horizontal day strips.
class CadenceDayStrip extends StatelessWidget {
  /// Creates a [CadenceDayStrip].
  const CadenceDayStrip({
    required this.recurrence,
    required this.onRecurrenceChanged,
    required this.onDebitDayChanged,
    required this.onWeeklyDayChanged,
    required this.onYearlyMonthAndDayChanged,
    this.startDate,
    this.referenceDate,
    super.key,
  });

  /// The active recurrence cadence.
  final Recurrence recurrence;

  /// Optional active start date used to preserve day/month/weekday when switching modes.
  final DateTime? startDate;

  /// Optional reference date used as fallback for temporal evaluation instead of calling now().
  final DateTime? referenceDate;

  /// Callback when switching recurrence frequency mode.
  final ValueChanged<Recurrence> onRecurrenceChanged;

  /// Callback when selecting a day of the month (1-31).
  final ValueChanged<int> onDebitDayChanged;

  /// Callback when selecting a weekday (1 = Monday, 7 = Sunday).
  final ValueChanged<int> onWeeklyDayChanged;

  /// Callback when selecting an annual month and day.
  final void Function(int month, int day) onYearlyMonthAndDayChanged;

  void _selectMode(CadenceMode mode) {
    final date = startDate ?? referenceDate ?? DateTime(2026);
    switch (mode) {
      case CadenceMode.monthly:
        onRecurrenceChanged(Monthly(date.day));
      case CadenceMode.everyNMonths:
        onRecurrenceChanged(EveryNMonths(intervalMonths: 2, dayOfMonth: date.day));
      case CadenceMode.yearly:
        onRecurrenceChanged(Yearly(month: date.month, dayOfMonth: date.day));
      case CadenceMode.weekly:
        onRecurrenceChanged(Weekly(date.weekday));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    final currentMode = switch (recurrence) {
      Monthly() => CadenceMode.monthly,
      EveryNMonths() => CadenceMode.everyNMonths,
      Weekly() => CadenceMode.weekly,
      Yearly() => CadenceMode.yearly,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.expenseFormRecurrenceSectionTitle,
          style: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Row 1: Monthly | Every N Months
        SegmentedButton<CadenceMode>(
          emptySelectionAllowed: true,
          style: const ButtonStyle(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          segments: [
            ButtonSegment(
              value: CadenceMode.monthly,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.expenseFormRecurrenceMonthly, maxLines: 1),
              ),
            ),
            ButtonSegment(
              value: CadenceMode.everyNMonths,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.expenseFormRecurrenceEveryNMonths, maxLines: 1),
              ),
            ),
          ],
          selected: (currentMode == CadenceMode.monthly || currentMode == CadenceMode.everyNMonths)
              ? {currentMode}
              : const {},
          onSelectionChanged: (selected) {
            if (selected.isNotEmpty) _selectMode(selected.first);
          },
        ),
        const SizedBox(height: AppSpacing.xs),

        // Row 2: Weekly | Yearly
        SegmentedButton<CadenceMode>(
          emptySelectionAllowed: true,
          style: const ButtonStyle(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          segments: [
            ButtonSegment(
              value: CadenceMode.weekly,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.expenseFormRecurrenceWeekly, maxLines: 1),
              ),
            ),
            ButtonSegment(
              value: CadenceMode.yearly,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.expenseFormRecurrenceYearly, maxLines: 1),
              ),
            ),
          ],
          selected: (currentMode == CadenceMode.weekly || currentMode == CadenceMode.yearly)
              ? {currentMode}
              : const {},
          onSelectionChanged: (selected) {
            if (selected.isNotEmpty) _selectMode(selected.first);
          },
        ),
        const SizedBox(height: AppSpacing.md),

        switch (recurrence) {
          Monthly(:final dayOfMonth) => DayOfMonthStrip(
            selectedDay: dayOfMonth,
            onDaySelected: onDebitDayChanged,
          ),
          EveryNMonths(:final intervalMonths, :final dayOfMonth) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.expenseFormRecurrenceIntervalMonths,
                style: textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.xs),
              _IntervalMonthsSelector(
                intervalMonths: intervalMonths,
                onIntervalChanged: (interval) => onRecurrenceChanged(
                  EveryNMonths(intervalMonths: interval, dayOfMonth: dayOfMonth),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              DayOfMonthStrip(selectedDay: dayOfMonth, onDaySelected: onDebitDayChanged),
            ],
          ),
          Weekly(:final weekday) => WeekdayStrip(
            selectedWeekday: weekday,
            onWeekdaySelected: onWeeklyDayChanged,
          ),
          Yearly(:final month, :final dayOfMonth) => YearlyMonthAndDayStrip(
            month: month,
            dayOfMonth: dayOfMonth,
            onChanged: onYearlyMonthAndDayChanged,
          ),
        },
      ],
    );
  }
}

class _IntervalMonthsSelector extends StatelessWidget {
  const _IntervalMonthsSelector({required this.intervalMonths, required this.onIntervalChanged});

  final int intervalMonths;
  final ValueChanged<int> onIntervalChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const intervals = [2, 3, 4, 6];

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final interval in intervals)
          FilterChip(
            label: Text(l10n.expenseFormIntervalMonthsPlural(interval)),
            selected: interval == intervalMonths,
            onSelected: (_) => onIntervalChanged(interval),
          ),
      ],
    );
  }
}
