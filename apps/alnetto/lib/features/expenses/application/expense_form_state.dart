import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart' hide Category;

/// Form state for creating or editing a recurring expense.
@immutable
final class ExpenseFormState {
  /// Creates an [ExpenseFormState].
  const ExpenseFormState({
    required this.expenseId,
    required this.title,
    required this.amountText,
    required this.recurrence,
    required this.primaryCategoryId,
    required this.secondaryCategoryIds,
    required this.startDate,
    this.currency = Currency.eur,
    this.locale,
    this.originalExpense,
    this.endDate,
    this.notes,
    this.isPaused = false,
    this.reminderEnabled = true,
    this.isVariableAmount = false,
    this.lastBilledAmount,
    this.lastBilledDate,
    this.iconKey,
    this.availableCategories = const [],
    this.suggestions = const [],
    this.hasUserManuallySelectedPrimaryCategory = false,
    this.isAnalyzingTitle = false,
    this.isSubmitting = false,
    this.createdSuccessorId,
    this.saveFailure,
    this.errorMessage,
  });

  /// Factory creating the default state for a new recurring expense.
  factory ExpenseFormState.initial({
    required DateTime today,
    required Currency currency,
    required List<Category> categories,
    String? locale,
  }) {
    return ExpenseFormState(
      expenseId: null,
      title: '',
      amountText: '',
      currency: currency,
      locale: locale,
      recurrence: Monthly(today.day),
      primaryCategoryId: categories.isNotEmpty ? categories.first.id : null,
      secondaryCategoryIds: const {},
      startDate: today,
      availableCategories: categories,
    );
  }

  /// Factory initializing the form state from an existing [Expense] entity.
  factory ExpenseFormState.fromExpense({
    required Expense expense,
    required List<Category> categories,
    String? locale,
  }) {
    return ExpenseFormState(
      expenseId: expense.id.value,
      title: expense.title,
      amountText: CurrencyFormatter.format(expense.amount, locale: locale, includeSymbol: false),
      currency: expense.amount.currency,
      locale: locale,
      recurrence: expense.recurrence,
      primaryCategoryId: expense.primaryCategory,
      secondaryCategoryIds: expense.secondaryCategories.toSet(),
      startDate: expense.startDate,
      endDate: expense.endDate,
      notes: expense.notes,
      isPaused: expense.isPaused,
      reminderEnabled: expense.reminderEnabled,
      isVariableAmount: expense.isVariableAmount,
      lastBilledAmount: expense.lastBilledAmount,
      lastBilledDate: expense.lastBilledDate,
      iconKey: expense.iconKey,
      originalExpense: expense,
      availableCategories: categories,
      hasUserManuallySelectedPrimaryCategory: true,
    );
  }

  static const Object _sentinel = Object();

  /// Original expense entity before editing, or null if creating a new expense.
  final Expense? originalExpense;

  /// Identifier of the expense if editing, or null if creating a new expense.
  final String? expenseId;

  /// User-entered title of the expense.
  final String title;

  /// Raw text input for the expense monetary amount.
  final String amountText;

  /// Currency for this recurring expense amount (defaults to EUR or inherited from base income).
  final Currency currency;

  /// Active locale tag used to format and parse [amountText].
  final String? locale;

  /// Recurrence rule defining how frequently the expense repeats.
  final Recurrence recurrence;

  /// Primary category for macro statistical partitioning (mandatory).
  final CategoryId? primaryCategoryId;

  /// Secondary categories or tags for filtering and visual context.
  final Set<CategoryId> secondaryCategoryIds;

  /// Effective starting date of the expense recurrence contract.
  final DateTime startDate;

  /// Optional termination date of the expense contract.
  final DateTime? endDate;

  /// Optional free-text notes and contractual clauses.
  final String? notes;

  /// Whether the recurring expense is currently paused.
  final bool isPaused;

  /// Whether deadline reminders are enabled for this expense.
  final bool reminderEnabled;

  /// Whether the recurring expense has a variable / floating amount (e.g. utility bills).
  final bool isVariableAmount;

  /// The amount of the last received bill, if recorded.
  final Money? lastBilledAmount;

  /// The date of the last received bill, if recorded.
  final DateTime? lastBilledDate;

  /// Explicit icon key override (`null` = auto-detect, `'none'` = category fallback).
  final String? iconKey;

  /// All selectable categories from persistence.
  final List<Category> availableCategories;

  /// List of smart categorization suggestions generated for the current title.
  final List<CategorySuggestion> suggestions;

  /// Whether the user has explicitly selected a primary category, disabling automatic autofill overwrite.
  final bool hasUserManuallySelectedPrimaryCategory;

  /// Whether title analysis is in progress.
  final bool isAnalyzingTitle;

  /// Whether an asynchronous save operation is in progress.
  final bool isSubmitting;

  /// Identifier of the newly created successor contract when contract succession completes.
  final ExpenseId? createdSuccessorId;

  /// Typed domain or storage failure from the last save attempt, if any.
  final AppFailure? saveFailure;

  /// Error message from validation or failure during submission.
  final String? errorMessage;

  /// Whether the form currently holds a submission error to display.
  bool get hasError => saveFailure != null || (errorMessage != null && errorMessage!.isNotEmpty);

  /// Whether the user has modified any field relative to the initial state.
  bool get hasUnsavedChanges {
    final original = originalExpense;
    if (original == null) {
      return title.trim().isNotEmpty ||
          amountText.trim().isNotEmpty ||
          (notes?.trim().isNotEmpty ?? false) ||
          secondaryCategoryIds.isNotEmpty ||
          endDate != null ||
          isVariableAmount ||
          iconKey != null ||
          !reminderEnabled ||
          hasUserManuallySelectedPrimaryCategory;
    }

    final amountChanged = parsedAmount != original.amount;
    final notesChanged = (notes?.trim() ?? '') != (original.notes?.trim() ?? '');

    return title.trim() != original.title.trim() ||
        amountChanged ||
        recurrence != original.recurrence ||
        primaryCategoryId != original.primaryCategory ||
        !setEquals(secondaryCategoryIds, original.secondaryCategories.toSet()) ||
        startDate != original.startDate ||
        endDate != original.endDate ||
        notesChanged ||
        iconKey != original.iconKey ||
        reminderEnabled != original.reminderEnabled ||
        isVariableAmount != original.isVariableAmount;
  }

  /// Indicates whether the form operates in edit mode.
  bool get isEditing => expenseId != null;

  /// Whether the recurring expense is continuous with no scheduled termination date.
  bool get isContinuous => endDate == null;

  /// Estimated annual cost for continuous expenses computed directly from recurrence and amount.
  Money? get yearlyEstimatedCost =>
      isAmountValid ? recurrence.toYearlyEquivalent(parsedAmount!) : null;

  /// Maximum permitted single recurring expense amount in minor units (999,999.99 EUR = 99,999,999 cents).
  static const int maxExpenseMinorUnits = Money.maxAllowedMinorUnits;

  /// Parsed monetary amount from [amountText].
  Money? get parsedAmount =>
      CurrencyFormatter.tryParse(amountText, currency: currency, locale: locale);

  /// Whether the title is non-empty.
  bool get isTitleValid => title.trim().isNotEmpty;

  /// Whether the entered amount exceeds the allowable upper bound (€999,999.99).
  bool get isAmountTooHigh {
    final parsed = parsedAmount;
    if (parsed != null) {
      return parsed.minorUnits > maxExpenseMinorUnits;
    }
    return amountText.trim().length > 10;
  }

  /// Whether the entered amount is parsed, strictly positive, and within allowable limits.
  bool get isAmountValid =>
      parsedAmount != null &&
      parsedAmount!.isPositive &&
      parsedAmount!.minorUnits <= maxExpenseMinorUnits;

  /// Whether a mandatory primary category is selected.
  bool get isCategoryValid => primaryCategoryId != null;

  /// Whether the end date is valid (null or not before [startDate]).
  bool get isEndDateValid => endDate == null || !endDate!.isBefore(startDate);

  /// Whether all form inputs pass domain integrity validation.
  bool get isValid => isTitleValid && isAmountValid && isCategoryValid && isEndDateValid;

  /// Real-time normalized monthly equivalent cost, or null if amount is invalid.
  Money? get monthlyEquivalent =>
      isAmountValid ? recurrence.toMonthlyEquivalent(parsedAmount!) : null;

  /// Total number of scheduled installments, or null if indefinite or invalid.
  int? get totalInstallments => (endDate == null || !isEndDateValid)
      ? null
      : recurrence.occurrencesBetween(startDate: startDate, endDate: endDate!);

  /// Total contract commitment amount across all installments, or null if indefinite.
  Money? get totalContractAmount {
    final parsed = parsedAmount;
    final installments = totalInstallments;
    if (parsed == null || installments == null) {
      return null;
    }
    return parsed * installments;
  }

  /// Resolved primary category entity.
  Category? get selectedPrimaryCategory =>
      availableCategories.where((c) => c.id == primaryCategoryId).firstOrNull;

  /// Effective icon key resolved via the 3-state model (`null` = category fallback).
  String? get resolvedExpenseIconKey => ExpenseIconDetector.resolveEffectiveIconKey(
    title: title,
    explicitIconKey: iconKey,
    primaryCategoryIconKey: selectedPrimaryCategory?.iconKey,
  );

  /// Resolved secondary category entities.
  List<Category> get selectedSecondaryCategories =>
      availableCategories.where((c) => secondaryCategoryIds.contains(c.id)).toList(growable: false);

  /// Recalculates the termination date if this form has a defined installment plan.
  DateTime? recalculateEndDate({required Recurrence recurrence, required DateTime startDate}) {
    final installments = totalInstallments;
    if (endDate == null || installments == null || installments < 1) {
      return endDate;
    }
    return recurrence.calculateEndDate(startDate: startDate, installments: installments);
  }

  /// Determines whether modifying this expense requires user confirmation between
  /// contract succession (keeping past months frozen) versus retroactive in-place edit.
  bool requiresContractChangeConfirmation(DateTime now) {
    final original = originalExpense;
    if (original == null) return false;

    // If the original contract started in the current month or future, changing it
    // does not affect closed past accounting periods.
    final startOfCurrentMonth = CalendarUtils.dateOnly(
      DateTime(now.year, now.month),
      asUtc: original.startDate.isUtc,
    );
    if (!original.startDate.isBefore(startOfCurrentMonth)) {
      return false;
    }

    final amountChanged = parsedAmount != null && parsedAmount != original.amount;
    final recurrenceChanged = recurrence != original.recurrence;
    final categoryChanged =
        primaryCategoryId != null && primaryCategoryId != original.primaryCategory;

    return amountChanged || recurrenceChanged || categoryChanged;
  }

  /// Creates a copy with selectively updated fields.
  ExpenseFormState copyWith({
    Object? expenseId = _sentinel,
    Object? originalExpense = _sentinel,
    String? title,
    String? amountText,
    Currency? currency,
    Object? locale = _sentinel,
    Recurrence? recurrence,
    Object? primaryCategoryId = _sentinel,
    Set<CategoryId>? secondaryCategoryIds,
    DateTime? startDate,
    Object? endDate = _sentinel,
    Object? notes = _sentinel,
    bool? isPaused,
    bool? reminderEnabled,
    bool? isVariableAmount,
    Object? lastBilledAmount = _sentinel,
    Object? lastBilledDate = _sentinel,
    Object? iconKey = _sentinel,
    List<Category>? availableCategories,
    List<CategorySuggestion>? suggestions,
    bool? hasUserManuallySelectedPrimaryCategory,
    bool? isAnalyzingTitle,
    bool? isSubmitting,
    Object? createdSuccessorId = _sentinel,
    Object? saveFailure = _sentinel,
    Object? errorMessage = _sentinel,
  }) {
    return ExpenseFormState(
      expenseId: identical(expenseId, _sentinel) ? this.expenseId : expenseId as String?,
      originalExpense: identical(originalExpense, _sentinel)
          ? this.originalExpense
          : originalExpense as Expense?,
      title: title ?? this.title,
      amountText: amountText ?? this.amountText,
      currency: currency ?? this.currency,
      locale: identical(locale, _sentinel) ? this.locale : locale as String?,
      recurrence: recurrence ?? this.recurrence,
      primaryCategoryId: identical(primaryCategoryId, _sentinel)
          ? this.primaryCategoryId
          : primaryCategoryId as CategoryId?,
      secondaryCategoryIds: secondaryCategoryIds ?? this.secondaryCategoryIds,
      startDate: startDate ?? this.startDate,
      endDate: identical(endDate, _sentinel) ? this.endDate : endDate as DateTime?,
      notes: identical(notes, _sentinel) ? this.notes : notes as String?,
      isPaused: isPaused ?? this.isPaused,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      isVariableAmount: isVariableAmount ?? this.isVariableAmount,
      lastBilledAmount: identical(lastBilledAmount, _sentinel)
          ? this.lastBilledAmount
          : lastBilledAmount as Money?,
      lastBilledDate: identical(lastBilledDate, _sentinel)
          ? this.lastBilledDate
          : lastBilledDate as DateTime?,
      iconKey: identical(iconKey, _sentinel) ? this.iconKey : iconKey as String?,
      availableCategories: availableCategories ?? this.availableCategories,
      suggestions: suggestions ?? this.suggestions,
      hasUserManuallySelectedPrimaryCategory:
          hasUserManuallySelectedPrimaryCategory ?? this.hasUserManuallySelectedPrimaryCategory,
      isAnalyzingTitle: isAnalyzingTitle ?? this.isAnalyzingTitle,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      createdSuccessorId: identical(createdSuccessorId, _sentinel)
          ? this.createdSuccessorId
          : createdSuccessorId as ExpenseId?,
      saveFailure: identical(saveFailure, _sentinel)
          ? this.saveFailure
          : saveFailure as AppFailure?,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }
}
