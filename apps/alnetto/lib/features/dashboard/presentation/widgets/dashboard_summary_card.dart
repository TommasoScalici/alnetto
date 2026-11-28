import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_summary_kpis.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 hero card displaying the "Safe to Spend" (Al Netto per te) metric,
/// monthly income, fixed recurring commitments, and debit progress.
class DashboardSummaryCard extends StatelessWidget {
  /// Creates a [DashboardSummaryCard].
  const DashboardSummaryCard({
    required this.totalMonthlyExpenses,
    required this.debitedThisMonth,
    required this.remainingThisMonth,
    this.displayMode = DashboardDisplayMode.accrual,
    super.key,
    this.monthlyIncome,
    this.safeToSpendStatus,
    this.onEditIncomePressed,
  });

  /// Currently active calculation and display perspective.
  final DashboardDisplayMode displayMode;

  /// Total monthly normalized expense commitment.
  final Money totalMonthlyExpenses;

  /// Amount already debited in the evaluated month on or prior to the reference date.
  final Money debitedThisMonth;

  /// Amount pending debit in the evaluated month after the reference date.
  final Money remainingThisMonth;

  /// Evaluated monthly income aggregate (base salary and optional override).
  final MonthlyIncome? monthlyIncome;

  /// Evaluated "Safe to Spend" status.
  final SafeToSpendStatus? safeToSpendStatus;

  /// Callback when user taps to edit or override monthly income.
  final VoidCallback? onEditIncomePressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    final effectiveIncome = monthlyIncome?.hasIncome == true
        ? monthlyIncome!.effectiveIncome
        : null;

    final safeToSpend =
        safeToSpendStatus?.safeToSpend ??
        (effectiveIncome != null ? (effectiveIncome - totalMonthlyExpenses) : null);

    return Card(
      color: colorScheme.surfaceContainerLow,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(AppRadii.radiusLg)),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: AppSpacing.insetsLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.dashboardSafeToSpendTitle.toUpperCase(),
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      if (safeToSpend != null)
                        AnimatedSwitcher(
                          duration: AppMotion.medium,
                          transitionBuilder: (child, animation) =>
                              FadeTransition(opacity: animation, child: child),
                          child: AnAmountText(
                            key: ValueKey(
                              'safe_to_spend_${safeToSpend.minorUnits}_${displayMode.name}',
                            ),
                            amount: safeToSpend,
                            emphasizeIntegerPart: true,
                            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        )
                      else
                        TextButton.icon(
                          onPressed: onEditIncomePressed,
                          icon: const Icon(Icons.add_circle_outline, size: AppSpacing.iconSm),
                          label: Text(l10n.dashboardSetIncomeAction),
                        ),
                    ],
                  ),
                ),
                if (safeToSpendStatus != null)
                  AnSafeToSpendBadge(
                    status: safeToSpendStatus!,
                    label: switch (safeToSpendStatus!) {
                      ComfortableMargin() => l10n.dashboardStatusComfortable,
                      ConstrainedMargin() => l10n.dashboardStatusConstrained,
                      Deficit() => l10n.dashboardStatusDeficit,
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AnSafeToSpendBar(status: safeToSpendStatus),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: IncomeKpiTile(
                    income: effectiveIncome,
                    isOverridden: monthlyIncome?.isOverridden ?? false,
                    onTap: onEditIncomePressed,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FixedExpensesKpiTile(
                    totalExpenses: totalMonthlyExpenses,
                    isCashFlow: displayMode.isCashFlow,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            DebitsProgressBar(
              totalMonthlyExpenses: totalMonthlyExpenses,
              debitedThisMonth: debitedThisMonth,
            ),
          ],
        ),
      ),
    );
  }
}
