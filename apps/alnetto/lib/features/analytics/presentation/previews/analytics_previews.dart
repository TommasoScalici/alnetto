import 'package:alnetto/features/analytics/application/analytics_controller.dart';
import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Widget _buildPreviewApp({
  required BuildContext context,
  required PreviewVariant variant,
  required AnalyticsState state,
}) {
  final themeMode = variant.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;

  return UncontrolledProviderScope(
    container: ProviderContainer(
      overrides: [
        analyticsControllerProvider.overrideWith(
          () => _StaticAnalyticsController(Stream.value(state)),
        ),
      ],
    ),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: variant.textScaler, platformBrightness: variant.brightness),
        child: const AnalyticsScreen(),
      ),
    ),
  );
}

class _StaticAnalyticsController extends AnalyticsController {
  _StaticAnalyticsController(this._stream);
  final Stream<AnalyticsState> _stream;

  @override
  Stream<AnalyticsState> build() => _stream;
}

List<MonthlyCashflowPoint> _generateSampleCashflow(DateTime now) {
  final points = <MonthlyCashflowPoint>[];
  const baseline = Money.fromCents(214285);
  var prev = baseline;

  final annualInsurance = Expense.fromTrusted(
    id: const ExpenseId.fromTrusted('exp-insurance'),
    title: 'Assicurazione Auto',
    amount: const Money.fromCents(60000),
    recurrence: const Yearly.fromTrusted(month: 10, dayOfMonth: 15),
    categoryIds: const [CategoryId.fromTrusted('cat-insurance')],
    startDate: kFixtureReferenceDate,
  );

  for (var i = 0; i < 12; i++) {
    final date = CalendarUtils.addMonths(now, i);
    final isPeak = i == 3 || i == 9;
    final actual = isPeak ? const Money.fromCents(274285) : baseline;
    final drivers = isPeak ? [annualInsurance] : <Expense>[];

    points.add(
      MonthlyCashflowPoint(
        year: date.year,
        month: date.month,
        actualOutflow: actual,
        normalizedBaseline: baseline,
        previousMonthOutflow: prev,
        peakDrivers: drivers,
      ),
    );
    prev = actual;
  }
  return points;
}

/// Populated analytics screen displaying 100% mathematical partition by primary category.
@AlNettoPreview(name: 'Analytics — Primary Partition', group: 'Analytics')
Widget previewAnalyticsPopulatedPrimary(BuildContext context, PreviewVariant variant) {
  const shareHousing = CategoryShare(
    category: kFixtureCategoryHousing,
    monthlyAmount: Money.fromCents(150000),
    percentage: 0.70,
    expenseCount: 2,
  );
  const shareTransport = CategoryShare(
    category: kFixtureCategoryTransport,
    monthlyAmount: Money.fromCents(30000),
    percentage: 0.14,
    expenseCount: 1,
  );
  const shareSubscriptions = CategoryShare(
    category: kFixtureCategorySubscriptions,
    monthlyAmount: Money.fromCents(3500),
    percentage: 0.16,
    expenseCount: 2,
  );

  final state = AnalyticsState(
    totalMonthly: const Money.fromCents(214285),
    totalYearly: const Money.fromCents(2571420),
    primaryCategoryBreakdown: const [shareHousing, shareSubscriptions, shareTransport],
    tagExposureBreakdown: const [shareHousing, shareSubscriptions, shareTransport],
    mode: AnalyticsBreakdownMode.primaryOnly,
    now: kFixtureReferenceDate,
    cashflowProjection: _generateSampleCashflow(kFixtureReferenceDate),
  );

  return _buildPreviewApp(context: context, variant: variant, state: state);
}

/// Populated analytics screen with category selection and peak month highlighted.
@AlNettoPreview(name: 'Analytics — Category Selected & Peak', group: 'Analytics')
Widget previewAnalyticsCategorySelectedAndPeak(BuildContext context, PreviewVariant variant) {
  const shareHousing = CategoryShare(
    category: kFixtureCategoryHousing,
    monthlyAmount: Money.fromCents(150000),
    percentage: 0.70,
    expenseCount: 2,
  );
  const shareTransport = CategoryShare(
    category: kFixtureCategoryTransport,
    monthlyAmount: Money.fromCents(30000),
    percentage: 0.14,
    expenseCount: 1,
  );
  const shareSubscriptions = CategoryShare(
    category: kFixtureCategorySubscriptions,
    monthlyAmount: Money.fromCents(3500),
    percentage: 0.16,
    expenseCount: 2,
  );

  final state = AnalyticsState(
    totalMonthly: const Money.fromCents(214285),
    totalYearly: const Money.fromCents(2571420),
    primaryCategoryBreakdown: const [shareHousing, shareSubscriptions, shareTransport],
    tagExposureBreakdown: const [shareHousing, shareSubscriptions, shareTransport],
    mode: AnalyticsBreakdownMode.primaryOnly,
    now: kFixtureReferenceDate,
    selectedCategoryId: kFixtureCategoryHousing.id,
    selectedMonthIndex: 3,
    cashflowProjection: _generateSampleCashflow(kFixtureReferenceDate),
  );

  return _buildPreviewApp(context: context, variant: variant, state: state);
}

/// Populated analytics screen displaying cross-tag exposure.
@AlNettoPreview(name: 'Analytics — All Tags Exposure', group: 'Analytics')
Widget previewAnalyticsPopulatedAllTags(BuildContext context, PreviewVariant variant) {
  const shareHousing = CategoryShare(
    category: kFixtureCategoryHousing,
    monthlyAmount: Money.fromCents(150000),
    percentage: 0.70,
    expenseCount: 2,
  );
  const shareMortgage = CategoryShare(
    category: kFixtureCategoryMortgage,
    monthlyAmount: Money.fromCents(65000),
    percentage: 0.30,
    expenseCount: 1,
  );

  final state = AnalyticsState(
    totalMonthly: const Money.fromCents(214285),
    totalYearly: const Money.fromCents(2571420),
    primaryCategoryBreakdown: const [shareHousing],
    tagExposureBreakdown: const [shareHousing, shareMortgage],
    mode: AnalyticsBreakdownMode.allTags,
    now: kFixtureReferenceDate,
    cashflowProjection: _generateSampleCashflow(kFixtureReferenceDate),
  );

  return _buildPreviewApp(context: context, variant: variant, state: state);
}

/// Empty analytics screen when no expenses are recorded.
@AlNettoPreview(name: 'Analytics — Empty State', group: 'Analytics')
Widget previewAnalyticsEmpty(BuildContext context, PreviewVariant variant) {
  final state = AnalyticsState(
    totalMonthly: const Money.fromCents(0),
    totalYearly: const Money.fromCents(0),
    primaryCategoryBreakdown: const [],
    tagExposureBreakdown: const [],
    mode: AnalyticsBreakdownMode.primaryOnly,
    now: kFixtureReferenceDate,
  );

  return _buildPreviewApp(context: context, variant: variant, state: state);
}
