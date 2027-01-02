import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/application/expense_cadence_synchronizer.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/application/expense_form_submission.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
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
    // Keep profile stream active without resetting unsaved form edits on sync updates.
    ref.listen(currentProfileProvider, (_, _) {});

    final categories = await categoryRepo.getCategories(includeHidden: false);

    if (expenseId != null) {
      final expense = await expenseRepo.getExpenseById(ExpenseId(expenseId));
      if (expense == null) {
        throw StateError('Expense not found for identifier: $expenseId');
      }
      final visibleIds = {for (final c in categories) c.id};
      final effectiveCategories = expense.categoryIds.every(visibleIds.contains)
          ? categories
          : [
              ...categories,
              for (final c in await categoryRepo.getCategories())
                if (!visibleIds.contains(c.id) && expense.categoryIds.contains(c.id)) c,
            ];
      return ExpenseFormState.fromExpense(expense: expense, categories: effectiveCategories);
    }

    final baseIncome = await incomeRepo.getBaseIncome();
    return ExpenseFormState.initial(
      today: CalendarUtils.dateOnly(clock.now()),
      currency: baseIncome?.currency ?? Currency.eur,
      categories: categories,
    );
  }

  void _updateState(ExpenseFormState Function(ExpenseFormState current) transform) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(
      transform(current).copyWith(createdSuccessorId: null, saveFailure: null, errorMessage: null),
    );
  }

  /// Clears any active submission error banner from the form state.
  void clearError() => _updateState((current) => current);

  /// Updates the expense currency.
  void setCurrency(Currency currency) =>
      _updateState((current) => current.copyWith(currency: currency));

  /// Updates the expense title and refreshes smart categorization suggestions.
  void setTitle(String value, {String? languageCode}) {
    _updateState((current) => current.copyWith(title: value));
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

    final profileAsync = ref.read(currentProfileProvider);
    final isPro = profileAsync.hasValue
        ? (profileAsync.value?.tier.isPro ?? false)
        : ((await ref.read(userProfileRepositoryProvider).getProfile())?.tier.isPro ?? false);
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

    final seenTagNames = <String>{};
    final effectiveSuggestions = isPro
        ? validSuggestions
              .where((s) => s.suggestAsTag && seenTagNames.add(s.suggestedTag.trim().toLowerCase()))
              .toList(growable: false)
        : const <CategorySuggestion>[];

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

  /// Updates the active locale tag used for formatting and parsing amount inputs.
  void setLocale(String locale) => _updateState((current) {
    if (current.locale == locale) return current;
    final original = current.originalExpense;
    final shouldReformat = original != null && !current.hasUnsavedChanges;
    return current.copyWith(
      locale: locale,
      amountText: shouldReformat
          ? CurrencyFormatter.format(original.amount, locale: locale, includeSymbol: false)
          : current.amountText,
    );
  });

  /// Updates the raw amount text input.
  void setAmountText(String value, {String? locale}) => _updateState(
    (current) => current.copyWith(amountText: value, locale: locale ?? current.locale),
  );

  /// Updates the recurrence cadence rule and aligns the start date to match.
  void setRecurrence(Recurrence recurrence) => _updateState(
    (current) => ExpenseCadenceSynchronizer.onRecurrenceChanged(current, recurrence),
  );

  /// Sets the expense duration to continuous (no termination date).
  void setDurationContinuous() => _updateState((current) => current.copyWith(endDate: null));

  /// Sets the expense duration to terminated with scheduled installments.
  void setDurationTerminated({int defaultInstallments = 12}) {
    if (state.asData?.value.endDate != null) return;
    setInstallmentsCount(defaultInstallments);
  }

  /// Updates the target number of installments and adjusts the end date accordingly.
  void setInstallmentsCount(int installments) {
    if (installments < 1) return;
    _updateState(
      (current) => ExpenseCadenceSynchronizer.onInstallmentsChanged(current, installments),
    );
  }

  /// Updates the day of the month for monthly or multi-month recurrences, syncing startDate.
  void setDebitDay(int dayOfMonth) {
    if (dayOfMonth < 1 || dayOfMonth > 31) return;
    _updateState((current) => ExpenseCadenceSynchronizer.onDebitDayChanged(current, dayOfMonth));
  }

  /// Updates the weekday for [Weekly] recurrences (1 = Monday, 7 = Sunday), syncing startDate.
  void setWeeklyDay(int dayOfWeek) {
    if (dayOfWeek < 1 || dayOfWeek > 7) return;
    _updateState((current) => ExpenseCadenceSynchronizer.onWeeklyDayChanged(current, dayOfWeek));
  }

  /// Updates the month and day of the month for [Yearly] recurrences, syncing startDate.
  void setYearlyMonthAndDay({required int month, required int dayOfMonth}) {
    if (month < 1 || month > 12 || dayOfMonth < 1 || dayOfMonth > 31) return;
    _updateState(
      (current) => ExpenseCadenceSynchronizer.onYearlyMonthAndDayChanged(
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
    _updateState((current) {
      final updatedSecondary = current.secondaryCategoryIds.where((catId) => catId != id).toSet();
      return current.copyWith(
        primaryCategoryId: id,
        secondaryCategoryIds: updatedSecondary,
        hasUserManuallySelectedPrimaryCategory:
            isManual || current.hasUserManuallySelectedPrimaryCategory,
      );
    });
  }

  /// Toggles the inclusion of a secondary category (tag).
  ///
  /// Ignored if the category is currently selected as primary.
  void toggleSecondaryCategory(CategoryId id) {
    _updateState((current) {
      if (current.primaryCategoryId == id) return current;
      final updated = Set<CategoryId>.from(current.secondaryCategoryIds);
      if (!updated.add(id)) {
        updated.remove(id);
      }
      return current.copyWith(secondaryCategoryIds: updated);
    });
  }

  /// Creates a custom secondary category, refreshes available categories,
  /// and automatically selects it in [ExpenseFormState.secondaryCategoryIds].
  Future<Category> createAndSelectSecondaryCategory({
    required String name,
    required String iconKey,
    required String colorKey,
  }) async {
    final repo = ref.read(categoryRepositoryProvider);
    final clock = ref.read(clockProvider);

    final id = CategoryId('cat_${clock.now().microsecondsSinceEpoch}');
    final category = Category(id: id, name: name.trim(), iconKey: iconKey, colorKey: colorKey);

    await repo.saveCategory(category);
    final updatedCategories = await repo.getCategories(includeHidden: false);
    if (!ref.mounted) return category;

    final latest = state.asData?.value;
    if (latest != null) {
      final updatedSecondary = Set<CategoryId>.from(latest.secondaryCategoryIds)..add(id);
      state = AsyncData(
        latest.copyWith(
          availableCategories: updatedCategories,
          secondaryCategoryIds: updatedSecondary,
          saveFailure: null,
          errorMessage: null,
        ),
      );
    }

    return category;
  }

  /// Updates the start date of the recurrence contract and synchronizes recurrence parameters.
  void setStartDate(DateTime date) =>
      _updateState((current) => ExpenseCadenceSynchronizer.onStartDateChanged(current, date));

  /// Updates the optional end date of the recurrence contract.
  void setEndDate(DateTime? date) => _updateState(
    (current) => current.copyWith(endDate: date != null ? CalendarUtils.dateOnly(date) : null),
  );

  /// Updates free-text notes and contractual clauses.
  void setNotes(String? notes) => _updateState((current) => current.copyWith(notes: notes));

  /// Sets whether deadline reminders are enabled for this expense.
  void setReminderEnabled({required bool enabled}) =>
      _updateState((current) => current.copyWith(reminderEnabled: enabled));

  /// Sets whether the expense has a variable / floating bill amount.
  void setVariableAmount({required bool isVariable}) => _updateState(
    (current) => current.copyWith(
      isVariableAmount: isVariable,
      lastBilledAmount: isVariable ? current.lastBilledAmount : null,
      lastBilledDate: isVariable ? current.lastBilledDate : null,
    ),
  );

  /// Sets the recorded amount for the latest bill.
  void setLastBilledAmount(Money? amount) =>
      _updateState((current) => current.copyWith(lastBilledAmount: amount));

  /// Sets the explicit expense icon key (`null` = auto-detect, `'none'` = category fallback).
  void setIconKey(String? iconKey) => _updateState((current) => current.copyWith(iconKey: iconKey));

  /// Sets the recorded date for the latest bill.
  void setLastBilledDate(DateTime? date) =>
      _updateState((current) => current.copyWith(lastBilledDate: date));

  /// Validates and commits the expense form to persistence.
  Future<bool> saveExpense({ContractChangeIntent? contractIntent}) async {
    final current = state.asData?.value;
    final primary = current?.primaryCategoryId;
    if (current == null || current.isSubmitting || !current.isValid || primary == null) {
      return false;
    }

    state = AsyncData(
      current.copyWith(
        isSubmitting: true,
        createdSuccessorId: null,
        saveFailure: null,
        errorMessage: null,
      ),
    );

    try {
      final repo = ref.read(expenseRepositoryProvider);
      final clock = ref.read(clockProvider);

      final isNewExpense = current.expenseId == null;
      final now = clock.now();
      final submission = ExpenseFormSubmission.build(
        current: current,
        primaryCategoryId: primary,
        isPaused: current.isPaused,
        now: now,
        nextExpenseId: () => ExpenseId('exp_${now.microsecondsSinceEpoch}_${++_newExpenseCounter}'),
        contractIntent: contractIntent,
      );

      if (submission.expensesToSave.length > 1) {
        await ref.read(dataStoreProvider).runInTransaction(() async {
          for (final expense in submission.expensesToSave) {
            await repo.saveExpense(expense);
          }
        });
      } else {
        for (final expense in submission.expensesToSave) {
          await repo.saveExpense(expense);
        }
      }

      if (isNewExpense && ref.mounted) {
        try {
          final totalExpenses = await repo.getExpenses();
          if (ref.mounted) {
            await ref.read(inAppReviewServiceProvider).checkExpenseMilestone(totalExpenses.length);
          }
        } on Object {
          // Review prompt failures must not fail an already persisted save.
        }
      }

      if (ref.mounted) {
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            createdSuccessorId: submission.createdSuccessorId,
            saveFailure: null,
            errorMessage: null,
          ),
        );
      }
      return true;
    } on Object catch (error) {
      final failure = switch (error) {
        AppFailureException(:final failure) => failure,
        AppFailure() => error,
        _ => null,
      };
      if (ref.mounted) {
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            createdSuccessorId: null,
            saveFailure: failure,
            errorMessage: failure?.debugMessage ?? error.toString(),
          ),
        );
      }
      return false;
    }
  }
}
