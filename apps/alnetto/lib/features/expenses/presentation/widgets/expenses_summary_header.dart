import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Summary card displaying total monthly commitment and count of matching expenses.
class ExpensesSummaryHeader extends StatelessWidget {
  /// Creates an [ExpensesSummaryHeader].
  const ExpensesSummaryHeader({
    required this.totalMonthlyEquivalent,
    required this.count,
    this.lifecycleFilter = ExpenseLifecycleFilter.all,
    super.key,
  });

  /// The monthly equivalent total of the current filtered results.
  final Money totalMonthlyEquivalent;

  /// Number of expenses currently displayed.
  final int count;

  /// Active lifecycle filter governing the contextual header title.
  final ExpenseLifecycleFilter lifecycleFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final headerLabel = switch (lifecycleFilter) {
      ExpenseLifecycleFilter.all ||
      ExpenseLifecycleFilter.active => l10n.expensesHeaderMonthlyTotal,
      ExpenseLifecycleFilter.paused => l10n.expensesHeaderPausedMonthlyTotal,
      ExpenseLifecycleFilter.ended => l10n.expensesHeaderEndedMonthlyTotal,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    headerLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  AnAmountText(
                    amount: totalMonthlyEquivalent,
                    emphasizeIntegerPart: true,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadii.full),
                ),
                child: Text(
                  context.l10n.expensesCountBadge(count),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
