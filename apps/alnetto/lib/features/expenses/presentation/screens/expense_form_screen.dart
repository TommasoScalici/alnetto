import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/app/widgets/app_error_view.dart';
import 'package:alnetto/features/expenses/application/expense_form_controller.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/contract_change_intent_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_body.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_icon_picker_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/unsaved_changes_dialog.dart';
import 'package:alnetto/features/profile/infrastructure/pro_waitlist_service.dart';
import 'package:alnetto/features/profile/presentation/widgets/pro_paywall_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_editor_dialog.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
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
  final GlobalKey _amountFieldKey = GlobalKey();
  final GlobalKey _titleFieldKey = GlobalKey();
  final _amountFocusNode = FocusNode();
  final _titleFocusNode = FocusNode();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isInitialized = false;
  bool _showValidationErrors = false;

  @override
  void dispose() {
    _amountFocusNode.dispose();
    _titleFocusNode.dispose();
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _syncControllers(ExpenseFormState s, String localeTag, ExpenseFormController notifier) {
    if (!_isInitialized) {
      _isInitialized = true;
      _titleController.text = s.title;
      _notesController.text = s.notes ?? '';
      _amountController.text = (s.originalExpense != null && s.locale != localeTag)
          ? CurrencyFormatter.format(
              s.originalExpense!.amount,
              locale: localeTag,
              includeSymbol: false,
            )
          : s.amountText;
    }
    if (s.locale != localeTag) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => mounted ? notifier.setLocale(localeTag) : null,
      );
    }
  }

  void _onAmountChanged(String val, ExpenseFormController notifier, String localeTag) {
    notifier.setAmountText(val, locale: localeTag);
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

  Future<void> _onIconBadgeTap(
    ExpenseFormState formState,
    ExpenseFormController notifier, {
    required bool isPro,
  }) async {
    if (!isPro) {
      await ProPaywallBottomSheet.show(context, source: ProPaywallSource.expenseIconGate);
      return;
    }
    final primary = formState.selectedPrimaryCategory;
    final result = await ExpenseIconPickerSheet.show(
      context,
      currentExplicitIconKey: formState.iconKey,
      autoDetectedIconKey: ExpenseIconDetector.detect(
        formState.title,
        primaryCategoryIconKey: primary?.iconKey,
      ),
      primaryCategoryIconKey: primary?.iconKey,
      primaryCategoryColorKey: primary?.colorKey,
    );
    if (result != null && mounted) {
      notifier.setIconKey(result.iconKey);
    }
  }

  void _focusFirstInvalidField({required bool isAmountValid}) {
    final l10n = context.l10n;
    final announcement = isAmountValid
        ? l10n.expenseFormValidationTitleAnnouncement
        : l10n.expenseFormValidationAmountAnnouncement;
    unawaited(HapticFeedback.heavyImpact());
    unawaited(
      SemanticsService.sendAnnouncement(View.of(context), announcement, Directionality.of(context)),
    );

    final targetKey = isAmountValid ? _titleFieldKey : _amountFieldKey;
    final targetFocus = isAmountValid ? _titleFocusNode : _amountFocusNode;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final targetContext = targetKey.currentContext;
      if (targetContext != null) {
        Scrollable.ensureVisible(
          targetContext,
          duration: AppMotion.medium,
          curve: Curves.easeOutCubic,
          alignment: 0.2,
        );
      }
      targetFocus.requestFocus();
    });
  }

  Future<void> _submit(ExpenseFormController notifier, ExpenseFormState? formState) async {
    setState(() => _showValidationErrors = true);
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final isAmountValid = formState?.isAmountValid ?? false;
    if (!isFormValid || !isAmountValid || formState == null) {
      _focusFirstInvalidField(isAmountValid: isAmountValid);
      return;
    }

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
    final activeLocale = Localizations.localeOf(context);
    final localeTag = activeLocale.toLanguageTag();
    final asyncState = ref.watch(expenseFormControllerProvider(widget.expenseId));
    final notifier = ref.read(expenseFormControllerProvider(widget.expenseId).notifier);
    final isGloballyEnabled = ref.watch(
      currentProfileProvider.select((async) => async.value?.notificationsEnabled ?? false),
    );
    final isPro = ref.watch(
      currentProfileProvider.select((async) => async.value?.tier.isPro ?? false),
    );

    return UnsavedChangesGuard(
      hasUnsavedChanges: asyncState.asData?.value.hasUnsavedChanges ?? false,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.expenseId == null ? l10n.expenseFormNewTitle : l10n.expenseFormEditTitle,
          ),
        ),
        body: asyncState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => AppErrorView(
            onRetry: () => ref.invalidate(expenseFormControllerProvider(widget.expenseId)),
          ),
          data: (formState) {
            _syncControllers(formState, localeTag, notifier);
            return ExpenseFormBody(
              formKey: _formKey,
              amountFieldKey: _amountFieldKey,
              titleFieldKey: _titleFieldKey,
              amountFocusNode: _amountFocusNode,
              titleFocusNode: _titleFocusNode,
              formState: formState,
              notifier: notifier,
              amountController: _amountController,
              titleController: _titleController,
              notesController: _notesController,
              localeTag: localeTag,
              languageCode: activeLocale.languageCode,
              isGloballyEnabled: isGloballyEnabled,
              showValidationErrors: _showValidationErrors,
              isPro: isPro,
              onIconBadgeTap: () => _onIconBadgeTap(formState, notifier, isPro: isPro),
              onAmountChanged: (val) => _onAmountChanged(val, notifier, localeTag),
              onPresetSelected: (val) {
                _amountController.text = val;
                _onAmountChanged(val, notifier, localeTag);
              },
              onAddSecondaryTagPressed: () =>
                  _openNewCategoryDialog(context, notifier, formState.availableCategories),
              onSubmit: () => _submit(notifier, formState),
            );
          },
        ),
      ),
    );
  }
}
