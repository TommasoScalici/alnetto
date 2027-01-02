// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get analyticsAllTagsDescription =>
      'Includes cross-category exposure across all tags and secondary categories.';

  @override
  String get analyticsBreakdownSectionTitle => 'Category breakdown';

  @override
  String get analyticsCashflowBudgetLimit => 'Monthly budget';

  @override
  String get analyticsCashflowMonthlyAverage => 'Monthly average';

  @override
  String get analyticsCashflowPeakMonth => 'Peak month';

  @override
  String get analyticsCashflowSectionSubtitle =>
      'Actual cash outflow compared to normalized average';

  @override
  String get analyticsCashflowSectionTitle => 'Cash Flow & 12-Month Projection';

  @override
  String get analyticsDonutDeselectHint => 'Tap to deselect';

  @override
  String analyticsDonutOverviewSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String get analyticsDonutOverviewTitle => 'Monthly total';

  @override
  String analyticsDonutSelectedSubtitle(String percentage, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
    );
    return '$percentage% • $_temp0';
  }

  @override
  String get analyticsEmptyAction => 'Add expense';

  @override
  String get analyticsEmptyDescription =>
      'Add recurring expenses to view cost breakdowns and annual projections.';

  @override
  String get analyticsEmptyTitle => 'No analytics data';

  @override
  String analyticsExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
    );
    return '$_temp0';
  }

  @override
  String get analyticsModeAllTags => 'All tags';

  @override
  String get analyticsModePrimary => 'Primary categories only';

  @override
  String analyticsMomBaselineDiff(String amount) {
    return '$amount vs monthly average';
  }

  @override
  String analyticsMomEqualLabel(String previousMonth) {
    return 'In line with $previousMonth';
  }

  @override
  String analyticsMomHigherLabel(String amount, String percentage, String previousMonth) {
    return '+$amount ($percentage% vs $previousMonth)';
  }

  @override
  String analyticsMomLowerLabel(String amount, String percentage, String previousMonth) {
    return '-$amount ($percentage% vs $previousMonth)';
  }

  @override
  String get analyticsMonthlyTotalLabel => 'Recurring monthly total';

  @override
  String get analyticsPeakDriversTitle => 'Periodic expenses this month';

  @override
  String analyticsPercentageLabel(String percentage) {
    return '$percentage% of total';
  }

  @override
  String get analyticsPrimaryDescription =>
      'Each expense is 100% attributed to its primary category.';

  @override
  String get analyticsTitle => 'Analytics';

  @override
  String get analyticsTopCategoryLabel => 'Highest spending category';

  @override
  String get analyticsYearlyProjectionHelp =>
      'Estimated annual spending based on the current monthly total multiplied by 12 months';

  @override
  String get analyticsYearlyProjectionLabel => 'Annual projection';

  @override
  String get appTitle => 'AlNetto';

  @override
  String get authErrorAccountUnavailable =>
      'This Google account cannot be used right now. Please check your account and try again.';

  @override
  String get authErrorConfiguration =>
      'Google Sign-In is not properly configured for this build. Please try again later.';

  @override
  String get authErrorNetwork =>
      'Network error while signing in with Google. Please check your connection and try again.';

  @override
  String get authErrorRequiresRecentLogin =>
      'For security reasons, please verify your Google account again before permanently deleting your account.';

  @override
  String get authErrorUnknown => 'Could not sign in with Google. Please try again.';

  @override
  String get authLinkClearAndStartFreshAction => 'Clear local data and continue';

  @override
  String get authLinkKeepAndMergeAction => 'Keep and link local data';

  @override
  String authLinkLocalDataDescription(String email) {
    return 'Before linking $email, choose how to handle the data currently saved locally on this device.';
  }

  @override
  String get authLinkLocalDataTitle => 'Local data found on this device';

  @override
  String get authLinkLocalSummaryAdditional =>
      'Monthly income settings or custom categories are also configured.';

  @override
  String authLinkLocalSummaryExpenses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses saved locally',
      one: '1 expense saved locally',
      zero: 'No expenses saved locally',
    );
    return '$_temp0';
  }

  @override
  String authLinkSuccessSnackbar(String email) {
    return 'Google account linked: $email';
  }

  @override
  String authLinkSwitchAccountDescription(String previousEmail, String newEmail) {
    return 'Data currently on this device was previously linked to $previousEmail. Choose whether to keep and merge it with $newEmail or start fresh for this account.';
  }

  @override
  String get authLinkSwitchAccountTitle => 'Different Google account detected';

  @override
  String get categoriesCustomEmptyState =>
      'No custom secondary tags created. Tap \"New tag\" to add a thematic scope (e.g. Home, Car, Work).';

  @override
  String get categoriesDeleteConfirmAction => 'Delete';

  @override
  String categoriesDeleteDialogMessage(String name) {
    return 'Are you sure you want to delete category \"$name\"?';
  }

  @override
  String get categoriesDeleteDialogTitle => 'Delete category?';

  @override
  String get categoriesHiddenBadge => 'Disabled';

  @override
  String categoriesPillarCannotBeHiddenMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This pillar cannot be disabled because $count active expenses are linked to it. Reassign or end the expenses before disabling this pillar.',
      one: 'This pillar cannot be disabled because 1 active expense is linked to it. Reassign or end the expense before disabling this pillar.',
    );
    return '$_temp0';
  }

  @override
  String get categoriesPillarCannotBeHiddenTitle => 'Pillar in Use';

  @override
  String categoriesPillarHiddenToast(String name) {
    return '$name category hidden';
  }

  @override
  String categoriesPillarShownToast(String name) {
    return '$name category shown';
  }

  @override
  String categoriesPresetCreatedToast(String name) {
    return 'Tag \"$name\" added';
  }

  @override
  String get categoriesQuickPresetsSubtitle => 'Tap a context to add it immediately to your tags';

  @override
  String get categoriesQuickPresetsTitle => 'Suggested tags';

  @override
  String get categoriesScreenAddAction => 'New category';

  @override
  String get categoriesScreenEmptyDescription =>
      'Create custom categories to organize your recurring expenses.';

  @override
  String get categoriesScreenEmptyTitle => 'No categories';

  @override
  String get categoriesScreenTitle => 'Manage categories';

  @override
  String get categoriesSectionCustomSubtitle =>
      'Custom thematic scopes to group and filter your expenses (the WHAT)';

  @override
  String get categoriesSectionCustomTitle => 'Tags & Secondary Categories';

  @override
  String get categoriesSectionSystemSubtitle =>
      'Define the contractual nature of the payment (the HOW) and are immutable';

  @override
  String get categoriesSectionSystemTitle => 'Primary Categories';

  @override
  String get categoriesSystemBadge => 'System';

  @override
  String get categoriesSystemImmutableTooltip => 'Predefined system category (read-only)';

  @override
  String get categoriesToggleVisibilityTooltip => 'Enable or disable visibility for this pillar';

  @override
  String categoriesVisibilitySwitchSemantics(String categoryName) {
    return '$categoryName category visibility';
  }

  @override
  String categoryBrandIconA11yLabel(String brand) {
    return '$brand icon';
  }

  @override
  String categoryColorLabel(String colorKey) {
    String _temp0 = intl.Intl.selectLogic(colorKey, {
      'emerald': 'Emerald',
      'indigo': 'Indigo',
      'amber': 'Amber',
      'cyan': 'Cyan',
      'blue': 'Blue',
      'rose': 'Rose',
      'purple': 'Purple',
      'teal': 'Teal',
      'slate': 'Slate',
      'other': 'Color',
    });
    return '$_temp0';
  }

  @override
  String get categoryEditorBrandColorAutomaticHint => 'Official brand color applied automatically';

  @override
  String get categoryEditorCancelAction => 'Cancel';

  @override
  String get categoryEditorColorSection => 'Color';

  @override
  String get categoryEditorEditTitle => 'Edit category';

  @override
  String get categoryEditorIconSection => 'Icon';

  @override
  String get categoryEditorIconTabBrands => 'Brands';

  @override
  String get categoryEditorIconTabGeneral => 'General';

  @override
  String get categoryEditorNameDuplicate => 'A category with this name already exists.';

  @override
  String get categoryEditorNameLabel => 'Category name';

  @override
  String get categoryEditorNameRequired => 'Category name is required.';

  @override
  String get categoryEditorNewTitle => 'New category';

  @override
  String get categoryEditorSaveAction => 'Save';

  @override
  String categoryIconLabel(String iconKey) {
    String _temp0 = intl.Intl.selectLogic(iconKey, {
      'home': 'Home',
      'subscriptions': 'Subscriptions',
      'directions_car': 'Car',
      'bolt': 'Utilities',
      'account_balance': 'Bank',
      'fitness_center': 'Fitness',
      'health_and_safety': 'Insurance',
      'apartment': 'Apartment',
      'smartphone': 'Smartphone',
      'tv': 'TV and streaming',
      'shopping_bag': 'Shopping',
      'restaurant': 'Dining',
      'play_circle': 'Media',
      'star': 'Favorites',
      'school': 'Education',
      'receipt_long': 'Taxes',
      'flight': 'Travel',
      'pets': 'Pets',
      'work': 'Work',
      'wifi': 'Internet and Wi-Fi',
      'local_gas_station': 'Fuel',
      'credit_card': 'Credit card',
      'medical_services': 'Health',
      'computer': 'Computer',
      'child_care': 'Childcare',
      'water_drop': 'Water',
      'local_fire_department': 'Heating',
      'solar_power': 'Solar power',
      'delete_outline': 'Waste',
      'router': 'Router',
      'two_wheeler': 'Motorcycle',
      'pedal_bike': 'Bicycle',
      'train': 'Train',
      'directions_subway': 'Subway',
      'local_parking': 'Parking',
      'toll': 'Toll',
      'payments': 'Payments',
      'savings': 'Savings',
      'gavel': 'Legal',
      'shield': 'Protection',
      'movie': 'Movies',
      'music_note': 'Music',
      'menu_book': 'Books and magazines',
      'spa': 'Wellness',
      'local_laundry_service': 'Laundry',
      'sports_esports': 'Gaming',
      'phone_android': 'Mobile phone',
      'security': 'Security',
      'handyman': 'Maintenance',
      'cleaning_services': 'Cleaning',
      'category': 'Category',
      'other': 'Category',
    });
    return '$_temp0';
  }

  @override
  String get categoryIconPickerSearchHint => 'Search icon...';

  @override
  String get categoryNameCare => 'Tuition & Care';

  @override
  String get categoryNameInstallments => 'Installments';

  @override
  String get categoryNameInsurance => 'Insurance';

  @override
  String get categoryNameLeases => 'Leases';

  @override
  String get categoryNameLoans => 'Loans';

  @override
  String get categoryNameSubscriptions => 'Subscriptions';

  @override
  String get categoryNameTaxes => 'Taxes';

  @override
  String get categoryNameUtilities => 'Utilities';

  @override
  String get categorySubtitleCare => 'Nurseries, school tuition, canteens and care facilities';

  @override
  String get categorySubtitleInstallments => 'Short-term split purchases and Buy Now Pay Later';

  @override
  String get categorySubtitleInsurance => 'Vehicle, home, health, life and legal policies';

  @override
  String get categorySubtitleLeases => 'Real estate rent, leases and long-term rentals';

  @override
  String get categorySubtitleLoans => 'Mortgages, personal loans and bank debt';

  @override
  String get categorySubtitleSubscriptions =>
      'Digital services, streaming, software, gyms and clubs';

  @override
  String get categorySubtitleTaxes => 'Periodic taxes, road tax, duties and professional fees';

  @override
  String get categorySubtitleUtilities => 'Energy supplies, water, telecom, broadband and condo';

  @override
  String commonActionCountdown(String action, int seconds) {
    return '$action (${seconds}s)';
  }

  @override
  String get commonActionFailedSnackbar => 'Operation failed. Please try again.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDecrement => 'Decrement';

  @override
  String get commonIncrement => 'Increment';

  @override
  String get commonLoadErrorDescription =>
      'An unexpected problem occurred. Please try again in a moment.';

  @override
  String get commonLoadErrorTitle => 'Unable to load data';

  @override
  String get commonRetryAction => 'Try again';

  @override
  String get commonUndo => 'Undo';

  @override
  String get contractChangeFixTypoSubtitle => 'Retroactively corrects a typo or entry error.';

  @override
  String get contractChangeFixTypoTitle => 'Fix an error';

  @override
  String get contractChangeNewRateSubtitle =>
      'Keeps past history intact to the cent. The new rate takes effect from the 1st of the current month.';

  @override
  String get contractChangeNewRateTitle => 'New rate from today (Recommended)';

  @override
  String get contractChangeSheetSubtitle =>
      'You modified the financial terms of an expense with consolidated past deadlines.';

  @override
  String get contractChangeSheetTitle => 'Update contract terms';

  @override
  String get dashboardAddFirstExpenseAction => 'Add first expense';

  @override
  String get dashboardBaseSalaryLabel => 'Base salary';

  @override
  String get dashboardCashFlowExpensesLabel => 'Month\'s outflow';

  @override
  String get dashboardContinuousExpense => 'Ongoing expense';

  @override
  String dashboardContinuousInfinityEveryNMonths(int months) {
    return '∞ Every $months months';
  }

  @override
  String get dashboardContinuousInfinityMonthly => '∞ Monthly';

  @override
  String get dashboardContinuousInfinityWeekly => '∞ Weekly';

  @override
  String get dashboardContinuousInfinityYearly => '∞ Yearly';

  @override
  String get dashboardDebitedThisMonthLabel => 'Already debited';

  @override
  String get dashboardDebitsCompletionLabel => 'Monthly progress';

  @override
  String dashboardDebitsCompletionValue(String debited, String total, int percentage) {
    return '$debited of $total ($percentage%)';
  }

  @override
  String get dashboardDisplayModeA11yLabel => 'Dashboard calculation mode';

  @override
  String dashboardDueDateFormatted(String date) {
    return 'Due on $date';
  }

  @override
  String get dashboardDueDateToday => 'Today';

  @override
  String get dashboardDueDateTomorrow => 'Tomorrow';

  @override
  String get dashboardEditIncomeAction => 'Edit income';

  @override
  String get dashboardEmptyExpensesDescription =>
      'Add your recurring subscriptions, bills, and fixed expenses to track your net income.';

  @override
  String get dashboardEmptyExpensesTitle => 'No expenses recorded';

  @override
  String get dashboardErrorRetryAction => 'Reload';

  @override
  String get dashboardErrorTitle => 'Unable to load dashboard';

  @override
  String get dashboardFixedExpensesLabel => 'Fixed expenses';

  @override
  String get dashboardIncomeOverrideBadge => 'Modified';

  @override
  String get dashboardInsightAddFirst => 'Add your first expense to track upcoming due dates.';

  @override
  String get dashboardInsightAllDebited => 'All monthly debits completed';

  @override
  String get dashboardInsightAllDebitedSub => 'No further debits scheduled for this month.';

  @override
  String get dashboardInsightDueToday => '1 expense due today';

  @override
  String get dashboardInsightDueTomorrow => '1 expense due tomorrow';

  @override
  String dashboardInsightNextDebit(String amount, String date, String title) {
    return 'Next debit: $amount on $date ($title)';
  }

  @override
  String get dashboardInsightNoExpenses => 'No active fixed expenses right now';

  @override
  String dashboardInsightUpcomingDays(int days) {
    return 'No expenses due in the next $days days';
  }

  @override
  String dashboardInstallmentProgress(int completed, int total) {
    return 'Installment $completed of $total';
  }

  @override
  String get dashboardModeAccrual => 'Amortized (Avg)';

  @override
  String get dashboardModeAccrualDescription => 'Normalized monthly average';

  @override
  String get dashboardModeCashFlow => 'Monthly Cash';

  @override
  String get dashboardModeCashFlowDescription => 'Actual cash outflow this month';

  @override
  String get dashboardMonthCapsuleCurrent => 'Return to current month';

  @override
  String get dashboardMonthCapsuleNext => 'Next month';

  @override
  String get dashboardMonthCapsulePrev => 'Previous month';

  @override
  String get dashboardMonthlyIncomeLabel => 'Monthly Income';

  @override
  String get dashboardMonthlyTotalLabel => 'Monthly recurring total';

  @override
  String dashboardNetMarginAvailable(String amount) {
    return '$amount available';
  }

  @override
  String get dashboardNetMarginLabel => 'Net margin';

  @override
  String get dashboardNewExpenseFab => 'New expense';

  @override
  String get dashboardNoIncomeDescription =>
      'Set your net monthly income to discover your Safe to Spend margin after fixed commitments.';

  @override
  String get dashboardNoIncomeTitle => 'No income configured';

  @override
  String get dashboardNoUpcomingInWindowDescription =>
      'All your active expenses are due beyond this window.';

  @override
  String dashboardNoUpcomingInWindowNextExpense(String title, String amount, String date) {
    return 'Next charge: $title ($amount) on $date.';
  }

  @override
  String dashboardNoUpcomingInWindowTitle(int days) {
    return 'No bills due in the next $days days';
  }

  @override
  String get dashboardNoUpcomingMonthDescription =>
      'All recorded expenses are paused or ended for this period.';

  @override
  String get dashboardNoUpcomingMonthTitle => 'No active debits this month';

  @override
  String dashboardPendingToDebit(String amount) {
    return '$amount pending debit';
  }

  @override
  String dashboardPeriodSuffixEveryNMonths(int months) {
    return '/ ${months}m';
  }

  @override
  String get dashboardPeriodSuffixMonthly => '/ month';

  @override
  String get dashboardPeriodSuffixWeekly => '/ week';

  @override
  String get dashboardPeriodSuffixYearly => '/ year';

  @override
  String get dashboardRemainingThisMonthLabel => 'Remaining to debit';

  @override
  String get dashboardSafeToSpendSubtitle => 'Free spending capacity';

  @override
  String get dashboardSafeToSpendTitle => 'Safe to Spend';

  @override
  String get dashboardScheduledFixedExpensesTitle => 'Scheduled fixed expenses';

  @override
  String get dashboardSetIncomeAction => 'Set salary';

  @override
  String get dashboardStatusComfortable => 'Under budget';

  @override
  String get dashboardStatusConstrained => 'Near limit';

  @override
  String get dashboardStatusDeficit => 'Over budget';

  @override
  String dashboardUpcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
      zero: 'No expenses',
    );
    return '$_temp0';
  }

  @override
  String dashboardUpcomingHeaderSummary(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count · $total',
      one: '1 · $total',
    );
    return '$_temp0';
  }

  @override
  String get dashboardUpcomingTitle => 'Upcoming payments';

  @override
  String dashboardUpcomingWindowA11yLabel(int days) {
    return 'Show bills due within the next $days days';
  }

  @override
  String dashboardUpcomingWindowDayShort(int days) {
    return '${days}d';
  }

  @override
  String get dashboardViewAllExpensesAction => 'View all';

  @override
  String get dataExportCsvSubtitle =>
      'Compatible with any spreadsheet software, UTF-8 BOM encoding';

  @override
  String get dataExportCsvTitle => 'Standard CSV table (.csv)';

  @override
  String get dataExportDownloadTemplate => 'Download Standard Template';

  @override
  String get dataExportExcelSubtitle =>
      'Multi-tab with pillar summary and full recurring expenses sheet';

  @override
  String get dataExportExcelTitle => 'Excel / Google Sheets workbook (.xlsx)';

  @override
  String get dataExportJsonSubtitle =>
      '100% fidelity for categories, profile, incomes, and expenses for restore or transfer';

  @override
  String get dataExportJsonTitle => 'Full AlNetto backup (.json)';

  @override
  String get dataExportSubtitle =>
      'Choose your preferred format to export or analyze your expenses';

  @override
  String get dataExportTemplateCsv => 'CSV Template (.csv)';

  @override
  String get dataExportTemplateXlsx => 'Excel Template (.xlsx)';

  @override
  String get dataExportTitle => 'Export data and expenses';

  @override
  String get dataImportAiProBadge => 'AI Smart Import · Coming with PRO';

  @override
  String get dataImportAiProDescription =>
      'Coming with AlNetto PRO: upload any unformatted CSV or Excel file and AI will convert your expenses on the fly. Tap for early access.';

  @override
  String get dataImportDeselectAll => 'Deselect all';

  @override
  String get dataImportDownloadTemplateNotice =>
      'Want to prepare your expenses offline? Download our free template.';

  @override
  String get dataImportErrorAiFailed =>
      'AI conversion failed. Check your connection and try again.';

  @override
  String get dataImportErrorAiInvalidResponse =>
      'Invalid AI response. Please try again or use the AlNetto template.';

  @override
  String get dataImportErrorAiNoExpenses =>
      'No recurring expenses could be identified in the selected file.';

  @override
  String get dataImportErrorAiUnavailable => 'AI import is currently unavailable.';

  @override
  String get dataImportErrorCommitFailed => 'An error occurred while saving the imported expenses.';

  @override
  String get dataImportErrorEmptyWorkbook => 'The selected Excel workbook is empty.';

  @override
  String get dataImportErrorFileTooLarge => 'The file exceeds the maximum allowed size (10 MB).';

  @override
  String get dataImportErrorGeneric => 'Unable to import the selected file.';

  @override
  String get dataImportErrorInvalidExcel =>
      'Unable to read the Excel file. Please verify it is not corrupted.';

  @override
  String get dataImportErrorInvalidJson => 'The JSON file is invalid or corrupted.';

  @override
  String get dataImportErrorNoJsonExpenses => 'No valid expenses were found in the JSON file.';

  @override
  String get dataImportErrorNoRows => 'No data rows were found in the spreadsheet.';

  @override
  String get dataImportPasteConfirmAction => 'Analyze';

  @override
  String get dataImportPasteDialogHint => 'Paste CSV rows, spreadsheet text, or a JSON backup...';

  @override
  String get dataImportPasteTextAction => 'Paste raw text';

  @override
  String get dataImportPickFileAction => 'Select file (.xlsx, .csv, .json)';

  @override
  String get dataImportProGateMessage =>
      'This file uses a custom layout: automatic AI import is coming with AlNetto PRO. Join early access or use our free standard template right now.';

  @override
  String get dataImportProGateTitle => 'Coming with AlNetto PRO';

  @override
  String dataImportReviewCommitAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
    );
    return 'Import $_temp0';
  }

  @override
  String dataImportReviewDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses detected',
      one: '1 expense detected',
    );
    return '$_temp0';
  }

  @override
  String get dataImportReviewSourceAi => 'Converted with AI (PRO)';

  @override
  String get dataImportReviewSourceStandard => 'AlNetto Standard Format';

  @override
  String get dataImportReviewSourceTemplate => 'AlNetto Template (Enriched)';

  @override
  String get dataImportReviewTitle => 'Review expenses to import';

  @override
  String dataImportReviewTotalCommitment(String amount) {
    return 'Monthly total: $amount';
  }

  @override
  String get dataImportSelectAll => 'Select all';

  @override
  String dataImportSelectedCandidatesCount(int selected, int total) {
    return '$selected of $total selected';
  }

  @override
  String get dataImportSubtitle =>
      'Upload an AlNetto backup, a standard sheet, or any Excel/CSV with AI';

  @override
  String dataImportSuccessSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses added',
      one: '1 expense added',
    );
    return 'Import completed: $_temp0!';
  }

  @override
  String get dataImportTitle => 'Import data and expenses';

  @override
  String get expenseDetailBackAction => 'Back to expenses';

  @override
  String get expenseDetailDeleteAction => 'Delete';

  @override
  String get expenseDetailDeleteConfirmAction => 'Delete expense';

  @override
  String get expenseDetailDeleteConfirmMessage =>
      'Are you sure you want to delete this expense? This action cannot be undone and will permanently remove it from your database.';

  @override
  String get expenseDetailDeleteConfirmTitle => 'Delete expense?';

  @override
  String get expenseDetailDeletePermanentConfirm => 'Delete permanently';

  @override
  String get expenseDetailDeleteWarningMessage =>
      'Warning: deleting this expense will permanently erase all data and charts from past months. If you only cancelled the service, use \'Terminate contract\' instead.';

  @override
  String get expenseDetailDeleteWarningTitle => 'Permanent deletion';

  @override
  String get expenseDetailDeletedToast => 'Expense deleted';

  @override
  String get expenseDetailEditAction => 'Edit';

  @override
  String get expenseDetailEndedBanner =>
      'Contract ended: excluded from current and future expenses, while past months\' history remains preserved.';

  @override
  String get expenseDetailIndefinite => 'Indefinite duration';

  @override
  String get expenseDetailInstallmentPlanTitle => 'Installment plan';

  @override
  String get expenseDetailInstallmentsCompletedLabel => 'Paid installments';

  @override
  String get expenseDetailInstallmentsRemainingLabel => 'Remaining installments';

  @override
  String get expenseDetailMonthlyEquivalentLabel => 'Monthly equivalent';

  @override
  String get expenseDetailNextDueDateLabel => 'Next payment due';

  @override
  String get expenseDetailNoDueDate => 'No upcoming payment scheduled';

  @override
  String get expenseDetailNotFound => 'Expense not found';

  @override
  String get expenseDetailNotFoundDesc =>
      'The requested expense no longer exists or was removed from your records.';

  @override
  String get expenseDetailNotesLabel => 'Notes';

  @override
  String get expenseDetailPauseAction => 'Pause expense';

  @override
  String get expenseDetailPauseConfirm => 'Confirm pause';

  @override
  String get expenseDetailPauseDateLabel => 'Resumption date (optional)';

  @override
  String get expenseDetailPauseIndefinite => 'Indefinitely';

  @override
  String get expenseDetailPauseScheduled => 'Until a specific date';

  @override
  String get expenseDetailPauseSheetSubtitle =>
      'Suspends future payments without erasing the record of months when the expense was active and paid.';

  @override
  String get expenseDetailPauseSheetTitle => 'Pause expense';

  @override
  String get expenseDetailPausedBanner =>
      'Expense is paused: excluded from upcoming due dates and calculations.';

  @override
  String get expenseDetailPausedToast => 'Expense paused';

  @override
  String get expenseDetailPrimaryCategoryLabel => 'Primary category';

  @override
  String get expenseDetailRecurrenceLabel => 'Recurrence cadence';

  @override
  String expenseDetailReminderActive(int daysBefore, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      daysBefore,
      locale: localeName,
      other: '$daysBefore days before',
      one: '1 day before',
      zero: 'same day',
    );
    return 'Reminder active ($_temp0 at $time)';
  }

  @override
  String get expenseDetailReminderDisabled => 'Reminder disabled for this expense';

  @override
  String get expenseDetailReminderToggledActiveToast => 'Reminder enabled for this expense';

  @override
  String get expenseDetailReminderToggledDisabledToast => 'Reminder disabled for this expense';

  @override
  String get expenseDetailResumeAction => 'Resume expense';

  @override
  String get expenseDetailResumedToast => 'Expense resumed';

  @override
  String get expenseDetailSecondaryTagsLabel => 'Secondary tags';

  @override
  String get expenseDetailSingleChargeLabel => 'Single charge';

  @override
  String get expenseDetailTerminateAction => 'Terminate contract';

  @override
  String get expenseDetailTerminateConfirm => 'Terminate contract';

  @override
  String get expenseDetailTerminateDialogMessage =>
      'The expense will be archived: it will no longer be counted in current or future expenses, but past months\' history will be fully preserved.';

  @override
  String get expenseDetailTerminateDialogTitle => 'Terminate this contract?';

  @override
  String get expenseDetailTerminatedToast => 'Contract terminated and archived';

  @override
  String get expenseDetailTitle => 'Expense details';

  @override
  String get expenseDetailTotalContractAmountLabel => 'Total contract commitment';

  @override
  String get expenseDetailUpdateBillAction => 'Update latest bill';

  @override
  String get expenseDetailValidityPeriodLabel => 'Contract validity period';

  @override
  String get expenseDetailVariableBillSubtitle =>
      'Safe to Spend uses the average estimate, while cashflow reflects the actual bill.';

  @override
  String get expenseDetailVariableBillTitle => 'Variable amount expense';

  @override
  String get expenseDetailVariableLastBillLabel => 'Latest recorded bill';

  @override
  String get expenseDetailVariableNoBillLabel => 'No bill recorded for this period';

  @override
  String get expenseFormAddSecondaryTagAction => 'New tag';

  @override
  String get expenseFormAmountEstimateLabel => 'Reference average estimate';

  @override
  String get expenseFormAmountHint => '€0.00';

  @override
  String get expenseFormAmountInvalid => 'Enter a valid amount greater than zero';

  @override
  String get expenseFormAmountLabel => 'Amount per charge';

  @override
  String get expenseFormAmountTooHigh => 'Maximum allowed amount is €999,999.99';

  @override
  String get expenseFormContinuousInfoBanner =>
      'No planned end date. The expense will be included in monthly fixed commitments until manually cancelled.';

  @override
  String get expenseFormContinuousYearlyCostLabel => 'Estimated annual cost';

  @override
  String get expenseFormCreatedToast => 'Expense created successfully';

  @override
  String expenseFormDebitDayA11yLabel(int day) {
    return 'Day $day of the month';
  }

  @override
  String get expenseFormDebitDayLabel => 'Debit day';

  @override
  String get expenseFormDebitMonthLabel => 'Debit month';

  @override
  String get expenseFormDebitWeekdayLabel => 'Day of the week';

  @override
  String get expenseFormDirectInstallmentsDialogAction => 'Confirm';

  @override
  String get expenseFormDirectInstallmentsDialogTitle => 'Set installment count';

  @override
  String get expenseFormDiscardCancel => 'Keep editing';

  @override
  String get expenseFormDiscardConfirm => 'Discard';

  @override
  String get expenseFormDiscardMessage =>
      'You have unsaved changes. Do you want to leave without saving?';

  @override
  String get expenseFormDiscardTitle => 'Unsaved changes';

  @override
  String get expenseFormDurationContinuous => 'Continuous expense';

  @override
  String get expenseFormDurationContinuousHint => 'No end date, active until cancelled';

  @override
  String get expenseFormDurationTerminated => 'Fixed term';

  @override
  String get expenseFormDurationTerminatedHint => 'Installments with planned end date';

  @override
  String get expenseFormDurationTypeLabel => 'Duration type';

  @override
  String get expenseFormEditTitle => 'Edit expense';

  @override
  String get expenseFormEndDateClear => 'Remove end date';

  @override
  String get expenseFormEndDateInvalid => 'End date cannot be earlier than start date';

  @override
  String get expenseFormEndDateLabel => 'End date or final installment (optional)';

  @override
  String get expenseFormEstimatedEndDateLabel => 'Estimated completion';

  @override
  String get expenseFormIconPickerTooltip => 'Change expense icon';

  @override
  String get expenseFormIconProTooltip => 'Customize expense icon with AlNetto PRO';

  @override
  String get expenseFormInstallmentsCountLabel => 'Total number of installments';

  @override
  String expenseFormInstallmentsCountPlural(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count installments',
      one: '1 installment',
    );
    return '$_temp0';
  }

  @override
  String get expenseFormInstallmentsUnitMonths => 'Months';

  @override
  String get expenseFormInstallmentsUnitYears => 'Years';

  @override
  String expenseFormIntervalMonthsPlural(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get expenseFormNewTitle => 'New expense';

  @override
  String get expenseFormNoCategorySelected => 'Select a primary category';

  @override
  String get expenseFormNoSecondaryTagsHint =>
      'No secondary tags created yet. Add one to better organize your expenses.';

  @override
  String get expenseFormNotesHint => 'Add a reminder or any useful detail...';

  @override
  String get expenseFormNotesLabel => 'Notes (optional)';

  @override
  String get expenseFormPreviewSectionTitle => 'Real-time calculated summary';

  @override
  String get expenseFormPrimaryCategorySectionTitle => 'Primary category (mandatory)';

  @override
  String get expenseFormQuickAmountPresetsLabel => 'Quick presets';

  @override
  String get expenseFormRecurrenceDayOfMonth => 'Day of month';

  @override
  String get expenseFormRecurrenceDayOfWeek => 'Day of week';

  @override
  String get expenseFormRecurrenceEveryNMonths => 'Every N months';

  @override
  String get expenseFormRecurrenceIntervalMonths => 'Interval (months)';

  @override
  String get expenseFormRecurrenceMonthOfYear => 'Month of year';

  @override
  String get expenseFormRecurrenceMonthly => 'Monthly';

  @override
  String get expenseFormRecurrenceSectionTitle => 'Recurrence schedule';

  @override
  String get expenseFormRecurrenceWeekly => 'Weekly';

  @override
  String get expenseFormRecurrenceYearly => 'Yearly';

  @override
  String get expenseFormReminderGloballyDisabled => 'Reminders are disabled in Settings';

  @override
  String get expenseFormReminderLabel => 'Due date reminder';

  @override
  String get expenseFormReminderSubtitle => 'Remind me before payment or renewal';

  @override
  String get expenseFormSaveAction => 'Save expense';

  @override
  String get expenseFormSaveError =>
      'Unable to save the expense. Check the entered details and try again.';

  @override
  String get expenseFormSecondaryCategoriesSectionTitle => 'Tags & secondary categories (optional)';

  @override
  String get expenseFormSmartSuggestionsLabel => 'Smart suggestions';

  @override
  String get expenseFormStartDateLabel => 'First charge date';

  @override
  String get expenseFormTitleHint => 'E.g. Rent, Netflix, Electricity, Mortgage...';

  @override
  String get expenseFormTitleLabel => 'Expense title';

  @override
  String get expenseFormTitleRequired => 'Expense title is mandatory';

  @override
  String get expenseFormTotalFinancingLabel => 'Total loan amount';

  @override
  String get expenseFormUpdatedToast => 'Expense updated successfully';

  @override
  String get expenseFormValidationAmountAnnouncement => 'Enter a valid amount to continue';

  @override
  String get expenseFormValidationTitleAnnouncement => 'Enter an expense name to continue';

  @override
  String get expenseFormVariableAmountHint =>
      'The entered amount serves as a monthly estimate. You can update actual bills to track real cashflow.';

  @override
  String get expenseFormVariableAmountLabel => 'Variable amount or floating bill';

  @override
  String expenseFormYearsPlural(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get expenseIconPickerAutoOption => 'Automatic';

  @override
  String get expenseIconPickerAutoSubtitle => 'Automatically detect from the expense name';

  @override
  String get expenseIconPickerNoneOption => 'Use category icon';

  @override
  String get expenseIconPickerNoneSubtitle => 'Always show the primary category icon';

  @override
  String get expenseIconPickerSearchHint => 'Search brand or icon...';

  @override
  String get expenseIconPickerTitle => 'Expense icon';

  @override
  String get expenseQuickActionsDetails => 'View details';

  @override
  String get expenseQuickActionsEdit => 'Edit expense';

  @override
  String get expenseQuickActionsLongPressHint => 'Long press for quick actions';

  @override
  String get expenseQuickActionsPause => 'Pause expense';

  @override
  String get expenseQuickActionsResume => 'Resume expense';

  @override
  String get expenseQuickActionsTitle => 'Quick actions';

  @override
  String get expenseQuickActionsUpdateBill => 'Update last bill';

  @override
  String get expenseTileEndedBadge => 'Ended';

  @override
  String expenseTileLastBilledBadge(String amount) {
    return 'Last: $amount';
  }

  @override
  String get expenseTilePausedBadge => 'Paused';

  @override
  String get expenseTileVariableBadge => 'Variable';

  @override
  String expensesCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
      zero: 'No expenses',
    );
    return '$_temp0';
  }

  @override
  String get expensesEmptyAction => 'Add expense';

  @override
  String get expensesEmptySubtitle =>
      'Add your first recurring expense to start tracking fixed commitments.';

  @override
  String get expensesEmptyTitle => 'No expenses recorded';

  @override
  String get expensesErrorTitle => 'Unable to load expenses';

  @override
  String get expensesFilterActive => 'Active';

  @override
  String get expensesFilterActiveLabel => 'Active filters:';

  @override
  String get expensesFilterAll => 'All';

  @override
  String get expensesFilterAllCategories => 'All categories';

  @override
  String get expensesFilterApplyAction => 'Apply filters';

  @override
  String get expensesFilterButtonTooltip => 'Filter expenses';

  @override
  String get expensesFilterEnded => 'Ended';

  @override
  String get expensesFilterNoSecondaryTags => 'No secondary tags created';

  @override
  String get expensesFilterPaused => 'Paused';

  @override
  String get expensesFilterPrimarySectionTitle => 'Primary Categories';

  @override
  String get expensesFilterReset => 'Reset';

  @override
  String get expensesFilterSecondarySectionTitle => 'Secondary tags';

  @override
  String get expensesFilterSheetTitle => 'Filters';

  @override
  String expensesFilterStatusPrefix(String status) {
    return 'Status: $status';
  }

  @override
  String get expensesFilterStatusSectionTitle => 'Status';

  @override
  String get expensesHeaderEndedMonthlyTotal => 'Ended monthly total';

  @override
  String get expensesHeaderMonthlyTotal => 'Active monthly total';

  @override
  String get expensesHeaderPausedMonthlyTotal => 'Paused monthly total';

  @override
  String expensesInstallmentProgress(int current, int total) {
    return 'Installment $current of $total';
  }

  @override
  String get expensesNewAction => 'New expense';

  @override
  String get expensesNoResultsSubtitle =>
      'No expenses match the current filter or search criteria.';

  @override
  String get expensesNoResultsTitle => 'No matching expenses';

  @override
  String get expensesSearchClearTooltip => 'Clear search';

  @override
  String get expensesSearchPlaceholder => 'Search by title or notes...';

  @override
  String get expensesSortAmountAsc => 'Lowest amount';

  @override
  String get expensesSortAmountDesc => 'Highest amount';

  @override
  String get expensesSortNextDueDate => 'Next due date';

  @override
  String expensesSortPrefix(String order) {
    return 'Sort: $order';
  }

  @override
  String get expensesSortSectionTitle => 'Sort by';

  @override
  String get expensesSortTitleAsc => 'Name (A-Z)';

  @override
  String get failureCategoryCannotBeHidden =>
      'Cannot disable category: active expenses are linked to it.';

  @override
  String failureCategoryCannotBeHiddenWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cannot disable category: $count active expenses are linked to it.',
      one: 'Cannot disable category: 1 active expense is linked to it.',
    );
    return '$_temp0';
  }

  @override
  String get failureCategoryInUse =>
      'Cannot delete category: it is associated with one or more expenses.';

  @override
  String failureCategoryInUseWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cannot delete category: it is associated with $count expenses.',
      one: 'Cannot delete category: it is associated with 1 expense.',
    );
    return '$_temp0';
  }

  @override
  String failureCategoryNameAlreadyExists(String name) {
    return 'A category named \"$name\" already exists.';
  }

  @override
  String failureCurrencyMismatch(String expectedCode, String actualCode) {
    return 'Currency mismatch: expected $expectedCode, but got $actualCode.';
  }

  @override
  String failureEmptyField(String fieldName) {
    return 'The field \"$fieldName\" cannot be empty.';
  }

  @override
  String failureEntityNotFound(String entityType, String id) {
    return '$entityType with ID \"$id\" was not found.';
  }

  @override
  String get failureInvalidDateRange => 'The end date cannot be earlier than the start date.';

  @override
  String failureInvalidDayOfMonth(int day) {
    return 'Invalid day of month: $day. It must be between 1 and 31.';
  }

  @override
  String failureInvalidInterval(int interval) {
    return 'Invalid recurrence interval: every $interval months. The interval must be at least 2 months.';
  }

  @override
  String failureInvalidMonth(int month) {
    return 'Invalid month: $month. It must be between 1 and 12.';
  }

  @override
  String failureInvalidWeekday(int weekday) {
    return 'Invalid weekday: $weekday. It must be between 1 and 7.';
  }

  @override
  String get failureNegativeAmount => 'Amount cannot be negative.';

  @override
  String failureStorage(String operation, String reason) {
    return 'Storage error during \"$operation\": $reason.';
  }

  @override
  String get failureSystemCategoryImmutable =>
      'System pillar categories cannot be modified or deleted.';

  @override
  String failureUnexpected(String message) {
    return 'An unexpected error occurred: $message.';
  }

  @override
  String get homeOpenShowcaseButton => 'Explore Design System';

  @override
  String get homeWidgetAddExpenseTooltip => 'Add expense';

  @override
  String get homeWidgetBudgetLabel => 'Monthly income';

  @override
  String get homeWidgetEmptyBudget => 'No income configured';

  @override
  String get homeWidgetEmptyExpenses => 'No active expenses';

  @override
  String get homeWidgetExpensesLabel => 'Monthly expenses';

  @override
  String get homeWidgetExpensesPrefix => 'Expenses';

  @override
  String get homeWidgetModeAccrualLabel => 'Amortized';

  @override
  String get homeWidgetModeAccrualShort => 'Avg';

  @override
  String get homeWidgetModeCashFlowLabel => 'Monthly cash';

  @override
  String get homeWidgetModeCashFlowShort => 'Cash';

  @override
  String get homeWidgetNextDueLabel => 'Next due';

  @override
  String get homeWidgetNoUpcomingExpense => 'No upcoming expense';

  @override
  String get homeWidgetRemainingLabel => 'Remaining';

  @override
  String get homeWidgetStatusNearLimit => 'Near limit';

  @override
  String get homeWidgetStatusNoBudget => 'No income';

  @override
  String get homeWidgetStatusOverBudget => 'Deficit';

  @override
  String get homeWidgetStatusUnderBudget => 'Within limit';

  @override
  String get incomeOverrideAmountHint => '0.00 €';

  @override
  String get incomeOverrideAmountLabel => 'Monthly income amount';

  @override
  String incomeOverrideBaseInfo(String amount) {
    return 'Base salary: $amount';
  }

  @override
  String get incomeOverrideNoBaseInfo => 'No base salary configured in settings';

  @override
  String get incomeOverrideNotesHint => 'e.g. 13th month salary, performance bonus';

  @override
  String get incomeOverrideNotesLabel => 'Notes (optional)';

  @override
  String get incomeOverrideResetAction => 'Reset to base salary';

  @override
  String get incomeOverrideSaveAction => 'Save for this month';

  @override
  String get incomeOverrideSheetSubtitle =>
      'Set a one-time income for this month (e.g. 13th month salary, bonus, overtime).';

  @override
  String incomeOverrideSheetTitle(String month) {
    return 'Income for $month';
  }

  @override
  String get legalDataDeletion => 'Account & Data Deletion';

  @override
  String get legalOpenLinkError =>
      'Unable to open the link. Please check your connection or default browser.';

  @override
  String get legalPrivacyPolicy => 'Privacy Policy';

  @override
  String get legalTermsOfService => 'Terms of Service';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navExpenses => 'Expenses';

  @override
  String get navSettings => 'Settings';

  @override
  String get notFoundActionButton => 'Back to Dashboard';

  @override
  String get notFoundDescription => 'The requested screen does not exist or has been moved.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get privacyConsentAnalyticsSubtitle =>
      'Measures which features are most useful, without amounts, expense titles, or advertising IDs. Automatically enables crash diagnostics as well.';

  @override
  String get privacyConsentAnalyticsTitle => 'Anonymous usage statistics';

  @override
  String get privacyConsentConfirmAction => 'Save preferences';

  @override
  String get privacyConsentCrashlyticsSubtitle =>
      'Sends anonymous technical reports on unexpected errors so we can fix bugs faster.';

  @override
  String get privacyConsentCrashlyticsTitle => 'Crash diagnostics';

  @override
  String get privacyConsentDeclineAction => 'Continue without';

  @override
  String get privacyConsentModalDescription =>
      'Your financial data stays private on your device and is never used for advertising. Freely choose whether to help improve AlNetto\'s stability and features: you can change your mind anytime in Settings.';

  @override
  String get privacyConsentModalTitle => 'Your privacy comes first';

  @override
  String get privacyConsentReadPolicyAction => 'Read Privacy Policy';

  @override
  String get proPaywallBadgeActive => 'PRO Plan Active';

  @override
  String get proPaywallBadgeComingSoon => 'Coming soon • Early access';

  @override
  String get proPaywallExploreAction => 'PRO early access';

  @override
  String get proPaywallFeatureAiImportDescription =>
      'Upload any CSV or Excel spreadsheet: AI recognizes and converts your expenses in seconds.';

  @override
  String get proPaywallFeatureAiImportTitle => 'Smart AI Import';

  @override
  String get proPaywallFeatureAiTagsDescription =>
      'Smart semantic suggestions to automatically organize and tag your expenses.';

  @override
  String get proPaywallFeatureAiTagsTitle => 'AI Tag Suggestions';

  @override
  String get proPaywallFeatureSyncDescription =>
      'Automatic, secure synchronization of your expenses across all your devices.';

  @override
  String get proPaywallFeatureSyncTitle => 'Multi-device Cloud Sync';

  @override
  String proPaywallGoogleFreeNotice(String email) {
    return 'We will notify you at $email. No cost or commitment.';
  }

  @override
  String get proPaywallGuestNotice =>
      'Requires signing in with Google to save your email. No cost or active subscription.';

  @override
  String get proPaywallJoinCta => 'Notify me at PRO launch';

  @override
  String get proPaywallJoinError =>
      'Unable to complete waitlist registration right now. Please try again shortly.';

  @override
  String get proPaywallJoinLoading => 'Joining waitlist...';

  @override
  String get proPaywallLeaveAction => 'Leave waitlist';

  @override
  String get proPaywallLeaveError => 'Could not leave the waitlist right now. Please try again.';

  @override
  String get proPaywallLeaveLoading => 'Leaving waitlist...';

  @override
  String get proPaywallOfflineError =>
      'An Internet connection is required to join the waitlist. Please try again when online.';

  @override
  String get proPaywallProActiveBody =>
      'Cloud Sync, AI Smart Import, and AI tag suggestions are already unlocked on your account.';

  @override
  String get proPaywallProActiveTitle => 'PRO access already active';

  @override
  String get proPaywallSubtitleActive =>
      'Your account already has full access to all AlNetto PRO features.';

  @override
  String get proPaywallSubtitleComingSoon =>
      'We are finalizing the advanced features. Join the waitlist for free to be notified as soon as it launches.';

  @override
  String get proPaywallTitle => 'AlNetto PRO';

  @override
  String proPaywallWaitlistJoinedBody(String email) {
    return 'We\'ll notify you at $email as soon as AlNetto PRO becomes available.';
  }

  @override
  String get proPaywallWaitlistJoinedSnackbar =>
      'You\'re on the list! We\'ll notify you when AlNetto PRO launches.';

  @override
  String get proPaywallWaitlistJoinedTitle => 'You\'re on the waitlist';

  @override
  String get proPaywallWaitlistLeftSnackbar => 'You have left the PRO waitlist.';

  @override
  String get profileAppInfo => 'About the app';

  @override
  String profileAppVersion(String version) {
    return 'Version $version';
  }

  @override
  String get profileDeleteAccount => 'Delete Account & Data';

  @override
  String get profileDeleteAccountError =>
      'Unable to complete account deletion. Please try again later.';

  @override
  String get profileDeleteAccountNetworkError =>
      'An Internet connection is required to delete your account and Cloud data. Please try again when online.';

  @override
  String get profileDeleteAccountSuccessSnackbar => 'Account and data permanently deleted.';

  @override
  String get profileDeleteDialogConfirm => 'Delete everything permanently';

  @override
  String get profileDeleteDialogDescription =>
      'This action cannot be undone. All expenses, categories, and settings will be permanently erased from this device and the Cloud.';

  @override
  String get profileDeleteDialogTitle => 'Delete account and all data?';

  @override
  String get profileDisableSyncConfirmAction => 'Disable sync';

  @override
  String get profileDisableSyncDialogMessage =>
      'Your local data stays intact and existing Cloud backups will not be deleted. New edits will remain stored only on this device until you re-enable sync.';

  @override
  String get profileDisableSyncDialogTitle => 'Disable Cloud Sync?';

  @override
  String get profileDisableSyncOfflinePendingWarning =>
      'Warning: there are pending local changes that will not be uploaded until you re-enable Cloud Sync.';

  @override
  String get profileGoogleBadge => 'Google Account';

  @override
  String get profileGuestBadge => 'Local Guest';

  @override
  String get profileGuestName => 'Guest';

  @override
  String get profileLinkGoogle => 'Link Google Account';

  @override
  String profileLocalExpensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count local expenses',
      one: '1 local expense',
    );
    return '$_temp0';
  }

  @override
  String get profileLocalStorageSubtitle => 'Data stored locally on this device';

  @override
  String get profileProTitle => 'AlNetto PRO';

  @override
  String get profileRateApp => 'Rate on Google Play';

  @override
  String get profileResetLocalData => 'Reset local data';

  @override
  String get profileResetLocalDataAction => 'Reset data';

  @override
  String get profileResetLocalDataDialogMessage =>
      'All recorded expenses, income data, and custom categories will be permanently removed from this device. This action cannot be undone.';

  @override
  String get profileResetLocalDataDialogTitle => 'Reset all local data?';

  @override
  String get profileResetLocalDataSubtitle =>
      'Wipe all expenses and financial data stored on this device';

  @override
  String get profileResetLocalDataSuccessSnackbar => 'All local data has been reset.';

  @override
  String get profileSectionAccount => 'ACCOUNT MANAGEMENT';

  @override
  String get profileSectionDataAndFeatures => 'DATA & FEATURES';

  @override
  String get profileSectionLegal => 'LEGAL INFORMATION';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileSignOutClearLocalOptionSubtitle =>
      'Recommended on shared devices or before signing in with a different Google account.';

  @override
  String get profileSignOutClearLocalOptionTitle => 'Also remove local data from this device';

  @override
  String get profileSignOutDialogConfirm => 'Unlink';

  @override
  String get profileSignOutDialogDescription =>
      'Your local data will remain safe on this device. Cloud sync will be paused until you sign in again.';

  @override
  String get profileSignOutDialogTitle => 'Unlink Google account?';

  @override
  String get profileSignOutModel1Summary =>
      'You will switch back to local Guest mode: expenses, base income, and preferences remain safely stored on this device. Any Cloud backup remains intact on your Google account.';

  @override
  String get profileSignOutOfflinePendingWarning =>
      'Warning: you have local changes not yet uploaded to the Cloud. They will remain on this device, but won\'t appear on other devices until you reconnect.';

  @override
  String get profileSignOutSubtitle => 'Unlink Google profile from this device';

  @override
  String get profileSignOutSuccessSnackbar => 'Google account unlinked. Local Guest mode active.';

  @override
  String profileSyncActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sync active • $count expenses saved',
      one: 'Sync active • 1 expense saved',
    );
    return '$_temp0';
  }

  @override
  String profileSyncDisabledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sync disabled • $count local expenses',
      one: 'Sync disabled • 1 local expense',
    );
    return '$_temp0';
  }

  @override
  String get profileSyncDisabledSnackbar => 'Cloud sync disabled. Local data remains safe.';

  @override
  String get profileSyncEnabledSnackbar => 'Cloud sync enabled';

  @override
  String get profileSyncError => 'Sync failed';

  @override
  String get profileSyncErrorSubtitle => 'Tap to retry';

  @override
  String get profileSyncInProgress => 'Sync in progress...';

  @override
  String get profileSyncOfflinePending => 'Offline • Changes saved locally';

  @override
  String get profileSyncOfflinePendingSubtitle => 'Changes saved locally';

  @override
  String get profileSyncRequiresGoogleAndPro =>
      'Cloud sync requires a Google account and AlNetto PRO.';

  @override
  String get profileSyncRequiresPro =>
      'Multi-device Cloud sync is a feature reserved for AlNetto PRO.';

  @override
  String get profileSyncStatusActive => 'Sync active';

  @override
  String get profileSyncStatusDisabled => 'Sync disabled';

  @override
  String get profileSyncStatusError => 'Sync error';

  @override
  String get profileSyncStatusOffline => 'Offline';

  @override
  String get profileSyncToggle => 'Cloud Sync';

  @override
  String get profileSyncToggleSubtitle =>
      'Safely back up your expenses to Google Cloud with zero risk of data loss';

  @override
  String profileSyncedExpensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses synced',
      one: '1 expense synced',
    );
    return '$_temp0';
  }

  @override
  String get profileTierFree => 'Free Plan';

  @override
  String get profileTierPro => 'PRO Plan Active';

  @override
  String get profileTitle => 'Profile & Settings';

  @override
  String get profileTopBarAvatarTooltip => 'Open profile & settings';

  @override
  String get profileTopBarErrorTooltip => 'Error during cloud sync';

  @override
  String get profileTopBarOfflinePendingTooltip => 'Device offline: changes saved locally';

  @override
  String get profileTopBarSyncTooltip => 'Cloud sync status';

  @override
  String get profileTopBarSyncingTooltip => 'Synchronizing with cloud...';

  @override
  String get profileTopBarThemeTooltip => 'Toggle theme (Light/Dark)';

  @override
  String get quickUpdateBillAmountLabel => 'Actual bill amount';

  @override
  String get quickUpdateBillDateLabel => 'Billing or debit date';

  @override
  String get quickUpdateBillSaveAction => 'Save bill';

  @override
  String get quickUpdateBillSavedToast => 'Bill recorded successfully';

  @override
  String get quickUpdateBillSubtitle =>
      'Enter the actual bill amount to update cashflow for the corresponding month.';

  @override
  String get quickUpdateBillTitle => 'Record received bill';

  @override
  String reminderNotificationBody(int daysBefore, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      daysBefore,
      locale: localeName,
      other: 'Payment of $amount is due in $daysBefore days.',
      one: 'Payment of $amount is due tomorrow.',
      zero: 'Payment of $amount is due today.',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationChannelDescription =>
      'Notifications reminding you of upcoming recurring subscriptions and payments.';

  @override
  String get reminderNotificationChannelName => 'AlNetto Expense Reminders';

  @override
  String reminderNotificationTitle(String expenseTitle) {
    return 'Upcoming due date: $expenseTitle';
  }

  @override
  String get settingsAccountGoogleSyncTooltip =>
      'Cloud synchronization will be available in upcoming updates.';

  @override
  String get settingsAccountGuestSubtitle => 'Your data is saved exclusively on this device.';

  @override
  String get settingsAccountGuestTitle => 'Guest Access';

  @override
  String get settingsAccountSignOutAction => 'Sign out';

  @override
  String get settingsAccountSignOutConfirmMessage =>
      'Your local data will remain saved on this device. You can sign in again at any time.';

  @override
  String get settingsAccountSignOutConfirmTitle => 'Confirm sign out';

  @override
  String get settingsBaseSalaryDialogMessage =>
      'Enter your net monthly baseline salary to automatically compute your safe spending capacity.';

  @override
  String get settingsBaseSalaryDialogTitle => 'Edit Base Salary';

  @override
  String get settingsBaseSalarySubtitle => 'Benchmark amount for \'Safe to Spend\' calculation';

  @override
  String get settingsBaseSalaryTitle => 'Base Monthly Salary';

  @override
  String settingsCategoriesSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories configured',
      one: '1 category configured',
    );
    return '$_temp0';
  }

  @override
  String get settingsCategoriesTile => 'Manage categories';

  @override
  String get settingsDashboardWindowSubtitle =>
      'Choose how many days ahead to display on the Dashboard';

  @override
  String get settingsDashboardWindowTitle => 'Upcoming bills window';

  @override
  String get settingsExportCopyAction => 'Copy to clipboard';

  @override
  String get settingsExportDialogMessage =>
      'Copy the text below or save it in a safe place to preserve your offline backup.';

  @override
  String get settingsExportDialogTitle => 'Exported JSON Backup';

  @override
  String get settingsExportSubtitle => 'Save an offline copy of expenses, incomes, and categories';

  @override
  String get settingsExportSuccess => 'Backup exported and copied to clipboard!';

  @override
  String get settingsExportTile => 'Export JSON backup';

  @override
  String get settingsImportCancelAction => 'Cancel';

  @override
  String get settingsImportConfirmAction => 'Restore';

  @override
  String get settingsImportConfirmMessage =>
      'Current data will be overwritten with the data from the backup file. Do you want to proceed?';

  @override
  String get settingsImportConfirmTitle => 'Restore data?';

  @override
  String get settingsImportDialogPlaceholder => 'Paste JSON content here...';

  @override
  String get settingsImportDialogTitle => 'Restore from JSON backup';

  @override
  String settingsImportError(String message) {
    return 'Invalid or corrupted backup file: $message';
  }

  @override
  String get settingsImportSubtitle => 'Import your data from a previous backup file';

  @override
  String settingsImportSuccess(int categories, int expenses) {
    String _temp0 = intl.Intl.pluralLogic(
      categories,
      locale: localeName,
      other: '$categories categories',
      one: '1 category',
    );
    String _temp1 = intl.Intl.pluralLogic(
      expenses,
      locale: localeName,
      other: '$expenses expenses',
      one: '1 expense',
    );
    return 'Data successfully restored: $_temp0, $_temp1.';
  }

  @override
  String get settingsImportTile => 'Restore from JSON backup';

  @override
  String get settingsIncomeConfigureAction => 'Set base income';

  @override
  String settingsIncomeConfigured(String amount) {
    return 'Base income: $amount/month';
  }

  @override
  String get settingsIncomeEditAction => 'Edit';

  @override
  String get settingsIncomeEditorAmountLabel => 'Net monthly income';

  @override
  String get settingsIncomeEditorCancelAction => 'Cancel';

  @override
  String get settingsIncomeEditorDialogDescription =>
      'Define your net monthly income to automatically calculate your Safe to Spend margin.';

  @override
  String get settingsIncomeEditorDialogTitle => 'Set base income';

  @override
  String get settingsIncomeEditorInvalidAmount => 'Enter a valid amount greater than zero.';

  @override
  String get settingsIncomeEditorSaveAction => 'Save';

  @override
  String get settingsIncomeNotConfigured => 'No base income configured';

  @override
  String get settingsIncomeRemoveAction => 'Remove';

  @override
  String get settingsIncomeRemoveConfirmAction => 'Remove';

  @override
  String get settingsIncomeRemoveConfirmMessage =>
      'Removing base income means your Safe to Spend margin will no longer be calculated automatically.';

  @override
  String get settingsIncomeRemoveConfirmTitle => 'Remove base income?';

  @override
  String get settingsNotificationsDays0 => 'Same day';

  @override
  String get settingsNotificationsDays1 => '1d before';

  @override
  String get settingsNotificationsDays2 => '2d before';

  @override
  String get settingsNotificationsDays3 => '3d before';

  @override
  String get settingsNotificationsDays7 => '7d before';

  @override
  String get settingsNotificationsLeadTimeLabel => 'When to notify';

  @override
  String get settingsNotificationsPermissionDeniedSnackbar =>
      'Notification permission not granted in system settings';

  @override
  String get settingsNotificationsSubtitle =>
      'Receive a notification before a recurring payment is due';

  @override
  String get settingsNotificationsTimeLabel => 'Reminder time';

  @override
  String get settingsNotificationsTitle => 'Upcoming payment reminders';

  @override
  String get settingsPrivacySubtitle => 'No financial data or advertising ID is ever collected.';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsSectionAccount => 'Account & Session';

  @override
  String get settingsSectionCategories => 'Categories';

  @override
  String get settingsSectionData => 'Data & backup';

  @override
  String get settingsSectionGeneral => 'Appearance';

  @override
  String get settingsSectionIncome => 'Base income';

  @override
  String get settingsSectionNotifications => 'Notifications & Reminders';

  @override
  String get settingsSectionPrivacy => 'Privacy & diagnostics';

  @override
  String get settingsThemeModeDark => 'Dark';

  @override
  String get settingsThemeModeLabel => 'App theme';

  @override
  String get settingsThemeModeLight => 'Light';

  @override
  String get settingsThemeModeSystem => 'System';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get storeBadgeBudgets => 'Charts & Analytics';

  @override
  String get storeBadgeHomeWidget => 'Home Widget & Excel';

  @override
  String get storeBadgeNetBalance => 'Real Net Calculation';

  @override
  String get storeBadgePrivacy => 'Offline Privacy & Local Backup';

  @override
  String get storeBadgeRecurring => 'Recurring Expenses & Loans';

  @override
  String get storeBadgeReminders => 'Due Date Reminders';

  @override
  String get storeFeatureBannerClaim => 'Your real disposable balance, net of fixed expenses.';

  @override
  String get storeFeatureBannerTagline => 'Protect your fixed costs.\nEnjoy your salary.';

  @override
  String get storeFeatureBannerTitle => 'AlNetto';

  @override
  String get storeSlide1Headline => 'Your income, net of fixed expenses';

  @override
  String get storeSlide1Subtitle =>
      'Discover what you can freely spend with complete peace of mind.';

  @override
  String get storeSlide1Tag => 'SAFE TO SPEND';

  @override
  String get storeSlide2Headline => 'Bills, rent, and subscriptions organized';

  @override
  String get storeSlide2Subtitle => 'Instant clarity on where your money goes every month.';

  @override
  String get storeSlide2Tag => 'CLEAR CATEGORIES';

  @override
  String get storeSlide3Headline => 'Anticipate annual expenses before they hit';

  @override
  String get storeSlide3Subtitle => 'Plan real monthly cashflow and avoid sudden spending spikes.';

  @override
  String get storeSlide3Tag => 'CASHFLOW FORECAST';

  @override
  String get storeSlide4Headline => 'No renewal will ever catch you by surprise';

  @override
  String get storeSlide4Subtitle => 'Timely alerts before each charge to confirm or cancel.';

  @override
  String get storeSlide4Tag => 'DUE DATE ALERTS';

  @override
  String get storeSlide5Headline => 'Your net balance always at a glance';

  @override
  String get storeSlide5Subtitle => 'Check your balance right from your Android home screen.';

  @override
  String get storeSlide5Tag => 'HOME SCREEN WIDGET';

  @override
  String get welcomeFeature1Category => 'SAFE TO SPEND';

  @override
  String get welcomeFeature1Description =>
      'Subtract fixed costs from your paycheck and instantly calculate your guilt-free spending money.';

  @override
  String get welcomeFeature1Title => 'Know What You Can Spend';

  @override
  String get welcomeFeature2Category => 'ZERO RECEIPTS';

  @override
  String get welcomeFeature2Description =>
      'Forget logging receipts and daily coffees. Focus solely on what truly impacts your finances: subscriptions, bills, and loans.';

  @override
  String get welcomeFeature2Title => 'No Daily Receipt Logging';

  @override
  String get welcomeFeature3Category => 'DUAL PERSPECTIVE';

  @override
  String get welcomeFeature3Description =>
      'Amortize annual bills for steady monthly budgeting, or inspect exact calendar debits to safeguard liquidity.';

  @override
  String get welcomeFeature3Title => 'Accrual vs Real Cashflow';

  @override
  String get welcomeFeature4Category => 'CONTRACT LIFECYCLE';

  @override
  String get welcomeFeature4Description =>
      'Timely alerts before charges, seasonal pauses without erasing past history, and clean cancellations.';

  @override
  String get welcomeFeature4Title => 'Renewals, Pauses & Cancellations';

  @override
  String get welcomeFeature5Category => 'COMPLETE PRIVACY';

  @override
  String get welcomeFeature5Description =>
      'Your financial records stay secure on your device. Local backup and export in JSON, CSV, and Excel.';

  @override
  String get welcomeFeature5Title => '100% Local & Offline-First';

  @override
  String get welcomeGoogleSignInAction => 'Continue with Google';

  @override
  String get welcomeGuestAction => 'Continue as Guest';

  @override
  String get welcomeHeroSubtitle => 'Zero receipts.\nProtect your fixed costs, enjoy what\'s left.';

  @override
  String get welcomeHeroTitle => 'Safe to Spend';

  @override
  String get welcomeKeyFeaturesTitle => 'Key Features';

  @override
  String get welcomeLegalNotice => 'By continuing, you agree to our';

  @override
  String get welcomeNextSlideTooltip => 'Next slide';

  @override
  String get welcomeOrDivider => 'or';

  @override
  String get welcomePrevSlideTooltip => 'Previous slide';

  @override
  String get welcomePrivacyPolicy => 'Privacy Policy';

  @override
  String get welcomeSecurityBadge => '100% on-device private storage';

  @override
  String welcomeSlideIndicatorA11y(int index) {
    return 'Go to slide $index';
  }

  @override
  String get welcomeTermsOfService => 'Terms of Service';
}
