import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/features/expenses/application/expense_form_controller.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/category_tags_selector.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_date_fields.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_preview_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/recurrence_selector.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Screen for creating a new expense or editing an existing one.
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

  Future<void> _submit(ExpenseFormController notifier) async {
    if (!_formKey.currentState!.validate()) return;
    final success = await notifier.saveExpense();
    if (success && mounted) {
      final l10n = context.l10n;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.expenseId == null ? l10n.expenseFormCreatedToast : l10n.expenseFormUpdatedToast,
          ),
        ),
      );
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
                : () => _submit(notifier),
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
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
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
                  TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: l10n.expenseFormAmountLabel,
                      hintText: l10n.expenseFormAmountHint,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: notifier.setAmountText,
                    validator: (value) {
                      final parsed = CurrencyFormatter.tryParse(value);
                      if (parsed == null || !parsed.isPositive) {
                        return l10n.expenseFormAmountInvalid;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  RecurrenceSelector(
                    recurrence: formState.recurrence,
                    onRecurrenceChanged: notifier.setRecurrence,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ExpenseFormDateFields(
                    startDate: formState.startDate,
                    endDate: formState.endDate,
                    onStartDateChanged: notifier.setStartDate,
                    onEndDateChanged: notifier.setEndDate,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CategoryTagsSelector(
                    availableCategories: formState.availableCategories,
                    primaryCategoryId: formState.primaryCategoryId,
                    secondaryCategoryIds: formState.secondaryCategoryIds,
                    onPrimaryCategoryChanged: notifier.setPrimaryCategory,
                    onSecondaryCategoryToggled: notifier.toggleSecondaryCategory,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: l10n.expenseFormNotesLabel,
                      hintText: l10n.expenseFormNotesHint,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: notifier.setNotes,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ExpenseFormPreviewCard(
                    monthlyEquivalent: formState.monthlyEquivalent,
                    totalInstallments: formState.totalInstallments,
                    totalContractAmount: formState.totalContractAmount,
                    isIndefinite: formState.endDate == null,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton.icon(
                    key: const Key('expense_form_save_bottom_button'),
                    icon: formState.isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: Text(l10n.expenseFormSaveAction),
                    onPressed: formState.isSubmitting ? null : () => _submit(notifier),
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
