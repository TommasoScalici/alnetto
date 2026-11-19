import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/application/expense_cadence_synchronizer.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'expense_form_controller.g.dart';

/// Monotonic ID suffix counter to guarantee unique IDs even within the same microsecond.
int _newExpenseCounter = 0;

/// Controller managing the state and persistence lifecycle of the expense form.
@riverpod
class ExpenseFormController extends _$ExpenseFormController {
  @override
  Future<ExpenseFormState> build(String? expenseId) async {
    final categoryRepo = ref.watch(categoryRepositoryProvider);
    final expenseRepo = ref.watch(expenseRepositoryProvider);
    final incomeRepo = ref.watch(incomeRepositoryProvider);
    final clock = ref.watch(clockProvider);
    ref.watch(currentProfileProvider);

    final categories = await categoryRepo.getCategories(includeHidden: false);

    if (expenseId != null) {
      final expense = await expenseRepo.getExpenseById(ExpenseId(expenseId));
      if (expense == null) {
        throw StateError('Expense not found for identifier: $expenseId');
      }
      return ExpenseFormState.fromExpense(expense: expense, categories: categories);
    }

    final baseIncome = await incomeRepo.getBaseIncome();
    return ExpenseFormState.initial(
      today: CalendarUtils.dateOnly(clock.now()),
      currency: baseIncome?.currency ?? Currency.eur,
      categories: categories,
    );
  }

  /// Updates the expense currency.
  void setCurrency(Currency currency) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(currency: currency));
  }

  /// Updates the expense title and refreshes smart categorization suggestions.
  void setTitle(String value, {String? languageCode}) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(title: value));
    unawaited(_fetchSuggestions(value, languageCode: languageCode));
  }

  Future<void> _fetchSuggestions(String title, {String? languageCode}) async {
    if (!ref.mounted) return;
    final trimmed = title.trim();
    if (trimmed.length < 2) {
      final current = state.asData?.value;
      if (current != null && current.suggestions.isNotEmpty) {
        state = AsyncData(current.copyWith(suggestions: const []));
      }
      return;
    }

    final categorizer = ref.read(smartCategorizerProvider);
    final suggestions = await categorizer.suggest(title: trimmed, languageCode: languageCode);
    if (!ref.mounted) return;

    final current = state.asData?.value;
    if (current == null || current.title != title) return;

    // Filter out suggestions pointing to hidden or unavailable categories
    final availableCategoryIds = current.availableCategories.map((c) => c.id).toSet();
    final validSuggestions = suggestions
        .where((s) => availableCategoryIds.contains(s.primaryCategoryId))
        .toList(growable: false);

    // Smart Autofill: automatically select primary category if high confidence and not manually locked
    var updatedPrimary = current.primaryCategoryId;
    if (!current.hasUserManuallySelectedPrimaryCategory && validSuggestions.isNotEmpty) {
      final top = validSuggestions.first;
      if (top.confidence >= 0.80) {
        updatedPrimary = top.primaryCategoryId;
      }
    }

    final isPro = ref.read(currentProfileProvider).value?.tier.isPro ?? false;
    final effectiveSuggestions = isPro ? validSuggestions : const <CategorySuggestion>[];

    state = AsyncData(
      current.copyWith(primaryCategoryId: updatedPrimary, suggestions: effectiveSuggestions),
    );
  }

  /// Applies a smart categorization suggestion by assigning or toggling
  /// the suggested secondary tag.
  Future<void> applySuggestion(CategorySuggestion suggestion) async {
    final current = state.asData?.value;
    if (current == null) return;

    if (!current.hasUserManuallySelectedPrimaryCategory) {
      setPrimaryCategory(suggestion.primaryCategoryId, isManual: false);
    }

    final existingTag = current.availableCategories
        .where((c) => !c.isSystem && c.name.toLowerCase() == suggestion.suggestedTag.toLowerCase())
        .firstOrNull;

    if (existingTag != null) {
      toggleSecondaryCategory(existingTag.id);
    } else {
      await createAndSelectSecondaryCategory(
        name: suggestion.suggestedTag,
        iconKey: suggestion.iconKey,
        colorKey: suggestion.colorKey,
      );
    }
  }

  /// Updates the raw amount text input.
  void setAmountText(String value) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(amountText: value));
  }

  /// Updates the recurrence cadence rule and aligns the start date to match.
  void setRecurrence(Recurrence recurrence) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(ExpenseCadenceSynchronizer.onRecurrenceChanged(current, recurrence));
  }

  /// Sets the expense duration to continuous (no termination date).
  void setDurationContinuous() {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(endDate: null));
  }

  /// Sets the expense duration to terminated with scheduled installments.
  void setDurationTerminated({int defaultInstallments = 12}) {
    if (state.asData?.value.endDate != null) return;
    setInstallmentsCount(defaultInstallments);
  }

  /// Updates the target number of installments and adjusts the end date accordingly.
  void setInstallmentsCount(int installments) {
    final current = state.asData?.value;
    if (current == null || installments < 1) return;
    state = AsyncData(ExpenseCadenceSynchronizer.onInstallmentsChanged(current, installments));
  }

  /// Updates the day of the month for monthly or multi-month recurrences, syncing startDate.
  void setDebitDay(int dayOfMonth) {
    final current = state.asData?.value;
    if (current == null || dayOfMonth < 1 || dayOfMonth > 31) return;
    state = AsyncData(ExpenseCadenceSynchronizer.onDebitDayChanged(current, dayOfMonth));
  }

  /// Updates the weekday for [Weekly] recurrences (1 = Monday, 7 = Sunday), syncing startDate.
  void setWeeklyDay(int dayOfWeek) {
    final current = state.asData?.value;
    if (current == null || dayOfWeek < 1 || dayOfWeek > 7) return;
    state = AsyncData(ExpenseCadenceSynchronizer.onWeeklyDayChanged(current, dayOfWeek));
  }

  /// Updates the month and day of the month for [Yearly] recurrences, syncing startDate.
  void setYearlyMonthAndDay({required int month, required int dayOfMonth}) {
    final current = state.asData?.value;
    if (current == null || month < 1 || month > 12 || dayOfMonth < 1 || dayOfMonth > 31) return;
    state = AsyncData(
      ExpenseCadenceSynchronizer.onYearlyMonthAndDayChanged(
        current,
        month: month,
        dayOfMonth: dayOfMonth,
      ),
    );
  }

  /// Sets the mandatory primary category.
  ///
  /// If the selected category was in secondary categories, it is removed from them.
  void setPrimaryCategory(CategoryId id, {bool isManual = true}) {
    final current = state.asData?.value;
    if (current == null) return;
    final updatedSecondary = current.secondaryCategoryIds.where((catId) => catId != id).toSet();
    state = AsyncData(
      current.copyWith(
        primaryCategoryId: id,
        secondaryCategoryIds: updatedSecondary,
        hasUserManuallySelectedPrimaryCategory:
            isManual || current.hasUserManuallySelectedPrimaryCategory,
      ),
    );
  }

  /// Toggles the inclusion of a secondary category (tag).
  ///
  /// Ignored if the category is currently selected as primary.
  void toggleSecondaryCategory(CategoryId id) {
    final current = state.asData?.value;
    if (current == null || current.primaryCategoryId == id) return;

    final updated = Set<CategoryId>.from(current.secondaryCategoryIds);
    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }

    state = AsyncData(current.copyWith(secondaryCategoryIds: updated));
  }

  /// Creates a custom secondary category, refreshes available categories,
  /// and automatically selects it in [ExpenseFormState.secondaryCategoryIds].
  Future<Category> createAndSelectSecondaryCategory({
    required String name,
    required String iconKey,
    required String colorKey,
  }) async {
    final current = state.asData?.value;
    final repo = ref.read(categoryRepositoryProvider);
    final clock = ref.read(clockProvider);

    final id = CategoryId('cat_${clock.now().microsecondsSinceEpoch}');
    final category = Category(id: id, name: name.trim(), iconKey: iconKey, colorKey: colorKey);

    await repo.saveCategory(category);
    final updatedCategories = await repo.getCategories(includeHidden: false);

    if (current != null) {
      final updatedSecondary = Set<CategoryId>.from(current.secondaryCategoryIds)..add(id);
      state = AsyncData(
        current.copyWith(
          availableCategories: updatedCategories,
          secondaryCategoryIds: updatedSecondary,
        ),
      );
    }

    return category;
  }

  /// Updates the start date of the recurrence contract and synchronizes recurrence parameters.
  void setStartDate(DateTime date) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(ExpenseCadenceSynchronizer.onStartDateChanged(current, date));
  }

  /// Updates the optional end date of the recurrence contract.
  void setEndDate(DateTime? date) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(endDate: date != null ? CalendarUtils.dateOnly(date) : null),
    );
  }

  /// Updates free-text notes and contractual clauses.
  void setNotes(String? notes) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(notes: notes));
  }

  /// Sets whether deadline reminders are enabled for this expense.
  void setReminderEnabled({required bool enabled}) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(reminderEnabled: enabled));
  }

  /// Sets whether the expense has a variable / floating bill amount.
  void setVariableAmount({required bool isVariable}) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        isVariableAmount: isVariable,
        lastBilledAmount: isVariable ? current.lastBilledAmount : null,
        lastBilledDate: isVariable ? current.lastBilledDate : null,
      ),
    );
  }

  /// Sets the recorded amount for the latest bill.
  void setLastBilledAmount(Money? amount) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(lastBilledAmount: amount));
  }

  /// Sets the recorded date for the latest bill.
  void setLastBilledDate(DateTime? date) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(lastBilledDate: date));
  }

  /// Validates and commits the expense form to persistence.
  ///
  /// When [contractIntent] is [ContractChangeIntent.newRateFromToday] and the original contract
  /// was active in prior months, contract succession is executed to preserve closed historical
  /// accounting periods.
  ///
  /// Returns `true` if saved successfully, `false` otherwise.
  Future<bool> saveExpense({ContractChangeIntent? contractIntent}) async {
    final current = state.asData?.value;
    if (current == null || !current.isValid) {
      return false;
    }

    state = AsyncData(current.copyWith(isSubmitting: true, errorMessage: null));

    try {
      final repo = ref.read(expenseRepositoryProvider);
      final clock = ref.read(clockProvider);

      final primary = current.primaryCategoryId;
      if (primary == null) return false;

      final isNewExpense = current.expenseId == null;
      final categoryIds = [primary, ...current.secondaryCategoryIds.where((id) => id != primary)];
      final now = clock.now();
      final effectiveDate = DateTime(now.year, now.month);

      if (contractIntent == ContractChangeIntent.newRateFromToday &&
          current.originalExpense != null &&
          effectiveDate.isAfter(current.originalExpense!.startDate)) {
        final newId = ExpenseId('exp_${now.microsecondsSinceEpoch}_${++_newExpenseCounter}');

        final succession = ContractSuccession.execute(
          oldExpense: current.originalExpense!,
          effectiveDate: effectiveDate,
          newAmount: current.parsedAmount!,
          newRecurrence: current.recurrence,
          newCategoryIds: categoryIds,
          newExpenseId: newId,
        );

        final finalizedNewExpense = succession.newExpense.copyWith(
          title: current.title.trim(),
          notes: current.notes,
          reminderEnabled: current.reminderEnabled,
          isVariableAmount: current.isVariableAmount,
          endDate: current.endDate,
        );

        await repo.saveExpense(succession.retiredExpense);
        await repo.saveExpense(finalizedNewExpense);
      } else {
        final id = current.expenseId != null
            ? ExpenseId(current.expenseId!)
            : ExpenseId('exp_${now.microsecondsSinceEpoch}_${++_newExpenseCounter}');

        final expense = Expense(
          id: id,
          title: current.title.trim(),
          amount: current.parsedAmount!,
          recurrence: current.recurrence,
          categoryIds: categoryIds,
          startDate: current.startDate,
          endDate: current.endDate,
          notes: current.notes,
          isPaused: current.isPaused,
          reminderEnabled: current.reminderEnabled,
          isVariableAmount: current.isVariableAmount,
          lastBilledAmount: current.isVariableAmount ? current.lastBilledAmount : null,
          lastBilledDate: current.isVariableAmount ? current.lastBilledDate : null,
          previousExpenseId: current.originalExpense?.previousExpenseId,
          pauseIntervals: current.originalExpense?.pauseIntervals ?? const [],
        );

        await repo.saveExpense(expense);
      }

      if (isNewExpense) {
        final totalExpenses = await repo.getExpenses();
        await ref.read(inAppReviewServiceProvider).checkExpenseMilestone(totalExpenses.length);
      }

      state = AsyncData(current.copyWith(isSubmitting: false));
      return true;
    } on Exception catch (e) {
      state = AsyncData(current.copyWith(isSubmitting: false, errorMessage: e.toString()));
      return false;
    }
  }
}
