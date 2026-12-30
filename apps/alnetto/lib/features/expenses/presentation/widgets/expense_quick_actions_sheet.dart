import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Actions available from [ExpenseQuickActionsSheet] on long-pressing an expense tile.
enum ExpenseQuickAction {
  /// Record or update the latest actual bill for a variable expense.
  updateLastBill,

  /// Temporarily pause the recurring expense.
  pause,

  /// Resume a currently paused recurring expense.
  resume,

  /// Navigate to the edit form for the expense.
  edit,

  /// Navigate to the expense detail screen.
  viewDetails,
}

/// Modal bottom sheet displaying contextual quick actions for an [Expense].
class ExpenseQuickActionsSheet extends StatelessWidget {
  /// Creates an [ExpenseQuickActionsSheet].
  const ExpenseQuickActionsSheet({
    required this.expense,
    required this.referenceDate,
    this.expenseIconKey,
    this.categoryIconKey,
    this.categoryColorKey,
    super.key,
  });

  /// The target recurring expense.
  final Expense expense;

  /// Reference date used to evaluate paused/ended status.
  final DateTime referenceDate;

  /// Optional resolved expense brand/general icon key.
  final String? expenseIconKey;

  /// Primary category icon key fallback.
  final String? categoryIconKey;

  /// Primary category color key.
  final String? categoryColorKey;

  /// Opens [ExpenseQuickActionsSheet] and returns the selected [ExpenseQuickAction], or `null`.
  static Future<ExpenseQuickAction?> show(
    BuildContext context, {
    required Expense expense,
    required DateTime referenceDate,
    String? expenseIconKey,
    String? categoryIconKey,
    String? categoryColorKey,
  }) {
    return showModalBottomSheet<ExpenseQuickAction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ExpenseQuickActionsSheet(
        expense: expense,
        referenceDate: referenceDate,
        expenseIconKey: expenseIconKey,
        categoryIconKey: categoryIconKey,
        categoryColorKey: categoryColorKey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEnded = expense.isEndedAt(referenceDate);
    final isPaused = expense.isPausedAt(referenceDate);
    final leadingVisual = context.categoryVisual(
      iconKey: expenseIconKey ?? categoryIconKey,
      colorKey: categoryColorKey,
    );

    return SafeArea(
      top: false,
      child: Semantics(
        namesRoute: true,
        label: l10n.expenseQuickActionsTitle,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: AppSpacing.badgeMd,
                        height: AppSpacing.badgeMd,
                        decoration: BoxDecoration(
                          color: leadingVisual.colors.container,
                          borderRadius: AppRadii.brSm,
                        ),
                        child: Icon(
                          leadingVisual.icon,
                          color: leadingVisual.colors.foreground,
                          size: AppSpacing.iconMd,
                        ),
                      ),
                      AppSpacing.gapHMd,
                      Expanded(
                        child: Text(
                          expense.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      AppSpacing.gapHSm,
                      AnAmountText(
                        amount: expense.amount,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: AppSpacing.borderThin),
                if (expense.isVariableAmount && !isEnded)
                  ListTile(
                    key: const Key('quick_action_update_bill'),
                    leading: const Icon(Icons.receipt_long_rounded),
                    title: Text(l10n.expenseQuickActionsUpdateBill),
                    onTap: () => Navigator.of(context).pop(ExpenseQuickAction.updateLastBill),
                  ),
                if (!isEnded && !isPaused)
                  ListTile(
                    key: const Key('quick_action_pause'),
                    leading: const Icon(Icons.pause_circle_outline_rounded),
                    title: Text(l10n.expenseQuickActionsPause),
                    onTap: () => Navigator.of(context).pop(ExpenseQuickAction.pause),
                  ),
                if (!isEnded && isPaused)
                  ListTile(
                    key: const Key('quick_action_resume'),
                    leading: const Icon(Icons.play_circle_outline_rounded),
                    title: Text(l10n.expenseQuickActionsResume),
                    onTap: () => Navigator.of(context).pop(ExpenseQuickAction.resume),
                  ),
                ListTile(
                  key: const Key('quick_action_edit'),
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l10n.expenseQuickActionsEdit),
                  onTap: () => Navigator.of(context).pop(ExpenseQuickAction.edit),
                ),
                ListTile(
                  key: const Key('quick_action_details'),
                  leading: const Icon(Icons.info_outline_rounded),
                  title: Text(l10n.expenseQuickActionsDetails),
                  onTap: () => Navigator.of(context).pop(ExpenseQuickAction.viewDetails),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
