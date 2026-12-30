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

/// Scrollable form body with a sticky bottom submit bar for creating or editing an expense.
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
    this.amountFieldKey,
    this.titleFieldKey,
    this.amountFocusNode,
    this.titleFocusNode,
    this.isPro = false,
    this.onIconBadgeTap,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final ExpenseFormState formState;
  final ExpenseFormController notifier;
  final TextEditingController amountController;
  final TextEditingController titleController;
  final TextEditingController notesController;
  final String localeTag;
  final String languageCode;
  final bool isGloballyEnabled;
  final bool showValidationErrors;
  final ValueChanged<String> onAmountChanged;
  final ValueChanged<String> onPresetSelected;
  final VoidCallback onAddSecondaryTagPressed;
  final VoidCallback onSubmit;
  final GlobalKey? amountFieldKey;
  final GlobalKey? titleFieldKey;
  final FocusNode? amountFocusNode;
  final FocusNode? titleFocusNode;
  final bool isPro;
  final VoidCallback? onIconBadgeTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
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
                  KeyedSubtree(
                    key: amountFieldKey,
                    child: HeroAmountField(
                      controller: amountController,
                      focusNode: amountFocusNode,
                      currency: formState.currency,
                      label: formState.isVariableAmount
                          ? l10n.expenseFormAmountEstimateLabel
                          : null,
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
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  ExpenseTitleCategoryCard(
                    controller: titleController,
                    formState: formState,
                    titleFieldKey: titleFieldKey,
                    titleFocusNode: titleFocusNode,
                    isPro: isPro,
                    onIconBadgeTap: onIconBadgeTap,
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
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: AppSpacing.insetsLg,
                child: ExpenseFormSubmitButton(
                  isSubmitting: formState.isSubmitting,
                  onPressed: onSubmit,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
