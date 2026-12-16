import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/app/widgets/app_error_view.dart';
import 'package:alnetto/features/analytics/application/analytics_controller.dart';
import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto/features/analytics/presentation/widgets/analytics_cashflow_chart_card.dart';
import 'package:alnetto/features/analytics/presentation/widgets/analytics_donut_chart_card.dart';
import 'package:alnetto/features/analytics/presentation/widgets/analytics_overview_card.dart';
import 'package:alnetto/features/analytics/presentation/widgets/category_breakdown_tile.dart';
import 'package:alnetto/features/profile/presentation/widgets/alnetto_top_app_bar_actions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Screen displaying expense distribution analytics, category shares, and annual projections.
class AnalyticsScreen extends ConsumerWidget {
  /// Creates an [AnalyticsScreen].
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final asyncState = ref.watch(analyticsControllerProvider);
    final notifier = ref.read(analyticsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.analyticsTitle), actions: const [AlNettoTopAppBarActions()]),
      body: asyncState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => AppErrorView(onRetry: () => ref.invalidate(analyticsControllerProvider)),
        data: (state) {
          if (!state.hasExpenses) {
            return Center(
              child: SingleChildScrollView(
                child: AnEmptyState(
                  icon: Icons.pie_chart_outline_rounded,
                  title: l10n.analyticsEmptyTitle,
                  description: l10n.analyticsEmptyDescription,
                  actionLabel: l10n.analyticsEmptyAction,
                  onActionPressed: () => const NewExpenseRoute().go(context),
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnalyticsOverviewCard(state: state),
                const SizedBox(height: AppSpacing.lg),
                _AnalyticsModeSelector(currentMode: state.mode, onModeChanged: notifier.setMode),
                const SizedBox(height: AppSpacing.md),
                AnalyticsDonutChartCard(state: state, onCategorySelected: notifier.selectCategory),
                const SizedBox(height: AppSpacing.md),
                AnSectionHeader(
                  title: l10n.analyticsBreakdownSectionTitle,
                  badgeText: '${state.activeBreakdown.length}',
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final share in state.activeBreakdown)
                  CategoryBreakdownTile(
                    share: share,
                    isSelected: share.category.id == state.selectedCategoryId,
                    onTap: () => notifier.selectCategory(share.category.id),
                  ),
                if (state.cashflowProjection.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  AnalyticsCashflowChartCard(state: state, onMonthSelected: notifier.selectMonth),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AnalyticsModeSelector extends StatelessWidget {
  const _AnalyticsModeSelector({required this.currentMode, required this.onModeChanged});

  final AnalyticsBreakdownMode currentMode;
  final ValueChanged<AnalyticsBreakdownMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final description = currentMode == AnalyticsBreakdownMode.primaryOnly
        ? l10n.analyticsPrimaryDescription
        : l10n.analyticsAllTagsDescription;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            ChoiceChip(
              label: Text(l10n.analyticsModePrimary),
              selected: currentMode == AnalyticsBreakdownMode.primaryOnly,
              onSelected: (selected) {
                if (selected) {
                  onModeChanged(AnalyticsBreakdownMode.primaryOnly);
                }
              },
            ),
            ChoiceChip(
              label: Text(l10n.analyticsModeAllTags),
              selected: currentMode == AnalyticsBreakdownMode.allTags,
              onSelected: (selected) {
                if (selected) {
                  onModeChanged(AnalyticsBreakdownMode.allTags);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          description,
          style: context.text.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
