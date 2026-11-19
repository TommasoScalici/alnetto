import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/quick_update_bill_sheet.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Card displayed on the expense detail screen for variable / floating utility bills.
class ExpenseDetailVariableCard extends StatelessWidget {
  /// Creates an [ExpenseDetailVariableCard].
  const ExpenseDetailVariableCard({required this.state, required this.onBillUpdated, super.key});

  /// The active expense detail state.
  final ExpenseDetailState state;

  /// Callback to update the latest bill with an amount and date.
  final Future<void> Function({required Money amount, required DateTime date}) onBillUpdated;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final expense = state.expense;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppSpacing.badgeMd,
                height: AppSpacing.badgeMd,
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: AppRadii.brSm,
                ),
                child: Icon(
                  Icons.tune_rounded,
                  size: AppSpacing.iconSm,
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.expenseDetailVariableBillTitle,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      l10n.expenseDetailVariableBillSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (expense.lastBilledAmount != null) ...[
            Text(
              l10n.expenseDetailVariableLastBillLabel,
              style: theme.textTheme.labelMedium?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Row(
              children: [
                AnAmountText(
                  amount: expense.lastBilledAmount!,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                if (expense.lastBilledDate != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '• ${DateFormat.yMMMd(locale).format(expense.lastBilledDate!)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ] else
            Text(
              l10n.expenseDetailVariableNoBillLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          if (!state.isEnded) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('expense_detail_update_bill_button'),
                icon: const Icon(Icons.receipt_long_rounded, size: AppSpacing.iconSm),
                label: Text(l10n.expenseDetailUpdateBillAction),
                onPressed: () {
                  unawaited(
                    QuickUpdateBillSheet.show(
                      context,
                      expense: expense,
                      now: state.now,
                      onSave: onBillUpdated,
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
