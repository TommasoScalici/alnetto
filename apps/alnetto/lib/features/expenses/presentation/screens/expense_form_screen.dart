import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/features/expenses/application/expense_form_controller.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/cadence_day_strip.dart';
import 'package:alnetto/features/expenses/presentation/widgets/duration_plan_section.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/hero_amount_field.dart';
import 'package:alnetto/features/expenses/presentation/widgets/system_category_grid.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_editor_dialog.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  bool _isInitialized = false;
  bool _showValidationErrors = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _amountController = TextEditingController();
    _notesController = TextEditingController();
  }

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

  Future<void> _openNewCategoryDialog(BuildContext context, ExpenseFormController notifier) async {
    await CategoryEditorDialog.show(
      context,
      onSave: ({required colorKey, required iconKey, required name}) {
        unawaited(
          notifier.createAndSelectSecondaryCategory(
            name: name,
            iconKey: iconKey,
            colorKey: colorKey,
          ),
        );
      },
    );
  }

  Future<void> _submit(ExpenseFormController notifier, ExpenseFormState? formState) async {
    setState(() => _showValidationErrors = true);
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final isAmountValid = formState?.isAmountValid ?? false;
    if (!isFormValid || !isAmountValid) return;
    final success = await notifier.saveExpense();
    if (success && mounted) {
      final toast = widget.expenseId == null
          ? context.l10n.expenseFormCreatedToast
          : context.l10n.expenseFormUpdatedToast;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(toast)));
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else if (GoRouter.maybeOf(context) != null) {
        const ExpensesRoute().go(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asyncState = ref.watch(expenseFormControllerProvider(widget.expenseId));
    final notifier = ref.read(expenseFormControllerProvider(widget.expenseId).notifier);

    return Scaffold(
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
          return Form(
            key: _formKey,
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
                  ExpenseFormCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          key: const Key('expense_form_title_text_field'),
                          controller: _titleController,
                          decoration: InputDecoration(
                            labelText: l10n.expenseFormTitleLabel,
                            hintText: l10n.expenseFormTitleHint,
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: notifier.setTitle,
                          validator: (value) => (value == null || value.trim().isEmpty)
                              ? l10n.expenseFormTitleRequired
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SystemCategoryGrid(
                          availableCategories: formState.availableCategories,
                          primaryCategoryId: formState.primaryCategoryId,
                          secondaryCategoryIds: formState.secondaryCategoryIds,
                          onPrimaryCategoryChanged: notifier.setPrimaryCategory,
                          onSecondaryCategoryToggled: notifier.toggleSecondaryCategory,
                          onAddSecondaryTagPressed: () => _openNewCategoryDialog(context, notifier),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ExpenseFormCard(
                    child: CadenceDayStrip(
                      recurrence: formState.recurrence,
                      startDate: formState.startDate,
                      onRecurrenceChanged: notifier.setRecurrence,
                      onDebitDayChanged: notifier.setDebitDay,
                      onWeeklyDayChanged: notifier.setWeeklyDay,
                      onYearlyMonthAndDayChanged: (month, day) =>
                          notifier.setYearlyMonthAndDay(month: month, dayOfMonth: day),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ExpenseFormCard(
                    child: DurationPlanSection(
                      isContinuous: formState.isContinuous,
                      startDate: formState.startDate,
                      endDate: formState.endDate,
                      totalInstallments: formState.totalInstallments,
                      yearlyEstimatedCost: formState.yearlyEstimatedCost,
                      totalContractAmount: formState.totalContractAmount,
                      onContinuousToggled: (isContinuous) => isContinuous
                          ? notifier.setDurationContinuous()
                          : notifier.setDurationTerminated(),
                      onStartDateChanged: notifier.setStartDate,
                      onInstallmentsChanged: notifier.setInstallmentsCount,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ExpenseFormCard(
                    child: TextFormField(
                      key: const Key('expense_form_notes_text_field'),
                      controller: _notesController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: l10n.expenseFormNotesLabel,
                        hintText: l10n.expenseFormNotesHint,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: notifier.setNotes,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton.icon(
                    key: const Key('expense_form_save_bottom_button'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(AppSpacing.buttonHeightLg),
                    ),
                    icon: formState.isSubmitting
                        ? const SizedBox(
                            width: AppSpacing.iconMd,
                            height: AppSpacing.iconMd,
                            child: CircularProgressIndicator(strokeWidth: AppSpacing.borderThick),
                          )
                        : const Icon(Icons.bookmark_added_rounded),
                    label: Text(l10n.expenseFormSaveAction),
                    onPressed: formState.isSubmitting ? null : () => _submit(notifier, formState),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
