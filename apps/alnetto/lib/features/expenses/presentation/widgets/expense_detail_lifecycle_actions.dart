import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/widgets/app_error_view.dart';
import 'package:alnetto/features/expenses/application/expense_detail_controller.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_pause_sheet.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Section providing contractual suspension (pause/resume) and termination actions.
class ExpenseDetailLifecycleActions extends ConsumerWidget {
  /// Creates an [ExpenseDetailLifecycleActions].
  const ExpenseDetailLifecycleActions({required this.state, required this.expenseId, super.key});

  /// The active expense detail state.
  final ExpenseDetailState state;

  /// The unique identifier of the expense.
  final String expenseId;

  Future<void> _handlePauseResume(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final notifier = ref.read(expenseDetailControllerProvider(expenseId).notifier);

    try {
      if (state.isPaused) {
        await notifier.resumeExpense();
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.expenseDetailResumedToast)));
        }
      } else {
        final choice = await ExpensePauseSheet.show(context);
        if (choice == null || !context.mounted) return;
        await notifier.pauseExpense(until: choice.untilDate);
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.expenseDetailPausedToast)));
        }
      }
    } on AppFailureException catch (e) {
      if (context.mounted) showAppErrorSnackBar(context, context.localizeFailure(e.failure));
    } on Object {
      if (context.mounted) showAppErrorSnackBar(context, l10n.commonActionFailedSnackbar);
    }
  }

  Future<void> _handleTerminate(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.expenseDetailTerminateDialogTitle),
        content: Text(l10n.expenseDetailTerminateDialogMessage),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.expenseDetailTerminateConfirm),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(expenseDetailControllerProvider(expenseId).notifier).terminateContract();
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.expenseDetailTerminatedToast)));
        }
      } on AppFailureException catch (e) {
        if (context.mounted) showAppErrorSnackBar(context, context.localizeFailure(e.failure));
      } on Object {
        if (context.mounted) showAppErrorSnackBar(context, l10n.commonActionFailedSnackbar);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.isEnded) {
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonalIcon(
          onPressed: () => _handlePauseResume(context, ref),
          icon: Icon(state.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded),
          label: Text(
            state.isPaused ? l10n.expenseDetailResumeAction : l10n.expenseDetailPauseAction,
          ),
        ),
        AppSpacing.gapVMd,
        OutlinedButton.icon(
          onPressed: () => _handleTerminate(context, ref),
          icon: const Icon(Icons.event_busy_rounded),
          label: Text(l10n.expenseDetailTerminateAction),
        ),
      ],
    );
  }
}
