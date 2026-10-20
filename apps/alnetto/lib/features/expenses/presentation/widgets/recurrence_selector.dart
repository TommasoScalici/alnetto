import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/presentation/widgets/recurrence_options.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Recurrence cadence selection widget with contextual parameter inputs.
class RecurrenceSelector extends StatelessWidget {
  /// Creates a [RecurrenceSelector].
  const RecurrenceSelector({
    required this.recurrence,
    required this.onRecurrenceChanged,
    super.key,
  });

  /// The currently selected recurrence rule.
  final Recurrence recurrence;

  /// Callback when the user selects or modifies a recurrence parameter.
  final ValueChanged<Recurrence> onRecurrenceChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.expenseFormRecurrenceSectionTitle, style: context.text.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            ChoiceChip(
              label: Text(l10n.expenseFormRecurrenceWeekly),
              selected: recurrence is Weekly,
              onSelected: (selected) {
                if (selected) onRecurrenceChanged(Weekly(DateTime.monday));
              },
            ),
            ChoiceChip(
              label: Text(l10n.expenseFormRecurrenceMonthly),
              selected: recurrence is Monthly,
              onSelected: (selected) {
                if (selected) onRecurrenceChanged(Monthly(1));
              },
            ),
            ChoiceChip(
              label: Text(l10n.expenseFormRecurrenceEveryNMonths),
              selected: recurrence is EveryNMonths,
              onSelected: (selected) {
                if (selected) {
                  onRecurrenceChanged(EveryNMonths(intervalMonths: 2, dayOfMonth: 1));
                }
              },
            ),
            ChoiceChip(
              label: Text(l10n.expenseFormRecurrenceYearly),
              selected: recurrence is Yearly,
              onSelected: (selected) {
                if (selected) {
                  onRecurrenceChanged(Yearly(month: 1, dayOfMonth: 1));
                }
              },
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        switch (recurrence) {
          final Weekly weekly => WeeklyRecurrenceOptions(
            weekly: weekly,
            locale: locale,
            onChanged: onRecurrenceChanged,
          ),
          final Monthly monthly => DayOfMonthField(
            label: l10n.expenseFormRecurrenceDayOfMonth,
            selectedDay: monthly.dayOfMonth,
            onChanged: (day) => onRecurrenceChanged(Monthly(day)),
          ),
          final EveryNMonths everyN => EveryNMonthsRecurrenceOptions(
            everyN: everyN,
            onChanged: onRecurrenceChanged,
          ),
          final Yearly yearly => YearlyRecurrenceOptions(
            yearly: yearly,
            locale: locale,
            onChanged: onRecurrenceChanged,
          ),
        },
      ],
    );
  }
}
