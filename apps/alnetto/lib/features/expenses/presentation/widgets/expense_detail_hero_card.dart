import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Hero card displaying expense title, nominal charge, and normalized monthly equivalent.
class ExpenseDetailHeroCard extends StatelessWidget {
  /// Creates an [ExpenseDetailHeroCard].
  const ExpenseDetailHeroCard({required this.state, super.key});

  /// The active expense detail state.
  final ExpenseDetailState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            state.expense.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              AnAmountText(
                amount: state.amount,
                emphasizeIntegerPart: true,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
              Text(
                _periodSuffix(state.recurrence, l10n),
                style: theme.textTheme.titleMedium?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          if (state.recurrence is! Monthly) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              children: [
                Text(
                  '${l10n.expenseDetailMonthlyEquivalentLabel}: ',
                  style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                AnAmountText(
                  amount: state.monthlyEquivalent,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  l10n.dashboardPeriodSuffixMonthly,
                  style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _periodSuffix(Recurrence recurrence, AppLocalizations l10n) {
    return switch (recurrence) {
      Weekly() => l10n.dashboardPeriodSuffixWeekly,
      Monthly() => l10n.dashboardPeriodSuffixMonthly,
      EveryNMonths(:final intervalMonths) => l10n.dashboardPeriodSuffixEveryNMonths(intervalMonths),
      Yearly() => l10n.dashboardPeriodSuffixYearly,
    };
  }
}
