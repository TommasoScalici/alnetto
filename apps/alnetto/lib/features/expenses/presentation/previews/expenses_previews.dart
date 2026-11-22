import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/application/expense_detail_controller.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/application/expense_form_controller.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto/features/expenses/application/expenses_list_controller.dart';
import 'package:alnetto/features/expenses/application/expenses_list_state.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_detail_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_reminder_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_reminder_card.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// ============================================================================
// PREVIEW HOST HELPERS
// ============================================================================

Widget _buildPreviewApp({
  required BuildContext context,
  required PreviewVariant variant,
  required List<Override> overrides,
  required Widget child,
}) {
  final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');

  return UncontrolledProviderScope(
    container: ProviderContainer(
      overrides: [
        currentProfileProvider.overrideWith((ref) => Stream.value(kFixtureUserProfileGuest)),
        ...overrides,
      ],
    ),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: effectiveLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: variant.textScaler, platformBrightness: variant.brightness),
        child: child,
      ),
    ),
  );
}

class _StaticExpensesListController extends ExpensesListController {
  _StaticExpensesListController(this._stream);
  final Stream<ExpensesListState> _stream;

  @override
  Stream<ExpensesListState> build() => _stream;
}

class _StaticExpenseDetailController extends ExpenseDetailController {
  _StaticExpenseDetailController(this._stream);
  final Stream<ExpenseDetailState?> _stream;

  @override
  Stream<ExpenseDetailState?> build(String expenseId) => _stream;
}

class _StaticExpenseFormController extends ExpenseFormController {
  _StaticExpenseFormController(this._state);
  final ExpenseFormState _state;

  @override
  Future<ExpenseFormState> build(String? expenseId) async => _state;
}

// ============================================================================
// 1. EXPENSES LIST PREVIEWS
// ============================================================================

/// Populated list of expenses with filters and summary header.
@AlNettoPreview(name: 'Expenses List — Populated', group: 'Expenses')
Widget previewExpensesListPopulated(BuildContext context, PreviewVariant variant) {
  final state = ExpensesListState(
    allExpenses: kFixtureAllExpenses,
    filteredExpenses: kFixtureAllExpenses,
    categoriesById: {for (final c in kFixtureCategories) c.id: c},
    filter: const ExpensesFilterState(),
    totalFilteredMonthlyEquivalent: kFixtureAllExpenses
        .accrualActiveAt(kFixtureReferenceDate)
        .totalMonthlyEquivalent(),
    now: kFixtureReferenceDate,
  );

  return _buildPreviewApp(
    context: context,
    variant: variant,
    overrides: [
      expensesListControllerProvider.overrideWith(
        () => _StaticExpensesListController(Stream.value(state)),
      ),
    ],
    child: const ExpensesScreen(),
  );
}

/// Empty state when no expenses exist.
@AlNettoPreview(name: 'Expenses List — Empty State', group: 'Expenses')
Widget previewExpensesListEmpty(BuildContext context, PreviewVariant variant) {
  final state = ExpensesListState(
    allExpenses: const [],
    filteredExpenses: const [],
    categoriesById: {for (final c in kFixtureCategories) c.id: c},
    filter: const ExpensesFilterState(),
    totalFilteredMonthlyEquivalent: const Money.fromCents(0),
    now: kFixtureReferenceDate,
  );

  return _buildPreviewApp(
    context: context,
    variant: variant,
    overrides: [
      expensesListControllerProvider.overrideWith(
        () => _StaticExpensesListController(Stream.value(state)),
      ),
    ],
    child: const ExpensesScreen(),
  );
}

// ============================================================================
// 2. EXPENSE DETAIL PREVIEWS
// ============================================================================

/// Detail screen of a standard ongoing monthly expense.
@AlNettoPreview(name: 'Expense Detail — Ongoing Rent', group: 'Expenses')
Widget previewExpenseDetailOngoing(BuildContext context, PreviewVariant variant) {
  final isIt = (Localizations.maybeLocaleOf(context)?.languageCode ?? 'it') == 'it';

  final expense = isIt
      ? Expense.fromTrusted(
          id: kFixtureExpenseRent.id,
          title: 'Affitto casa',
          amount: kFixtureExpenseRent.amount,
          recurrence: kFixtureExpenseRent.recurrence,
          categoryIds: const [kFixtureCategoryIdLeases],
          startDate: kFixtureExpenseRent.startDate,
        )
      : kFixtureExpenseRent;

  final category = isIt ? kFixtureCategoryLeases : kFixtureCategoryHousing;

  final state = ExpenseDetailState(
    expense: expense,
    primaryCategory: category,
    secondaryCategories: const [],
    now: kFixtureReferenceDate,
  );

  return _buildPreviewApp(
    context: context,
    variant: variant,
    overrides: [
      expenseDetailControllerProvider(kFixtureExpenseRent.id.value)
          .overrideWith(() => _StaticExpenseDetailController(Stream.value(state))),
    ],
    child: ExpenseDetailScreen(expenseId: kFixtureExpenseRent.id.value),
  );
}

/// Detail screen of a fixed-term installment expense with progress metrics.
@AlNettoPreview(name: 'Expense Detail — Loan Installments', group: 'Expenses')
Widget previewExpenseDetailLoan(BuildContext context, PreviewVariant variant) {
  final isIt = (Localizations.maybeLocaleOf(context)?.languageCode ?? 'it') == 'it';

  final expense = Expense.fromTrusted(
    id: const ExpenseId.fromTrusted('exp-loan-store'),
    title: isIt ? 'Finanziamento Auto' : 'Auto Loan',
    amount: const Money.fromCents(22000),
    recurrence: const Monthly.fromTrusted(10),
    categoryIds: const [kFixtureCategoryIdLoans],
    startDate: DateTime(2025, 10, 10),
    endDate: DateTime(2028, 9, 10),
    notes: isIt ? 'Contratto finanziamento #AL-2026-99' : 'Loan contract #AL-2026-99',
  );

  final state = ExpenseDetailState(
    expense: expense,
    primaryCategory: kFixtureCategoryLoans,
    secondaryCategories: const [],
    now: kFixtureReferenceDate,
  );

  return _buildPreviewApp(
    context: context,
    variant: variant,
    overrides: [
      expenseDetailControllerProvider(expense.id.value)
          .overrideWith(() => _StaticExpenseDetailController(Stream.value(state))),
    ],
    child: ExpenseDetailScreen(expenseId: expense.id.value),
  );
}

/// Detail screen of an ended/archived contract displaying the ended status banner.
@AlNettoPreview(name: 'Expense Detail — Ended Contract', group: 'Expenses')
Widget previewExpenseDetailEnded(BuildContext context, PreviewVariant variant) {
  final state = ExpenseDetailState(
    expense: kFixtureExpenseExpiredService,
    primaryCategory: kFixtureCategorySubscriptions,
    secondaryCategories: const [],
    now: kFixtureReferenceDate,
  );

  return _buildPreviewApp(
    context: context,
    variant: variant,
    overrides: [
      expenseDetailControllerProvider(kFixtureExpenseExpiredService.id.value)
          .overrideWith(() => _StaticExpenseDetailController(Stream.value(state))),
    ],
    child: ExpenseDetailScreen(expenseId: kFixtureExpenseExpiredService.id.value),
  );
}

// ============================================================================
// 3. EXPENSE FORM PREVIEWS
// ============================================================================

/// Form screen for creating a new expense.
@AlNettoPreview(name: 'Expense Form — New Expense', group: 'Expenses')
Widget previewExpenseFormNew(BuildContext context, PreviewVariant variant) {
  final state = ExpenseFormState(
    expenseId: null,
    title: '',
    amountText: '',
    recurrence: const Monthly.fromTrusted(1),
    primaryCategoryId: kFixtureCategoryHousing.id,
    secondaryCategoryIds: const {},
    startDate: kFixtureReferenceDate,
    availableCategories: kFixtureCategories,
  );

  return _buildPreviewApp(
    context: context,
    variant: variant,
    overrides: [
      expenseFormControllerProvider(null).overrideWith(() => _StaticExpenseFormController(state)),
    ],
    child: const ExpenseFormScreen(),
  );
}

/// Form screen for editing an existing expense.
@AlNettoPreview(name: 'Expense Form — Edit Expense', group: 'Expenses')
Widget previewExpenseFormEdit(BuildContext context, PreviewVariant variant) {
  final state = ExpenseFormState(
    expenseId: kFixtureExpenseNetflix.id.value,
    title: kFixtureExpenseNetflix.title,
    amountText: '17,99',
    recurrence: kFixtureExpenseNetflix.recurrence,
    primaryCategoryId: kFixtureCategorySubscriptions.id,
    secondaryCategoryIds: const {},
    startDate: kFixtureExpenseNetflix.startDate,
    availableCategories: kFixtureCategories,
  );

  return _buildPreviewApp(
    context: context,
    variant: variant,
    overrides: [
      expenseFormControllerProvider(kFixtureExpenseNetflix.id.value)
          .overrideWith(() => _StaticExpenseFormController(state)),
    ],
    child: ExpenseFormScreen(expenseId: kFixtureExpenseNetflix.id.value),
  );
}

/// Form screen displaying an unexpected save error banner.
@AlNettoPreview(name: 'Expense Form — Save Error', group: 'Expenses')
Widget previewExpenseFormError(BuildContext context, PreviewVariant variant) {
  final state = ExpenseFormState(
    expenseId: kFixtureExpenseNetflix.id.value,
    title: kFixtureExpenseNetflix.title,
    amountText: '17,99',
    recurrence: kFixtureExpenseNetflix.recurrence,
    primaryCategoryId: kFixtureCategorySubscriptions.id,
    secondaryCategoryIds: const {},
    startDate: kFixtureExpenseNetflix.startDate,
    availableCategories: kFixtureCategories,
    errorMessage: 'save_failed',
  );

  return _buildPreviewApp(
    context: context,
    variant: variant,
    overrides: [
      expenseFormControllerProvider(kFixtureExpenseNetflix.id.value)
          .overrideWith(() => _StaticExpenseFormController(state)),
    ],
    child: ExpenseFormScreen(expenseId: kFixtureExpenseNetflix.id.value),
  );
}

// ============================================================================
// 4. REMINDER WIDGET PREVIEWS
// ============================================================================

/// Expense form reminder toggle card in enabled state.
@AlNettoPreview(name: 'Expense Reminder Card — Enabled', group: 'Expenses')
Widget previewExpenseReminderCardEnabled(BuildContext context, PreviewVariant variant) {
  return _buildPreviewApp(
    context: context,
    variant: variant,
    overrides: const [],
    child: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ExpenseReminderCard(
            reminderEnabled: true,
            isGloballyEnabled: true,
            onReminderToggled: (_) {},
          ),
        ),
      ),
    ),
  );
}

/// Expense form reminder toggle card when reminders are globally disabled.
@AlNettoPreview(name: 'Expense Reminder Card — Globally Disabled', group: 'Expenses')
Widget previewExpenseReminderCardGloballyDisabled(BuildContext context, PreviewVariant variant) {
  return _buildPreviewApp(
    context: context,
    variant: variant,
    overrides: const [],
    child: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ExpenseReminderCard(
            reminderEnabled: true,
            isGloballyEnabled: false,
            onReminderToggled: (_) {},
          ),
        ),
      ),
    ),
  );
}

/// Expense detail reminder info and toggle card.
@AlNettoPreview(name: 'Expense Detail Reminder Card — Active', group: 'Expenses')
Widget previewExpenseDetailReminderCardActive(BuildContext context, PreviewVariant variant) {
  return _buildPreviewApp(
    context: context,
    variant: variant,
    overrides: const [],
    child: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ExpenseDetailReminderCard(
            reminderEnabled: true,
            isGloballyEnabled: true,
            reminderDaysBefore: 1,
            reminderTimeFormatted: '09:00',
            onReminderToggled: (_) {},
          ),
        ),
      ),
    ),
  );
}
