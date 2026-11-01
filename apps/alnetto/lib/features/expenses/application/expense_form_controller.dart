import 'dart:async';

import 'package:alnetto/app/providers.dart';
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
    final budgetRepo = ref.watch(budgetRepositoryProvider);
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

    final activeBudget = await budgetRepo.getCurrentBudget();
    return ExpenseFormState.initial(
      today: CalendarUtils.dateOnly(clock.now()),
      currency: activeBudget?.monthlyLimit.currency ?? Currency.eur,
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

    // Smart Autofill: automatically select primary category if high confidence and not manually locked
    var updatedPrimary = current.primaryCategoryId;
    if (!current.hasUserManuallySelectedPrimaryCategory && suggestions.isNotEmpty) {
      final top = suggestions.first;
      if (top.confidence >= 0.80 &&
          current.availableCategories.any((c) => c.id == top.primaryCategoryId)) {
        updatedPrimary = top.primaryCategoryId;
      }
    }

    final isPro = ref.read(currentProfileProvider).value?.tier.isPro ?? false;
    final effectiveSuggestions = isPro ? suggestions : const <CategorySuggestion>[];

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

  void _updateCadence({required Recurrence recurrence, required DateTime startDate}) {
    final current = state.asData?.value;
    if (current == null) return;
    final updatedEndDate = current.recalculateEndDate(recurrence: recurrence, startDate: startDate);
    state = AsyncData(
      current.copyWith(recurrence: recurrence, startDate: startDate, endDate: updatedEndDate),
    );
  }

  /// Updates the recurrence cadence rule and aligns the start date to match.
  void setRecurrence(Recurrence recurrence) {
    final current = state.asData?.value;
    if (current == null) return;

    final DateTime updatedStartDate;
    switch (recurrence) {
      case Monthly(:final dayOfMonth) || EveryNMonths(:final dayOfMonth):
        final clamped = CalendarUtils.clampDayOfMonth(
          current.startDate.year,
          current.startDate.month,
          dayOfMonth,
        );
        updatedStartDate = DateTime(current.startDate.year, current.startDate.month, clamped);
      case Weekly(:final weekday):
        final diff = weekday - current.startDate.weekday;
        updatedStartDate = DateTime(
          current.startDate.year,
          current.startDate.month,
          current.startDate.day + diff,
        );
      case Yearly(:final month, :final dayOfMonth):
        final clamped = CalendarUtils.clampDayOfMonth(current.startDate.year, month, dayOfMonth);
        updatedStartDate = DateTime(current.startDate.year, month, clamped);
    }

    _updateCadence(recurrence: recurrence, startDate: updatedStartDate);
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
    final endDate = current.recurrence.calculateEndDate(
      startDate: current.startDate,
      installments: installments,
    );
    state = AsyncData(current.copyWith(endDate: endDate));
  }

  /// Updates the day of the month for monthly or multi-month recurrences, syncing startDate.
  void setDebitDay(int dayOfMonth) {
    final current = state.asData?.value;
    if (current == null || dayOfMonth < 1 || dayOfMonth > 31) return;

    final updatedRecurrence = switch (current.recurrence) {
      Monthly() => Monthly(dayOfMonth),
      EveryNMonths(:final intervalMonths) => EveryNMonths(
        intervalMonths: intervalMonths,
        dayOfMonth: dayOfMonth,
      ),
      Weekly() || Yearly() => Monthly(dayOfMonth),
    };

    final clampedDay = CalendarUtils.clampDayOfMonth(
      current.startDate.year,
      current.startDate.month,
      dayOfMonth,
    );
    final updatedStartDate = DateTime(current.startDate.year, current.startDate.month, clampedDay);

    _updateCadence(recurrence: updatedRecurrence, startDate: updatedStartDate);
  }

  /// Updates the weekday for [Weekly] recurrences (1 = Monday, 7 = Sunday), syncing startDate.
  void setWeeklyDay(int dayOfWeek) {
    final current = state.asData?.value;
    if (current == null || dayOfWeek < 1 || dayOfWeek > 7) return;

    final updatedRecurrence = Weekly(dayOfWeek);
    final diff = dayOfWeek - current.startDate.weekday;
    final updatedStartDate = DateTime(
      current.startDate.year,
      current.startDate.month,
      current.startDate.day + diff,
    );

    _updateCadence(recurrence: updatedRecurrence, startDate: updatedStartDate);
  }

  /// Updates the month and day of the month for [Yearly] recurrences, syncing startDate.
  void setYearlyMonthAndDay({required int month, required int dayOfMonth}) {
    final current = state.asData?.value;
    if (current == null || month < 1 || month > 12 || dayOfMonth < 1 || dayOfMonth > 31) return;

    final clampedDay = CalendarUtils.clampDayOfMonth(current.startDate.year, month, dayOfMonth);
    final updatedRecurrence = Yearly(month: month, dayOfMonth: clampedDay);
    final updatedStartDate = DateTime(current.startDate.year, month, clampedDay);

    _updateCadence(recurrence: updatedRecurrence, startDate: updatedStartDate);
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
    final normalizedDate = CalendarUtils.dateOnly(date);

    final updatedRecurrence = switch (current.recurrence) {
      Monthly() => Monthly(normalizedDate.day),
      EveryNMonths(:final intervalMonths) => EveryNMonths(
        intervalMonths: intervalMonths,
        dayOfMonth: normalizedDate.day,
      ),
      Weekly() => Weekly(normalizedDate.weekday),
      Yearly() => Yearly(month: normalizedDate.month, dayOfMonth: normalizedDate.day),
    };

    _updateCadence(recurrence: updatedRecurrence, startDate: normalizedDate);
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

  /// Validates and commits the expense form to persistence.
  ///
  /// Returns `true` if saved successfully, `false` otherwise.
  Future<bool> saveExpense() async {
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

      final categoryIds = [primary, ...current.secondaryCategoryIds.where((id) => id != primary)];

      final ExpenseId id;
      if (current.expenseId != null) {
        id = ExpenseId(current.expenseId!);
      } else {
        final timestamp = clock.now().microsecondsSinceEpoch;
        final counter = ++_newExpenseCounter;
        id = ExpenseId('exp_${timestamp}_$counter');
      }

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
      );

      await repo.saveExpense(expense);
      state = AsyncData(current.copyWith(isSubmitting: false));
      return true;
    } on Exception catch (e) {
      state = AsyncData(current.copyWith(isSubmitting: false, errorMessage: e.toString()));
      return false;
    }
  }
}
