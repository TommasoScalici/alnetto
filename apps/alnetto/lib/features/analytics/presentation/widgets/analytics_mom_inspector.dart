import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Detailed inspector panel showing actual cashflow, MoM delta, and peak drivers.
class AnalyticsMomInspector extends StatelessWidget {
  /// Creates an [AnalyticsMomInspector].
  const AnalyticsMomInspector({required this.point, super.key});

  /// The active cashflow point to inspect.
  final MonthlyCashflowPoint point;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final languageTag = Localizations.localeOf(context).toLanguageTag();

    final monthFormatter = DateFormat.yMMMM(locale);
    final monthName = monthFormatter.format(point.date);
    final prevMonthDate = CalendarUtils.addMonths(point.date, -1);
    final prevMonthName = DateFormat.MMMM(locale).format(prevMonthDate);

    final baselineDiff = point.actualOutflow - point.normalizedBaseline;
    final isHigherThanBaseline = baselineDiff.isPositive;

    return Container(
      padding: AppSpacing.insetsMd,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: AppRadii.brMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  monthName,
                  style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (point.isPeakMonth)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: context.semantic.budgetWarningContainer,
                      borderRadius: AppRadii.brFull,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.priority_high_rounded,
                          size: AppSpacing.iconXs,
                          color: context.semantic.budgetWarning,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Flexible(
                          child: Text(
                            l10n.analyticsCashflowPeakMonth,
                            style: context.text.labelSmall?.copyWith(
                              color: context.semantic.budgetWarning,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              AnAmountText(
                amount: point.actualOutflow,
                style: context.text.headlineSmall,
                emphasizeIntegerPart: true,
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(
                  l10n.analyticsMomBaselineDiff(
                    '${isHigherThanBaseline ? '+' : ''}${CurrencyFormatter.format(baselineDiff, locale: languageTag)}',
                  ),
                  style: context.text.bodySmall?.copyWith(
                    color: isHigherThanBaseline
                        ? context.semantic.budgetWarning
                        : theme.colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _MomDeltaBadge(point: point, prevMonthName: prevMonthName),
          if (point.hasPeakDrivers) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.analyticsPeakDriversTitle,
              style: context.text.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final driver in point.peakDrivers)
                  _PeakDriverChip(expense: driver, year: point.year, month: point.month),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MomDeltaBadge extends StatelessWidget {
  const _MomDeltaBadge({required this.point, required this.prevMonthName});

  final MonthlyCashflowPoint point;
  final String prevMonthName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final delta = point.momDelta;
    final ratio = point.momDeltaRatio;

    if (delta == null || ratio == null) {
      return const SizedBox.shrink();
    }

    final IconData icon;
    final Color foreground;
    final Color container;
    final String label;

    final pctText = (ratio.abs() * 100).toStringAsFixed(1);
    final amtText = CurrencyFormatter.format(
      delta.abs(),
      locale: Localizations.localeOf(context).toLanguageTag(),
    );

    if (delta.isPositive) {
      icon = Icons.trending_up_rounded;
      foreground = context.semantic.budgetWarning;
      container = context.semantic.budgetWarningContainer;
      label = l10n.analyticsMomHigherLabel(amtText, pctText, prevMonthName);
    } else if (delta.isNegative) {
      icon = Icons.trending_down_rounded;
      foreground = context.semantic.budgetSafe;
      container = context.semantic.budgetSafeContainer;
      label = l10n.analyticsMomLowerLabel(amtText, pctText, prevMonthName);
    } else {
      icon = Icons.trending_flat_rounded;
      foreground = Theme.of(context).colorScheme.onSurfaceVariant;
      container = Theme.of(context).colorScheme.surfaceContainerHighest;
      label = l10n.analyticsMomEqualLabel(prevMonthName);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(color: container, borderRadius: AppRadii.brSm),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSpacing.iconSm, color: foreground),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              style: context.text.bodySmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _PeakDriverChip extends StatelessWidget {
  const _PeakDriverChip({required this.expense, required this.year, required this.month});

  final Expense expense;
  final int year;
  final int month;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outflow = expense.cashOutflowInMonth(year, month);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? theme.colorScheme.surfaceContainer
            : theme.colorScheme.surfaceContainerLowest,
        borderRadius: AppRadii.brSm,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xxs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            expense.title,
            style: context.text.labelSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            CurrencyFormatter.format(outflow, locale: locale),
            style: context.text.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
