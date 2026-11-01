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
  final effectiveLocale = Localizations.maybeLocaleOf(context) ?? const Locale('it');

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
      locale: effectiveLocale,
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

List<MonthlyCashflowPoint> _generateSampleCashflow(DateTime now, {bool isIt = true}) {
  final points = <MonthlyCashflowPoint>[];
  const baseline = Money.fromCents(121600);
  var prev = baseline;

  final annualInsurance = Expense.fromTrusted(
    id: const ExpenseId.fromTrusted('exp-insurance'),
    title: isIt ? 'Assicurazione Auto' : 'Car Insurance',
    amount: const Money.fromCents(72000),
    recurrence: const Yearly.fromTrusted(month: 10, dayOfMonth: 15),
    categoryIds: const [CategoryId.fromTrusted('cat-insurance')],
    startDate: kFixtureReferenceDate,
  );

  for (var i = 0; i < 12; i++) {
    final date = CalendarUtils.addMonths(now, i);
    final isPeak = i == 9;
    final actual = isPeak ? const Money.fromCents(187600) : baseline;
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

// ============================================================================
// MANDATORY PREVIEWS FOR ANALYTICS SCREEN
// ============================================================================

const _shareLeases = CategoryShare(
  category: kFixtureCategoryLeases,
  monthlyAmount: Money.fromCents(68000),
  percentage: 0.56,
  expenseCount: 1,
);
const _shareLoans = CategoryShare(
  category: kFixtureCategoryLoans,
  monthlyAmount: Money.fromCents(22000),
  percentage: 0.18,
  expenseCount: 1,
);
const _shareUtilities = CategoryShare(
  category: kFixtureCategoryUtilities,
  monthlyAmount: Money.fromCents(17000),
  percentage: 0.14,
  expenseCount: 2,
);
const _shareSubscriptions = CategoryShare(
  category: kFixtureCategorySubscriptions,
  monthlyAmount: Money.fromCents(8600),
  percentage: 0.07,
  expenseCount: 3,
);
const _shareInsurance = CategoryShare(
  category: kFixtureCategoryInsurance,
  monthlyAmount: Money.fromCents(6000),
  percentage: 0.05,
  expenseCount: 1,
);

const List<CategoryShare> _storeBreakdown = [
  _shareLeases,
  _shareLoans,
  _shareUtilities,
  _shareSubscriptions,
  _shareInsurance,
];

/// Populated analytics screen displaying 100% mathematical partition by primary category.
@AlNettoPreview(name: 'Analytics — Primary Partition', group: 'Analytics')
Widget previewAnalyticsPopulatedPrimary(BuildContext context, PreviewVariant variant) {
  final isIt = (Localizations.maybeLocaleOf(context)?.languageCode ?? 'it') == 'it';

  final state = AnalyticsState(
    totalMonthly: const Money.fromCents(121600),
    totalYearly: const Money.fromCents(1459200),
    primaryCategoryBreakdown: _storeBreakdown,
    tagExposureBreakdown: _storeBreakdown,
    mode: AnalyticsBreakdownMode.primaryOnly,
    now: kFixtureReferenceDate,
    cashflowProjection: _generateSampleCashflow(kFixtureReferenceDate, isIt: isIt),
  );

  return _buildPreviewApp(context: context, variant: variant, state: state);
}

/// Populated analytics screen with category selection and peak month highlighted.
@AlNettoPreview(name: 'Analytics — Category Selected & Peak', group: 'Analytics')
Widget previewAnalyticsCategorySelectedAndPeak(BuildContext context, PreviewVariant variant) {
  final isIt = (Localizations.maybeLocaleOf(context)?.languageCode ?? 'it') == 'it';

  final state = AnalyticsState(
    totalMonthly: const Money.fromCents(121600),
    totalYearly: const Money.fromCents(1459200),
    primaryCategoryBreakdown: _storeBreakdown,
    tagExposureBreakdown: _storeBreakdown,
    mode: AnalyticsBreakdownMode.primaryOnly,
    now: kFixtureReferenceDate,
    selectedCategoryId: kFixtureCategoryLeases.id,
    selectedMonthIndex: 9,
    cashflowProjection: _generateSampleCashflow(kFixtureReferenceDate, isIt: isIt),
  );

  return _buildPreviewApp(context: context, variant: variant, state: state);
}

/// Populated analytics screen displaying cross-tag exposure.
@AlNettoPreview(name: 'Analytics — All Tags Exposure', group: 'Analytics')
Widget previewAnalyticsPopulatedAllTags(BuildContext context, PreviewVariant variant) {
  final isIt = (Localizations.maybeLocaleOf(context)?.languageCode ?? 'it') == 'it';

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
    cashflowProjection: _generateSampleCashflow(kFixtureReferenceDate, isIt: isIt),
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
