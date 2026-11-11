import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/presentation/widgets/day_of_month_strip.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Single-tap weekday selector (Monday to Sunday) for weekly recurrences.
class WeekdayStrip extends StatelessWidget {
  /// Creates a [WeekdayStrip].
  const WeekdayStrip({required this.selectedWeekday, required this.onWeekdaySelected, super.key});

  /// The active weekday (1 = Monday, 7 = Sunday).
  final int selectedWeekday;

  /// Callback when a weekday button is tapped.
  final ValueChanged<int> onWeekdaySelected;

  static const _days = ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.expenseFormDebitWeekdayLabel,
          style: textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (int i = 0; i < 7; i++) ...[
              _WeekdayButton(
                label: _days[i],
                isSelected: (i + 1) == selectedWeekday,
                onTap: () => onWeekdaySelected(i + 1),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _WeekdayButton extends StatelessWidget {
  const _WeekdayButton({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(AppRadii.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : colorScheme.surfaceContainerLowest,
          borderRadius: const BorderRadius.all(AppRadii.radiusSm),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
            width: isSelected ? AppSpacing.borderThick : AppSpacing.borderThin,
          ),
        ),
        child: Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Selector combining a 12-month strip and a 31-day strip for annual recurrences.
class YearlyMonthAndDayStrip extends StatelessWidget {
  /// Creates a [YearlyMonthAndDayStrip].
  const YearlyMonthAndDayStrip({
    required this.month,
    required this.dayOfMonth,
    required this.onChanged,
    super.key,
  });

  /// The active month of the year (1-12).
  final int month;

  /// The active day of the month (1-31).
  final int dayOfMonth;

  /// Callback when month or day changes.
  final void Function(int month, int day) onChanged;

  static const _months = [
    'Gen',
    'Feb',
    'Mar',
    'Apr',
    'Mag',
    'Giu',
    'Lug',
    'Ago',
    'Set',
    'Ott',
    'Nov',
    'Dic',
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.expenseFormDebitMonthLabel,
          style: textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int i = 0; i < 12; i++) ...[
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: FilterChip(
                    label: Text(_months[i]),
                    selected: (i + 1) == month,
                    onSelected: (_) => onChanged(i + 1, dayOfMonth),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        DayOfMonthStrip(selectedDay: dayOfMonth, onDaySelected: (day) => onChanged(month, day)),
      ],
    );
  }
}
