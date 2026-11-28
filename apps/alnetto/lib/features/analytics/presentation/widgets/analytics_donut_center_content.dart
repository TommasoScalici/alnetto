import 'package:alnetto/app/extensions/category_l10n_extension.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Center interactive KPI widget for the donut chart in standard text scale mode.
class DonutCenterContent extends StatelessWidget {
  /// Creates a [DonutCenterContent].
  const DonutCenterContent({
    required this.selectedShare,
    required this.state,
    required this.onTapCenter,
    super.key,
  });

  /// The currently highlighted category share, if any.
  final CategoryShare? selectedShare;

  /// The active analytics data snapshot.
  final AnalyticsState state;

  /// Callback when tapping the center of the ring.
  final VoidCallback onTapCenter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTapCenter,
      child: Container(
        width: 140,
        height: 140,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: AnimatedSwitcher(
          duration: AppMotion.medium,
          switchInCurve: AppMotion.standard,
          switchOutCurve: AppMotion.standard,
          child: selectedShare != null
              ? _SelectedCategoryCenter(
                  key: ValueKey(selectedShare!.category.id),
                  share: selectedShare!,
                )
              : _OverviewCenter(key: const ValueKey('overview'), state: state, l10n: l10n),
        ),
      ),
    );
  }
}

class _OverviewCenter extends StatelessWidget {
  const _OverviewCenter({required this.state, required this.l10n, super.key});

  final AnalyticsState state;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          l10n.analyticsDonutOverviewTitle,
          style: context.text.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.xxs),
        AnAmountText(amount: state.totalMonthly, style: context.text.titleMedium),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          l10n.analyticsDonutOverviewSubtitle(state.activeBreakdown.length),
          style: context.text.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _SelectedCategoryCenter extends StatelessWidget {
  const _SelectedCategoryCenter({required this.share, super.key});

  final CategoryShare share;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final visual = AppCategoryVisuals.of(
      context,
      iconKey: share.category.iconKey,
      colorKey: share.category.colorKey,
    );
    final pctText = (share.percentage * 100).toStringAsFixed(1);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(color: visual.colors.container, shape: BoxShape.circle),
          child: Icon(visual.icon, size: AppSpacing.iconXs, color: visual.colors.foreground),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          share.category.localizedName(l10n),
          style: context.text.labelSmall?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        AnAmountText(amount: share.monthlyAmount, style: context.text.titleSmall),
        Text(
          l10n.analyticsDonutSelectedSubtitle(pctText, share.expenseCount),
          style: context.text.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Fallback center icon when text scale exceeds standard limits (>135%).
class DonutLargeTextIcon extends StatelessWidget {
  /// Creates a [DonutLargeTextIcon].
  const DonutLargeTextIcon({required this.selectedShare, super.key});

  /// The currently highlighted category share, if any.
  final CategoryShare? selectedShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (selectedShare == null) {
      return Icon(
        Icons.pie_chart_rounded,
        size: AppSpacing.iconHero,
        color: theme.colorScheme.primary,
      );
    }
    final visual = AppCategoryVisuals.of(
      context,
      iconKey: selectedShare!.category.iconKey,
      colorKey: selectedShare!.category.colorKey,
    );
    return Icon(visual.icon, size: AppSpacing.iconHero, color: visual.colors.foreground);
  }
}
