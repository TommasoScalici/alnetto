import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/features/expenses/application/expense_form_controller.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/contract_change_intent_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_notes_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_reminder_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_title_category_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_variable_amount_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/hero_amount_field.dart';
import 'package:alnetto/features/expenses/presentation/widgets/unsaved_changes_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_editor_dialog.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Screen for creating a new recurring expense or editing an existing one.
class ExpenseFormScreen extends ConsumerStatefulWidget {
  /// Creates an [ExpenseFormScreen].
  const ExpenseFormScreen({this.expenseId, super.key});

  /// Optional identifier when editing an existing expense.
  final String? expenseId;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isInitialized = false;
  bool _showValidationErrors = false;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _syncControllers(ExpenseFormState formState) {
    if (!_isInitialized) {
      _isInitialized = true;
      _titleController.text = formState.title;
      _amountController.text = formState.amountText;
      _notesController.text = formState.notes ?? '';
    }
  }

  void _onAmountChanged(String val, ExpenseFormController notifier) {
    notifier.setAmountText(val);
    if (_showValidationErrors) setState(() => _showValidationErrors = false);
  }

  Future<void> _openNewCategoryDialog(
    BuildContext context,
    ExpenseFormController notifier,
    Iterable<Category> existingCategories,
  ) => CategoryEditorDialog.show(
    context,
    existingCategories: existingCategories,
    onSave: ({required colorKey, required iconKey, required name}) =>
        notifier.createAndSelectSecondaryCategory(name: name, iconKey: iconKey, colorKey: colorKey),
  );

  Future<void> _submit(ExpenseFormController notifier, ExpenseFormState? formState) async {
    setState(() => _showValidationErrors = true);
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final isAmountValid = formState?.isAmountValid ?? false;
    if (!isFormValid || !isAmountValid || formState == null) return;

    ContractChangeIntent? contractIntent;
    if (formState.requiresContractChangeConfirmation(ref.read(clockProvider).now())) {
      contractIntent = await ContractChangeIntentSheet.show(context);
      if (contractIntent == null) return;
    }

    final success = await notifier.saveExpense(contractIntent: contractIntent);
    if (!success || !mounted) return;

    final successorId = ref
        .read(expenseFormControllerProvider(widget.expenseId))
        .asData
        ?.value
        .createdSuccessorId;
    final toast = widget.expenseId == null
        ? context.l10n.expenseFormCreatedToast
        : context.l10n.expenseFormUpdatedToast;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(toast)));
    if (successorId != null && GoRouter.maybeOf(context) != null) {
      ExpenseDetailRoute(id: successorId.value).go(context);
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else if (GoRouter.maybeOf(context) != null) {
      const ExpensesRoute().go(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asyncState = ref.watch(expenseFormControllerProvider(widget.expenseId));
    final notifier = ref.read(expenseFormControllerProvider(widget.expenseId).notifier);
    final isGloballyEnabled = ref.watch(
      currentProfileProvider.select((async) => async.value?.notificationsEnabled ?? false),
    );

    return UnsavedChangesGuard(
      hasUnsavedChanges: asyncState.asData?.value.hasUnsavedChanges ?? false,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.expenseId == null ? l10n.expenseFormNewTitle : l10n.expenseFormEditTitle,
          ),
          actions: [
            IconButton(
              key: const Key('expense_form_save_app_bar_button'),
              icon: const Icon(Icons.check),
              tooltip: l10n.expenseFormSaveAction,
              onPressed: asyncState.asData?.value.isSubmitting ?? false
                  ? null
                  : () => _submit(notifier, asyncState.asData?.value),
            ),
          ],
        ),
        body: asyncState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text(err.toString())),
          data: (formState) {
            _syncControllers(formState);
            final errorText = formState.saveFailure != null
                ? context.localizeFailure(formState.saveFailure!)
                : (formState.errorMessage != null && formState.errorMessage!.isNotEmpty
                      ? l10n.expenseFormSaveError
                      : null);
            return Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (errorText != null)
                    ExpenseFormErrorBanner(
                      key: const Key('expense_form_error_banner'),
                      message: errorText,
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
                            controller: _amountController,
                            currency: formState.currency,
                            label: formState.isVariableAmount
                                ? l10n.expenseFormAmountEstimateLabel
                                : null,
                            onChanged: (val) => _onAmountChanged(val, notifier),
                            onPresetSelected: (val) {
                              _amountController.text = val;
                              _onAmountChanged(val, notifier);
                            },
                            errorText:
                                ((_showValidationErrors || formState.amountText.isNotEmpty) &&
                                    !formState.isAmountValid)
                                ? (formState.isAmountTooHigh
                                      ? l10n.expenseFormAmountTooHigh
                                      : l10n.expenseFormAmountInvalid)
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          ExpenseTitleCategoryCard(
                            controller: _titleController,
                            formState: formState,
                            onTitleChanged: (val) => notifier.setTitle(
                              val,
                              languageCode: Localizations.localeOf(context).languageCode,
                            ),
                            onSuggestionSelected: notifier.applySuggestion,
                            onPrimaryCategoryChanged: notifier.setPrimaryCategory,
                            onSecondaryCategoryToggled: notifier.toggleSecondaryCategory,
                            onAddSecondaryTagPressed: () => _openNewCategoryDialog(
                              context,
                              notifier,
                              formState.availableCategories,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          ExpenseVariableAmountCard(
                            isVariableAmount: formState.isVariableAmount,
                            onVariableAmountToggled: (val) =>
                                notifier.setVariableAmount(isVariable: val),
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
                          ExpenseNotesCard(
                            controller: _notesController,
                            onChanged: notifier.setNotes,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          ExpenseReminderCard(
                            reminderEnabled: formState.reminderEnabled,
                            isGloballyEnabled: isGloballyEnabled,
                            onReminderToggled: (enabled) =>
                                notifier.setReminderEnabled(enabled: enabled),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          ExpenseFormSubmitButton(
                            isSubmitting: formState.isSubmitting,
                            onPressed: () => _submit(notifier, formState),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
