import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Compact Material 3 segmented control enabling the user to toggle the Dashboard
/// perspective between normalized monthly equivalent ("Spalmato / Media") and
/// actual calendar month cash outflow ("Cassa Mese").
class DashboardDisplayModeToggle extends StatelessWidget {
  /// Creates a [DashboardDisplayModeToggle].
  const DashboardDisplayModeToggle({required this.mode, required this.onModeChanged, super.key});

  /// The currently active calculation perspective.
  final DashboardDisplayMode mode;

  /// Callback invoked when the user switches perspective.
  final ValueChanged<DashboardDisplayMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    return Semantics(
      label: l10n.dashboardDisplayModeA11yLabel,
      child: SegmentedButton<DashboardDisplayMode>(
        segments: [
          ButtonSegment<DashboardDisplayMode>(
            value: DashboardDisplayMode.accrual,
            icon: const Icon(Icons.auto_graph_rounded, size: AppSpacing.iconSm),
            label: Text(
              l10n.dashboardModeAccrual,
              style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
            tooltip: l10n.dashboardModeAccrualDescription,
          ),
          ButtonSegment<DashboardDisplayMode>(
            value: DashboardDisplayMode.cashFlow,
            icon: const Icon(Icons.payments_outlined, size: AppSpacing.iconSm),
            label: Text(
              l10n.dashboardModeCashFlow,
              style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
            tooltip: l10n.dashboardModeCashFlowDescription,
          ),
        ],
        selected: {mode},
        onSelectionChanged: (selected) {
          if (selected.isNotEmpty) {
            onModeChanged(selected.first);
          }
        },
        showSelectedIcon: false,
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          side: WidgetStatePropertyAll(
            BorderSide(color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder)),
          ),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.all(AppRadii.radiusFull)),
          ),
        ),
      ),
    );
  }
}
