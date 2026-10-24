import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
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
    final budgetRepo = ref.watch(budgetRepositoryProvider);
    final clock = ref.watch(clockProvider);

    final categories = await categoryRepo.getCategories();

    if (expenseId != null) {
      final expense = await expenseRepo.getExpenseById(ExpenseId(expenseId));
      if (expense == null) {
        throw StateError('Expense not found for identifier: $expenseId');
      }

      return ExpenseFormState(
        expenseId: expenseId,
        title: expense.title,
        amountText: CurrencyFormatter.format(expense.amount, includeSymbol: false),
        currency: expense.amount.currency,
        recurrence: expense.recurrence,
        primaryCategoryId: expense.primaryCategory,
        secondaryCategoryIds: expense.secondaryCategories.toSet(),
        startDate: expense.startDate,
        endDate: expense.endDate,
        notes: expense.notes,
        isPaused: expense.isPaused,
        availableCategories: categories,
      );
    }

    final today = CalendarUtils.dateOnly(clock.now());
    final activeBudget = await budgetRepo.getCurrentBudget();
    final currency = activeBudget?.monthlyLimit.currency ?? Currency.eur;

    return ExpenseFormState(
      expenseId: null,
      title: '',
      amountText: '',
      currency: currency,
      recurrence: Monthly(today.day),
      primaryCategoryId: categories.isNotEmpty ? categories.first.id : null,
      secondaryCategoryIds: const {},
      startDate: today,
      availableCategories: categories,
    );
  }

  /// Updates the expense currency.
  void setCurrency(Currency currency) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(currency: currency));
  }

  /// Updates the expense title.
  void setTitle(String value) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(title: value));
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

    final DateTime updatedStartDate;
    switch (recurrence) {
      case Monthly(:final dayOfMonth):
        final clamped = CalendarUtils.clampDayOfMonth(
          current.startDate.year,
          current.startDate.month,
          dayOfMonth,
        );
        updatedStartDate = DateTime(current.startDate.year, current.startDate.month, clamped);
      case EveryNMonths(:final dayOfMonth):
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

    final updatedEndDate = current.endDate != null && current.totalInstallments != null
        ? recurrence.calculateEndDate(
            startDate: updatedStartDate,
            installments: current.totalInstallments!,
          )
        : current.endDate;

    state = AsyncData(
      current.copyWith(
        recurrence: recurrence,
        startDate: updatedStartDate,
        endDate: updatedEndDate,
      ),
    );
  }

  /// Sets the expense duration to continuous (no termination date).
  void setDurationContinuous() {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(endDate: null));
  }

  /// Sets the expense duration to terminated with scheduled installments.
  void setDurationTerminated({int defaultInstallments = 12}) {
    final current = state.asData?.value;
    if (current == null) return;
    if (current.endDate != null) return;
    final endDate = current.recurrence.calculateEndDate(
      startDate: current.startDate,
      installments: defaultInstallments,
    );
    state = AsyncData(current.copyWith(endDate: endDate));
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

    final Recurrence updatedRecurrence;
    switch (current.recurrence) {
      case Monthly():
        updatedRecurrence = Monthly(dayOfMonth);
      case EveryNMonths(:final intervalMonths):
        updatedRecurrence = EveryNMonths(intervalMonths: intervalMonths, dayOfMonth: dayOfMonth);
      case Weekly():
      case Yearly():
        updatedRecurrence = Monthly(dayOfMonth);
    }

    final clampedDay = CalendarUtils.clampDayOfMonth(
      current.startDate.year,
      current.startDate.month,
      dayOfMonth,
    );
    final updatedStartDate = DateTime(current.startDate.year, current.startDate.month, clampedDay);

    final updatedEndDate = current.endDate != null && current.totalInstallments != null
        ? updatedRecurrence.calculateEndDate(
            startDate: updatedStartDate,
            installments: current.totalInstallments!,
          )
        : current.endDate;

    state = AsyncData(
      current.copyWith(
        recurrence: updatedRecurrence,
        startDate: updatedStartDate,
        endDate: updatedEndDate,
      ),
    );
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

    final updatedEndDate = current.endDate != null && current.totalInstallments != null
        ? updatedRecurrence.calculateEndDate(
            startDate: updatedStartDate,
            installments: current.totalInstallments!,
          )
        : current.endDate;

    state = AsyncData(
      current.copyWith(
        recurrence: updatedRecurrence,
        startDate: updatedStartDate,
        endDate: updatedEndDate,
      ),
    );
  }

  /// Updates the month and day of the month for [Yearly] recurrences, syncing startDate.
  void setYearlyMonthAndDay({required int month, required int dayOfMonth}) {
    final current = state.asData?.value;
    if (current == null || month < 1 || month > 12 || dayOfMonth < 1 || dayOfMonth > 31) return;

    final clampedDay = CalendarUtils.clampDayOfMonth(current.startDate.year, month, dayOfMonth);
    final updatedRecurrence = Yearly(month: month, dayOfMonth: clampedDay);
    final updatedStartDate = DateTime(current.startDate.year, month, clampedDay);

    final updatedEndDate = current.endDate != null && current.totalInstallments != null
        ? updatedRecurrence.calculateEndDate(
            startDate: updatedStartDate,
            installments: current.totalInstallments!,
          )
        : current.endDate;

    state = AsyncData(
      current.copyWith(
        recurrence: updatedRecurrence,
        startDate: updatedStartDate,
        endDate: updatedEndDate,
      ),
    );
  }

  /// Sets the mandatory primary category.
  ///
  /// If the selected category was in secondary categories, it is removed from them.
  void setPrimaryCategory(CategoryId id) {
    final current = state.asData?.value;
    if (current == null) return;
    final updatedSecondary = current.secondaryCategoryIds.where((catId) => catId != id).toSet();
    state = AsyncData(
      current.copyWith(primaryCategoryId: id, secondaryCategoryIds: updatedSecondary),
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

  /// Updates the start date of the recurrence contract and synchronizes recurrence parameters.
  void setStartDate(DateTime date) {
    final current = state.asData?.value;
    if (current == null) return;
    final normalizedDate = CalendarUtils.dateOnly(date);

    final Recurrence updatedRecurrence;
    switch (current.recurrence) {
      case Monthly():
        updatedRecurrence = Monthly(normalizedDate.day);
      case EveryNMonths(:final intervalMonths):
        updatedRecurrence = EveryNMonths(
          intervalMonths: intervalMonths,
          dayOfMonth: normalizedDate.day,
        );
      case Weekly():
        updatedRecurrence = Weekly(normalizedDate.weekday);
      case Yearly():
        updatedRecurrence = Yearly(month: normalizedDate.month, dayOfMonth: normalizedDate.day);
    }

    final updatedEndDate = current.endDate != null && current.totalInstallments != null
        ? updatedRecurrence.calculateEndDate(
            startDate: normalizedDate,
            installments: current.totalInstallments!,
          )
        : current.endDate;

    state = AsyncData(
      current.copyWith(
        startDate: normalizedDate,
        recurrence: updatedRecurrence,
        endDate: updatedEndDate,
      ),
    );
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
