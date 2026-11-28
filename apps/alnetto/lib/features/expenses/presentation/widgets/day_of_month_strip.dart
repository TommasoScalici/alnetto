import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Single-tap day of the month selector with circular numbered buttons (1 to 31).
class DayOfMonthStrip extends StatelessWidget {
  /// Creates a [DayOfMonthStrip].
  const DayOfMonthStrip({required this.selectedDay, required this.onDaySelected, super.key});

  /// The currently selected day of the month (1-31).
  final int selectedDay;

  /// Callback when a day is tapped.
  final ValueChanged<int> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                context.l10n.expenseFormDebitDayLabel,
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '$selectedDay',
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int day = 1; day <= 31; day++) ...[
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xxs),
                  child: _CircularNumberButton(
                    key: Key('day_button_$day'),
                    number: day,
                    isSelected: day == selectedDay,
                    onTap: () => onDaySelected(day),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CircularNumberButton extends StatelessWidget {
  const _CircularNumberButton({
    required this.number,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final int number;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final unselectedBackground = theme.brightness == Brightness.dark
        ? colorScheme.surfaceContainer
        : colorScheme.surfaceContainerLow;

    return Semantics(
      button: true,
      selected: isSelected,
      label: context.l10n.expenseFormDebitDayA11yLabel(number),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(AppRadii.radiusFull),
        child: SizedBox(
          width: AppSpacing.minTouchTarget,
          height: AppSpacing.minTouchTarget,
          child: Center(
            child: Container(
              width: AppSpacing.badgeMd,
              height: AppSpacing.badgeMd,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? colorScheme.primary : unselectedBackground,
                border: Border.all(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
                  width: isSelected ? AppSpacing.borderThick : AppSpacing.borderThin,
                ),
              ),
              child: Center(
                child: Text(
                  '$number',
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
