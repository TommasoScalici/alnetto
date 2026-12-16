import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto/features/analytics/presentation/widgets/analytics_donut_center_content.dart';
import 'package:alnetto/features/analytics/presentation/widgets/analytics_donut_painter.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive Material 3 Donut Chart card for category distribution.
class AnalyticsDonutChartCard extends StatelessWidget {
  /// Creates an [AnalyticsDonutChartCard].
  const AnalyticsDonutChartCard({required this.state, required this.onCategorySelected, super.key});

  /// The active analytics data snapshot.
  final AnalyticsState state;

  /// Callback when a category slice is selected or deselected.
  final ValueChanged<CategoryId?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final isLargeText = textScale > 1.35;
    final selectedShare = state.selectedCategoryShare;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final donutSemanticsLabel = selectedShare != null
        ? '${selectedShare.category.localizedName(l10n)}: ${CurrencyFormatter.formatSemantics(selectedShare.monthlyAmount, locale: locale)}'
        : '${l10n.analyticsDonutOverviewTitle}: ${CurrencyFormatter.formatSemantics(state.totalMonthly, locale: locale)}';

    return AnSurfaceCard(
      variant: AnSurfaceCardVariant.tonal,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Center(
            child: SizedBox(
              width: 220,
              height: 220,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(constraints.maxWidth, constraints.maxHeight);
                  return Semantics(
                    label: donutSemanticsLabel,
                    button: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (details) {
                        final tappedCategory = AnalyticsDonutPainter.resolveCategoryAt(
                          localPosition: details.localPosition,
                          size: size,
                          shares: state.activeBreakdown,
                        );
                        onCategorySelected(tappedCategory);
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: size,
                            painter: AnalyticsDonutPainter(
                              shares: state.activeBreakdown,
                              selectedCategoryId: state.selectedCategoryId,
                              brightness: theme.brightness,
                              semanticColors: context.semantic,
                              colorScheme: theme.colorScheme,
                            ),
                          ),
                          if (!isLargeText)
                            DonutCenterContent(
                              selectedShare: selectedShare,
                              state: state,
                              onTapCenter: () => onCategorySelected(null),
                            )
                          else
                            DonutLargeTextIcon(selectedShare: selectedShare),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (isLargeText) ...[
            const SizedBox(height: AppSpacing.md),
            _DonutExternalKpiPanel(selectedShare: selectedShare, state: state),
          ],
          if (state.isCategorySelected) ...[
            const SizedBox(height: AppSpacing.sm),
            TextButton.icon(
              onPressed: () => onCategorySelected(null),
              icon: const Icon(Icons.refresh_rounded, size: AppSpacing.iconSm),
              label: Text(l10n.analyticsDonutDeselectHint),
            ),
          ],
        ],
      ),
    );
  }
}

class _DonutExternalKpiPanel extends StatelessWidget {
  const _DonutExternalKpiPanel({required this.selectedShare, required this.state});

  final CategoryShare? selectedShare;
  final AnalyticsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    if (selectedShare != null) {
      final pctText = (selectedShare!.percentage * 100).toStringAsFixed(1);
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: AppRadii.brMd,
        ),
        child: Column(
          children: [
            Text(
              selectedShare!.category.localizedName(l10n),
              style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.xs),
            AnAmountText(amount: selectedShare!.monthlyAmount, style: context.text.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.analyticsDonutSelectedSubtitle(pctText, selectedShare!.expenseCount),
              style: context.text.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: AppRadii.brMd,
      ),
      child: Column(
        children: [
          Text(
            l10n.analyticsDonutOverviewTitle,
            style: context.text.titleSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xs),
          AnAmountText(amount: state.totalMonthly, style: context.text.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.analyticsDonutOverviewSubtitle(state.activeBreakdown.length),
            style: context.text.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
