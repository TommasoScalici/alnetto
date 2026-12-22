import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/widgets/app_inline_error_banner.dart';
import 'package:alnetto/features/expenses/application/expense_form_controller.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_notes_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_reminder_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_title_category_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_variable_amount_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/hero_amount_field.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Scrollable form body for creating or editing a recurring expense.
class ExpenseFormBody extends StatelessWidget {
  /// Creates an [ExpenseFormBody].
  const ExpenseFormBody({
    required this.formKey,
    required this.formState,
    required this.notifier,
    required this.amountController,
    required this.titleController,
    required this.notesController,
    required this.localeTag,
    required this.languageCode,
    required this.isGloballyEnabled,
    required this.showValidationErrors,
    required this.onAmountChanged,
    required this.onPresetSelected,
    required this.onAddSecondaryTagPressed,
    required this.onSubmit,
    super.key,
  });

  /// Form validation key.
  final GlobalKey<FormState> formKey;

  /// Current immutable form state.
  final ExpenseFormState formState;

  /// Form state controller.
  final ExpenseFormController notifier;

  /// Controller for the amount input field.
  final TextEditingController amountController;

  /// Controller for the title input field.
  final TextEditingController titleController;

  /// Controller for the notes input field.
  final TextEditingController notesController;

  /// Active locale BCP 47 tag.
  final String localeTag;

  /// Active locale language code.
  final String languageCode;

  /// Whether global deadline notifications are enabled.
  final bool isGloballyEnabled;

  /// Whether inline validation errors should be displayed.
  final bool showValidationErrors;

  /// Callback when amount text changes.
  final ValueChanged<String> onAmountChanged;

  /// Callback when a quick amount preset is tapped.
  final ValueChanged<String> onPresetSelected;

  /// Callback when the add-tag button is pressed.
  final VoidCallback onAddSecondaryTagPressed;

  /// Callback when the user submits the form.
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final errorText = formState.saveFailure != null
        ? context.localizeFailure(formState.saveFailure!)
        : (formState.errorMessage != null && formState.errorMessage!.isNotEmpty
              ? l10n.expenseFormSaveError
              : null);

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (errorText != null)
            AppInlineErrorBanner(
              key: const Key('expense_form_error_banner'),
              message: errorText,
              margin: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              dismissButtonKey: const Key('expense_form_error_dismiss_button'),
              onDismiss: notifier.clearError,
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HeroAmountField(
                    controller: amountController,
                    currency: formState.currency,
                    label: formState.isVariableAmount ? l10n.expenseFormAmountEstimateLabel : null,
                    onChanged: onAmountChanged,
                    onPresetSelected: onPresetSelected,
                    errorText:
                        ((showValidationErrors || formState.amountText.isNotEmpty) &&
                            !formState.isAmountValid)
                        ? (formState.isAmountTooHigh
                              ? l10n.expenseFormAmountTooHigh
                              : l10n.expenseFormAmountInvalid)
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  ExpenseTitleCategoryCard(
                    controller: titleController,
                    formState: formState,
                    onTitleChanged: (val) => notifier.setTitle(val, languageCode: languageCode),
                    onSuggestionSelected: notifier.applySuggestion,
                    onPrimaryCategoryChanged: notifier.setPrimaryCategory,
                    onSecondaryCategoryToggled: notifier.toggleSecondaryCategory,
                    onAddSecondaryTagPressed: onAddSecondaryTagPressed,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ExpenseVariableAmountCard(
                    isVariableAmount: formState.isVariableAmount,
                    onVariableAmountToggled: (val) => notifier.setVariableAmount(isVariable: val),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ExpenseFormScheduleSection(
                    formState: formState,
                    onRecurrenceChanged: notifier.setRecurrence,
                    onDebitDayChanged: notifier.setDebitDay,
                    onWeeklyDayChanged: notifier.setWeeklyDay,
                    onYearlyMonthAndDayChanged: (month, day) =>
                        notifier.setYearlyMonthAndDay(month: month, dayOfMonth: day),
                    onContinuousToggled: (isContinuous) => isContinuous
                        ? notifier.setDurationContinuous()
                        : notifier.setDurationTerminated(),
                    onStartDateChanged: notifier.setStartDate,
                    onInstallmentsChanged: notifier.setInstallmentsCount,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ExpenseNotesCard(controller: notesController, onChanged: notifier.setNotes),
                  const SizedBox(height: AppSpacing.lg),
                  ExpenseReminderCard(
                    reminderEnabled: formState.reminderEnabled,
                    isGloballyEnabled: isGloballyEnabled,
                    onReminderToggled: (enabled) => notifier.setReminderEnabled(enabled: enabled),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  ExpenseFormSubmitButton(
                    isSubmitting: formState.isSubmitting,
                    onPressed: onSubmit,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
