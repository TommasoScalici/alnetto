import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Progress bar illustrating debits cleared vs pending in the active month.
class DebitsProgressBar extends StatelessWidget {
  /// Creates a [DebitsProgressBar].
  const DebitsProgressBar({
    required this.totalMonthlyExpenses,
    required this.debitedThisMonth,
    super.key,
  });

  /// Total recurring expenses commitment in month.
  final Money totalMonthlyExpenses;

  /// Amount already debited on or prior to the reference date.
  final Money debitedThisMonth;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = themeTextTheme(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;

    final ratio = totalMonthlyExpenses.isZero || totalMonthlyExpenses.isNegative
        ? 0.0
        : (debitedThisMonth.minorUnits / totalMonthlyExpenses.minorUnits).clamp(0.0, 1.0);
    final pct = (ratio * 100).round();

    final formattedDebited = CurrencyFormatter.format(debitedThisMonth, locale: locale);
    final formattedTotal = CurrencyFormatter.format(totalMonthlyExpenses, locale: locale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.dashboardDebitsCompletionLabel,
                style: textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              AnimatedSwitcher(
                duration: AppMotion.medium,
                transitionBuilder: (child, animation) =>
                    FadeTransition(opacity: animation, child: child),
                child: Text(
                  key: ValueKey(
                    'debits_val_${debitedThisMonth.minorUnits}_${totalMonthlyExpenses.minorUnits}',
                  ),
                  l10n.dashboardDebitsCompletionValue(formattedDebited, formattedTotal, pct),
                  style: textTheme.labelSmall?.tabular.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: const BorderRadius.all(AppRadii.radiusFull),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: AppSpacing.progressThin,
            backgroundColor: colorScheme.primaryContainer.withValues(alpha: AppOpacity.cardBorder),
            color: colorScheme.primary,
          ),
        ),
      ],
    );
  }

  /// Helper returning the active [TextTheme].
  TextTheme themeTextTheme(BuildContext context) => Theme.of(context).textTheme;
}
