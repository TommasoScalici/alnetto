import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/widgets/app_error_view.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_pause_sheet.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Section providing contractual suspension (pause/resume) and termination actions.
class ExpenseDetailLifecycleActions extends StatelessWidget {
  /// Creates an [ExpenseDetailLifecycleActions].
  const ExpenseDetailLifecycleActions({
    required this.state,
    required this.onPause,
    required this.onResume,
    required this.onTerminate,
    this.onRestore,
    super.key,
  });

  /// The active expense detail state.
  final ExpenseDetailState state;

  /// Callback invoked to pause the expense indefinitely or until `until`.
  final Future<void> Function({DateTime? until}) onPause;

  /// Callback invoked to resume a paused expense.
  final Future<void> Function() onResume;

  /// Callback invoked after confirming contract termination.
  final Future<void> Function() onTerminate;

  /// Optional callback invoked to restore a previous [Expense] snapshot on Undo.
  final Future<void> Function(Expense previousSnapshot)? onRestore;

  Future<void> _handlePauseResume(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final previous = state.expense;

    try {
      if (state.isPaused) {
        await onResume();
        if (context.mounted) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(l10n.expenseDetailResumedToast),
                action: onRestore != null
                    ? SnackBarAction(
                        label: l10n.commonUndo,
                        onPressed: () => unawaited(onRestore!(previous)),
                      )
                    : null,
              ),
            );
        }
      } else {
        final choice = await ExpensePauseSheet.show(context, referenceDate: state.now);
        if (choice == null || !context.mounted) return;
        await onPause(until: choice.untilDate);
        if (context.mounted) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(l10n.expenseDetailPausedToast),
                action: onRestore != null
                    ? SnackBarAction(
                        label: l10n.commonUndo,
                        onPressed: () => unawaited(onRestore!(previous)),
                      )
                    : null,
              ),
            );
        }
      }
    } on AppFailureException catch (e) {
      if (context.mounted) showAppErrorSnackBar(context, context.localizeFailure(e.failure));
    } on Object {
      if (context.mounted) showAppErrorSnackBar(context, l10n.commonActionFailedSnackbar);
    }
  }

  Future<void> _handleTerminate(BuildContext context) async {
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
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.expenseDetailTerminateConfirm),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await onTerminate();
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
  Widget build(BuildContext context) {
    if (state.isEnded) {
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonalIcon(
          onPressed: () => _handlePauseResume(context),
          icon: Icon(state.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded),
          label: Text(
            state.isPaused ? l10n.expenseDetailResumeAction : l10n.expenseDetailPauseAction,
          ),
        ),
        AppSpacing.gapVMd,
        OutlinedButton.icon(
          onPressed: () => _handleTerminate(context),
          icon: const Icon(Icons.event_busy_rounded),
          label: Text(l10n.expenseDetailTerminateAction),
        ),
      ],
    );
  }
}
