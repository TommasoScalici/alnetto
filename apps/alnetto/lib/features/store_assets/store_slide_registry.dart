import 'package:alnetto/features/analytics/presentation/previews/analytics_previews.dart';
import 'package:alnetto/features/dashboard/presentation/previews/dashboard_previews.dart';
import 'package:alnetto/features/expenses/presentation/previews/expenses_previews.dart';
import 'package:alnetto/features/store_assets/domain/store_slide_spec.dart';
import 'package:alnetto/features/store_assets/presentation/widgets/store_home_widget_preview.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';

/// Centralized registry of the 5 official Google Play Store marketing slides.
abstract final class StoreSlideRegistry {
  /// Slide 1: Dashboard under budget with upcoming bill reminders.
  static final StoreSlideSpec slide1Dashboard = StoreSlideSpec(
    id: '01_dashboard_budget',
    tagSelector: (l10n) => l10n.storeSlide1Tag,
    headlineSelector: (l10n) => l10n.storeSlide1Headline,
    subtitleSelector: (l10n) => l10n.storeSlide1Subtitle,
    screenBuilder: (context, assetType) =>
        previewDashboardComfortableMargin(context, PreviewVariant.light),
  );

  /// Slide 2: Interactive Donut Chart with selected pillar category breakdown.
  static final StoreSlideSpec slide2AnalyticsDonut = StoreSlideSpec(
    id: '02_analytics_donut',
    tagSelector: (l10n) => l10n.storeSlide2Tag,
    headlineSelector: (l10n) => l10n.storeSlide2Headline,
    subtitleSelector: (l10n) => l10n.storeSlide2Subtitle,
    screenBuilder: (context, assetType) =>
        previewAnalyticsCategorySelectedAndPeak(context, PreviewVariant.light),
  );

  /// Slide 3: 12-Month cashflow timeline, baseline comparison & seasonal peaks.
  static final StoreSlideSpec slide3CashflowPeaks = StoreSlideSpec(
    id: '03_cashflow_peaks',
    tagSelector: (l10n) => l10n.storeSlide3Tag,
    headlineSelector: (l10n) => l10n.storeSlide3Headline,
    subtitleSelector: (l10n) => l10n.storeSlide3Subtitle,
    isDark: true,
    screenBuilder: (context, assetType) =>
        previewAnalyticsPopulatedPrimary(context, PreviewVariant.dark),
  );

  /// Slide 4: Detailed expense with loan installments & active notification alert.
  static final StoreSlideSpec slide4ExpensesReminders = StoreSlideSpec(
    id: '04_expenses_reminders',
    tagSelector: (l10n) => l10n.storeSlide4Tag,
    headlineSelector: (l10n) => l10n.storeSlide4Headline,
    subtitleSelector: (l10n) => l10n.storeSlide4Subtitle,
    screenBuilder: (context, assetType) => previewExpenseDetailLoan(context, PreviewVariant.light),
  );

  /// Slide 5: Android Home Screen with Jetpack Glance Widget (Wide 4x2 & Compact 2x2).
  static final StoreSlideSpec slide5HomeWidget = StoreSlideSpec(
    id: '05_home_widget',
    tagSelector: (l10n) => l10n.storeSlide5Tag,
    headlineSelector: (l10n) => l10n.storeSlide5Headline,
    subtitleSelector: (l10n) => l10n.storeSlide5Subtitle,
    isDark: true,
    screenBuilder: (context, assetType) => const StoreHomeWidgetPreview(),
  );

  /// All 5 marketing slides in exhibition order.
  static final List<StoreSlideSpec> allSlides = List.unmodifiable([
    slide1Dashboard,
    slide2AnalyticsDonut,
    slide3CashflowPeaks,
    slide4ExpensesReminders,
    slide5HomeWidget,
  ]);
}
