import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Card previewing real-time monthly equivalent cost and total installment commitment.
class ExpenseFormPreviewCard extends StatelessWidget {
  /// Creates an [ExpenseFormPreviewCard].
  const ExpenseFormPreviewCard({
    required this.monthlyEquivalent,
    required this.totalInstallments,
    required this.totalContractAmount,
    required this.isIndefinite,
    super.key,
  });

  /// Real-time calculated monthly equivalent cost, or null if amount is invalid.
  final Money? monthlyEquivalent;

  /// Total number of scheduled installments, or null if indefinite.
  final int? totalInstallments;

  /// Total contract commitment amount, or null if indefinite.
  final Money? totalContractAmount;

  /// Whether the expense has no end date.
  final bool isIndefinite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.surfaceContainer,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.brLg,
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_graph_outlined, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.expenseFormPreviewSectionTitle,
                    style: context.text.titleSmall?.copyWith(color: theme.colorScheme.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (monthlyEquivalent != null) ...[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  Text(l10n.expenseDetailMonthlyEquivalentLabel, style: context.text.bodyMedium),
                  AnAmountText(
                    amount: monthlyEquivalent!,
                    style: context.text.titleLarge,
                    suffixLabel: '/ m',
                  ),
                ],
              ),
              const Divider(height: AppSpacing.lg),
              if (isIndefinite)
                Text(
                  l10n.expenseDetailIndefinite,
                  style: context.text.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else if (totalInstallments != null && totalContractAmount != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Text(
                          l10n.expenseDetailTotalContractAmountLabel,
                          style: context.text.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '${CurrencyFormatter.format(totalContractAmount!, locale: locale)} ($totalInstallments)',
                          style: context.text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
            ] else ...[
              Text(
                l10n.expenseFormAmountHint,
                style: context.text.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
