import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_card.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Card displaying the variable / floating utility bill toggle in the expense form.
class ExpenseVariableAmountCard extends StatelessWidget {
  /// Creates an [ExpenseVariableAmountCard].
  const ExpenseVariableAmountCard({
    required this.isVariableAmount,
    required this.onVariableAmountToggled,
    super.key,
  });

  /// Whether the expense has a variable / floating amount.
  final bool isVariableAmount;

  /// Callback when the toggle value changes.
  final ValueChanged<bool> onVariableAmountToggled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ExpenseFormCard(
      child: Row(
        children: [
          Container(
            width: AppSpacing.badgeMd,
            height: AppSpacing.badgeMd,
            decoration: BoxDecoration(
              color: isVariableAmount
                  ? colorScheme.secondaryContainer
                  : colorScheme.surfaceContainerHighest,
              borderRadius: AppRadii.brSm,
            ),
            child: Icon(
              Icons.tune_rounded,
              size: AppSpacing.iconSm,
              color: isVariableAmount
                  ? colorScheme.onSecondaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.expenseFormVariableAmountLabel,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  l10n.expenseFormVariableAmountHint,
                  style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Switch(
            key: const Key('expense_form_variable_amount_switch'),
            value: isVariableAmount,
            onChanged: onVariableAmountToggled,
          ),
        ],
      ),
    );
  }
}
