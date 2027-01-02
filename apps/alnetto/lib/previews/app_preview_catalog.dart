import 'package:alnetto/app/router/not_found_previews.dart';
import 'package:alnetto/features/analytics/presentation/previews/analytics_previews.dart';
import 'package:alnetto/features/dashboard/presentation/previews/dashboard_previews.dart';
import 'package:alnetto/features/dashboard/presentation/previews/display_mode_toggle_previews.dart';
import 'package:alnetto/features/dashboard/presentation/previews/income_override_sheet_previews.dart';
import 'package:alnetto/features/expenses/presentation/previews/expense_reminder_previews.dart';
import 'package:alnetto/features/expenses/presentation/previews/expense_sheets_previews.dart';
import 'package:alnetto/features/expenses/presentation/previews/expenses_previews.dart';
import 'package:alnetto/features/onboarding/presentation/previews/welcome_previews.dart';
import 'package:alnetto/features/profile/presentation/previews/pro_paywall_previews.dart';
import 'package:alnetto/features/profile/presentation/previews/profile_previews.dart';
import 'package:alnetto/features/settings/presentation/previews/data_transfer_previews.dart';
import 'package:alnetto/features/settings/presentation/previews/privacy_previews.dart';
import 'package:alnetto/features/settings/presentation/previews/settings_previews.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';

/// Centralized catalog of all official screen and feature previews in `apps/alnetto`.
///
/// Guaranteed to be traversed by the automated smoke test suite in CI to verify that
/// no application screen crashes, overflows, or violates accessibility in any of the 3 variants:
/// Light, Dark, and 200% Text Scale.
final List<PreviewEntry> kAppPreviewCatalog = List.unmodifiable([
  // Dashboard
  const PreviewEntry(
    name: 'Dashboard — Empty State',
    category: 'Dashboard',
    builder: previewDashboardEmpty,
  ),
  const PreviewEntry(
    name: 'Dashboard — Comfortable Margin',
    category: 'Dashboard',
    builder: previewDashboardComfortableMargin,
  ),
  const PreviewEntry(
    name: 'Dashboard — Constrained Margin',
    category: 'Dashboard',
    builder: previewDashboardConstrainedMargin,
  ),
  const PreviewEntry(
    name: 'Dashboard — Deficit',
    category: 'Dashboard',
    builder: previewDashboardDeficit,
  ),
  const PreviewEntry(
    name: 'Dashboard — Cash Flow Mode',
    category: 'Dashboard',
    builder: previewDashboardCashFlow,
  ),
  const PreviewEntry(
    name: 'Dashboard — Error Failure',
    category: 'Dashboard',
    builder: previewDashboardError,
  ),
  const PreviewEntry(
    name: 'Display Mode Toggle — Accrual',
    category: 'Dashboard',
    builder: previewDisplayModeToggleAccrual,
  ),
  const PreviewEntry(
    name: 'Display Mode Toggle — Cash Flow',
    category: 'Dashboard',
    builder: previewDisplayModeToggleCashFlow,
  ),
  const PreviewEntry(
    name: 'Income Override Sheet — New',
    category: 'Income',
    builder: previewIncomeOverrideSheetNew,
  ),
  const PreviewEntry(
    name: 'Income Override Sheet — Overridden',
    category: 'Income',
    builder: previewIncomeOverrideSheetOverridden,
  ),

  // Expenses
  const PreviewEntry(
    name: 'Expenses List — Populated',
    category: 'Expenses',
    builder: previewExpensesListPopulated,
  ),
  const PreviewEntry(
    name: 'Expenses List — Empty State',
    category: 'Expenses',
    builder: previewExpensesListEmpty,
  ),
  const PreviewEntry(
    name: 'Expenses List — Error Failure',
    category: 'Expenses',
    builder: previewExpensesListError,
  ),
  const PreviewEntry(
    name: 'Expense Detail — Ongoing Rent',
    category: 'Expenses',
    builder: previewExpenseDetailOngoing,
  ),
  const PreviewEntry(
    name: 'Expense Detail — Loan Installments',
    category: 'Expenses',
    builder: previewExpenseDetailLoan,
  ),
  const PreviewEntry(
    name: 'Expense Detail — Ended Contract',
    category: 'Expenses',
    builder: previewExpenseDetailEnded,
  ),
  const PreviewEntry(
    name: 'Expense Detail — Not Found',
    category: 'Expenses',
    builder: previewExpenseDetailNotFound,
  ),
  const PreviewEntry(
    name: 'Expense Detail — Error Failure',
    category: 'Expenses',
    builder: previewExpenseDetailError,
  ),
  const PreviewEntry(
    name: 'Expense Form — New Expense',
    category: 'Expenses',
    builder: previewExpenseFormNew,
  ),
  const PreviewEntry(
    name: 'Expense Form — Edit Expense',
    category: 'Expenses',
    builder: previewExpenseFormEdit,
  ),
  const PreviewEntry(
    name: 'Expense Form — Save Error',
    category: 'Expenses',
    builder: previewExpenseFormError,
  ),
  const PreviewEntry(
    name: 'Expense Reminder Card — Enabled',
    category: 'Expenses',
    builder: previewExpenseReminderCardEnabled,
  ),
  const PreviewEntry(
    name: 'Expense Reminder Card — Globally Disabled',
    category: 'Expenses',
    builder: previewExpenseReminderCardGloballyDisabled,
  ),
  const PreviewEntry(
    name: 'Expense Detail Reminder Card — Active',
    category: 'Expenses',
    builder: previewExpenseDetailReminderCardActive,
  ),
  const PreviewEntry(
    name: 'Expense Icon Picker Sheet',
    category: 'Expenses',
    builder: previewExpenseIconPickerSheet,
  ),
  const PreviewEntry(
    name: 'Expense Quick Actions Sheet',
    category: 'Expenses',
    builder: previewExpenseQuickActionsSheet,
  ),

  // Analytics
  const PreviewEntry(
    name: 'Analytics — Primary Partition',
    category: 'Analytics',
    builder: previewAnalyticsPopulatedPrimary,
  ),
  const PreviewEntry(
    name: 'Analytics — Category Selected & Peak',
    category: 'Analytics',
    builder: previewAnalyticsCategorySelectedAndPeak,
  ),
  const PreviewEntry(
    name: 'Analytics — All Tags Exposure',
    category: 'Analytics',
    builder: previewAnalyticsPopulatedAllTags,
  ),
  const PreviewEntry(
    name: 'Analytics — Empty State',
    category: 'Analytics',
    builder: previewAnalyticsEmpty,
  ),
  const PreviewEntry(
    name: 'Analytics — Error Failure',
    category: 'Analytics',
    builder: previewAnalyticsError,
  ),

  // Settings
  const PreviewEntry(
    name: 'Settings — Populated with Income',
    category: 'Settings',
    builder: previewSettingsPopulated,
  ),
  const PreviewEntry(
    name: 'Settings — No Income Configured',
    category: 'Settings',
    builder: previewSettingsNoBudget,
  ),
  const PreviewEntry(
    name: 'Settings — Error Failure',
    category: 'Settings',
    builder: previewSettingsError,
  ),
  const PreviewEntry(
    name: 'Categories — Populated List',
    category: 'Settings',
    builder: previewCategoriesPopulated,
  ),
  const PreviewEntry(
    name: 'Categories — Empty State',
    category: 'Settings',
    builder: previewCategoriesEmpty,
  ),
  const PreviewEntry(
    name: 'Categories — Error Failure',
    category: 'Settings',
    builder: previewCategoriesError,
  ),
  const PreviewEntry(
    name: 'Categories — Tag Preset Suggestions Card',
    category: 'Settings',
    builder: previewTagPresetSuggestionsCard,
  ),
  const PreviewEntry(
    name: 'Settings — Notifications Card (Enabled)',
    category: 'Settings',
    builder: previewSettingsNotificationsCardEnabled,
  ),
  const PreviewEntry(
    name: 'Settings — Notifications Card (Disabled)',
    category: 'Settings',
    builder: previewSettingsNotificationsCardDisabled,
  ),
  const PreviewEntry(
    name: 'Settings — Dashboard Window Card',
    category: 'Settings',
    builder: previewSettingsDashboardWindowCard,
  ),
  const PreviewEntry(
    name: 'Settings — Privacy Card',
    category: 'Settings',
    builder: previewSettingsPrivacyCard,
  ),

  // Onboarding
  const PreviewEntry(
    name: 'Welcome — Onboarding & Login',
    category: 'Onboarding',
    builder: previewWelcomeScreen,
  ),
  const PreviewEntry(
    name: 'Onboarding — Privacy Consent Screen',
    category: 'Onboarding',
    builder: previewPrivacyConsentScreen,
  ),

  // Profile & Settings
  const PreviewEntry(
    name: 'Profile — Local Guest',
    category: 'Profile',
    builder: previewProfileGuest,
  ),
  const PreviewEntry(
    name: 'Profile — Google Linked & Synced',
    category: 'Profile',
    builder: previewProfileGoogleSynced,
  ),
  const PreviewEntry(
    name: 'Profile — Offline Pending Sync',
    category: 'Profile',
    builder: previewProfileOfflinePending,
  ),
  const PreviewEntry(
    name: 'Profile — Error Failure',
    category: 'Profile',
    builder: previewProfileError,
  ),
  const PreviewEntry(
    name: 'Pro Paywall — Guest / Free',
    category: 'Profile',
    builder: previewProPaywallGuest,
  ),
  const PreviewEntry(
    name: 'Pro Paywall — Waitlist Joined',
    category: 'Profile',
    builder: previewProPaywallWaitlistJoined,
  ),
  const PreviewEntry(
    name: 'Pro Paywall — PRO Active',
    category: 'Profile',
    builder: previewProPaywallProActive,
  ),

  // Data Transfer (Export & Import)
  const PreviewEntry(
    name: 'Data Transfer — Export Sheet',
    category: 'DataTransfer',
    builder: previewDataExportBottomSheet,
  ),
  const PreviewEntry(
    name: 'Data Transfer — Import Sheet',
    category: 'DataTransfer',
    builder: previewDataImportBottomSheet,
  ),
  const PreviewEntry(
    name: 'Data Transfer — Review Sheet',
    category: 'DataTransfer',
    builder: previewImportReviewBottomSheet,
  ),
  const PreviewEntry(
    name: 'Data Transfer — Candidate Tile',
    category: 'DataTransfer',
    builder: previewImportCandidateTile,
  ),

  // Router
  const PreviewEntry(
    name: 'Router — Not Found Screen',
    category: 'Router',
    builder: previewNotFoundScreen,
  ),
]);
