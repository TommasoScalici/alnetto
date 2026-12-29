import 'dart:math';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto/features/analytics/presentation/widgets/analytics_mom_inspector.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive Material 3 card rendering the 12-month cashflow timeline and MoM inspector.
class AnalyticsCashflowChartCard extends StatelessWidget {
  /// Creates an [AnalyticsCashflowChartCard].
  const AnalyticsCashflowChartCard({required this.state, required this.onMonthSelected, super.key});

  /// The active analytics data snapshot.
  final AnalyticsState state;

  /// Callback when a month bar is selected in the timeline.
  final ValueChanged<int> onMonthSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final points = state.cashflowProjection;

    if (points.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxVal = points.fold<int>(
      state.totalMonthly.minorUnits,
      (highest, p) => max(highest, p.actualOutflow.minorUnits),
    );
    final effectiveMax = max(maxVal, state.effectiveIncome?.minorUnits ?? 0);
    final ceiling = effectiveMax > 0 ? effectiveMax : 1;

    final selectedPoint = state.selectedCashflowPoint;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final minBarWidth = AppSpacing.minTouchTarget * textScale.clamp(1.0, 1.5);
    final chartHeight = 140.0 + (textScale - 1.0).clamp(0.0, 1.0) * 32.0;

    return AnSurfaceCard(
      variant: AnSurfaceCardVariant.tonal,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.analyticsCashflowSectionTitle,
            style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.analyticsCashflowSectionSubtitle,
            style: context.text.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: chartHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableWidth = constraints.maxWidth;
                final visibleCount = availableWidth.isFinite && availableWidth > 0
                    ? (availableWidth / minBarWidth).floor().clamp(1, points.length)
                    : points.length;
                final barWidth = availableWidth.isFinite && availableWidth > 0
                    ? availableWidth / visibleCount
                    : minBarWidth;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < points.length; i++)
                        SizedBox(
                          width: barWidth,
                          child: _CashflowBarColumn(
                            point: points[i],
                            index: i,
                            isSelected: i == state.selectedMonthIndex,
                            ceiling: ceiling,
                            onTap: () => onMonthSelected(i),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (selectedPoint != null) AnalyticsMomInspector(point: selectedPoint),
        ],
      ),
    );
  }
}

class _CashflowBarColumn extends StatelessWidget {
  const _CashflowBarColumn({
    required this.point,
    required this.index,
    required this.isSelected,
    required this.ceiling,
    required this.onTap,
  });

  final MonthlyCashflowPoint point;
  final int index;
  final bool isSelected;
  final int ceiling;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final shortMonth = DateFormat.MMM(locale).format(point.date);

    final ratio = (point.actualOutflow.minorUnits / ceiling).clamp(0.08, 1.0);

    final Color barColor;
    if (isSelected) {
      barColor = point.isPeakMonth ? context.semantic.budgetWarning : theme.colorScheme.primary;
    } else {
      barColor = point.isPeakMonth
          ? context.semantic.budgetWarning.withValues(alpha: AppOpacity.cardBorder)
          : theme.colorScheme.primary.withValues(alpha: AppOpacity.cardBorder);
    }

    return Semantics(
      label:
          '$shortMonth: ${CurrencyFormatter.formatSemantics(point.actualOutflow, locale: locale)}'
          '${point.isPeakMonth ? ', ${l10n.analyticsCashflowPeakMonth}' : ''}',
      selected: isSelected,
      button: true,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadii.brSm,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                height: AppSpacing.iconXs,
                child: point.isPeakMonth
                    ? Icon(
                        Icons.priority_high_rounded,
                        size: AppSpacing.iconXs,
                        color: context.semantic.budgetWarning,
                      )
                    : null,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    heightFactor: ratio,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: const BorderRadius.vertical(top: AppRadii.radiusXs),
                        border: isSelected
                            ? Border.all(
                                color: point.isPeakMonth
                                    ? context.semantic.budgetWarning
                                    : theme.colorScheme.primary,
                                width: AppSpacing.borderThick,
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                shortMonth,
                style: context.text.labelSmall?.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
