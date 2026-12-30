import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_cards.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_hero_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_installment_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_lifecycle_actions.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_reminder_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_variable_card.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Pure scrollable detail body for an expense, decoupled from Riverpod providers.
class ExpenseDetailBody extends StatelessWidget {
  /// Creates an [ExpenseDetailBody].
  const ExpenseDetailBody({
    required this.state,
    required this.profile,
    required this.onUpdateLastBill,
    required this.onToggleReminder,
    required this.onPause,
    required this.onResume,
    required this.onTerminate,
    this.onRestore,
    super.key,
  });

  /// Active expense detail state.
  final ExpenseDetailState state;

  /// Current user profile used for global reminder settings.
  final UserProfile? profile;

  /// Callback invoked when updating a variable bill amount and date.
  final Future<void> Function({required Money amount, required DateTime date}) onUpdateLastBill;

  /// Callback invoked when toggling the expense-level reminder switch.
  final Future<void> Function() onToggleReminder;

  /// Callback invoked when pausing the expense.
  final Future<void> Function({DateTime? until}) onPause;

  /// Callback invoked when resuming a paused expense.
  final Future<void> Function() onResume;

  /// Callback invoked when terminating the expense contract.
  final Future<void> Function() onTerminate;

  /// Optional callback invoked to restore a previous [Expense] snapshot on Undo.
  final Future<void> Function(Expense previousSnapshot)? onRestore;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final l10n = context.l10n;
    final globallyEnabled = profile?.notificationsEnabled ?? false;
    final daysBefore = profile?.reminderDaysBefore ?? 1;
    final hour = profile?.reminderHour ?? 9;
    final minute = profile?.reminderMinute ?? 0;
    final timeFormatted = '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.isEnded) ...[
            ExpenseDetailEndedBanner(message: l10n.expenseDetailEndedBanner),
            const SizedBox(height: AppSpacing.md),
          ] else if (state.isPaused) ...[
            ExpenseDetailPausedBanner(message: l10n.expenseDetailPausedBanner),
            const SizedBox(height: AppSpacing.md),
          ],
          ExpenseDetailHeroCard(state: state),
          const SizedBox(height: AppSpacing.lg),
          ExpenseDetailCategoriesSection(state: state),
          const SizedBox(height: AppSpacing.lg),
          ExpenseDetailRecurrenceCard(state: state, locale: locale, l10n: l10n),
          if (state.expense.isVariableAmount) ...[
            const SizedBox(height: AppSpacing.lg),
            ExpenseDetailVariableCard(state: state, onBillUpdated: onUpdateLastBill),
          ],
          if (!state.isEnded) ...[
            const SizedBox(height: AppSpacing.lg),
            ExpenseDetailReminderCard(
              reminderEnabled: state.expense.reminderEnabled,
              isGloballyEnabled: globallyEnabled,
              reminderDaysBefore: daysBefore,
              reminderTimeFormatted: timeFormatted,
              onReminderToggled: (_) => onToggleReminder(),
            ),
          ],
          if (state.isInstallment) ...[
            const SizedBox(height: AppSpacing.lg),
            ExpenseDetailInstallmentCard(state: state),
          ],
          if (state.notes != null) ...[
            const SizedBox(height: AppSpacing.lg),
            ExpenseDetailNotesCard(notes: state.notes!),
          ],
          if (!state.isEnded) ...[
            const SizedBox(height: AppSpacing.xl),
            ExpenseDetailLifecycleActions(
              state: state,
              onPause: onPause,
              onResume: onResume,
              onTerminate: onTerminate,
              onRestore: onRestore,
            ),
          ],
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}
