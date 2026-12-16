import 'package:alnetto/features/analytics/application/analytics_controller.dart';
import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto/features/analytics/presentation/previews/analytics_previews.dart';
import 'package:alnetto/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:alnetto/features/analytics/presentation/widgets/analytics_cashflow_chart_card.dart';
import 'package:alnetto/features/analytics/presentation/widgets/analytics_donut_chart_card.dart';
import 'package:alnetto/features/analytics/presentation/widgets/analytics_overview_card.dart';
import 'package:alnetto/features/analytics/presentation/widgets/category_breakdown_tile.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

class _FakeAnalyticsController extends AnalyticsController {
  _FakeAnalyticsController(
    this._stream, {
    this.onModeChanged,
    this.onCategorySelected,
    this.onMonthSelected,
  });

  final Stream<AnalyticsState> _stream;
  final ValueChanged<AnalyticsBreakdownMode>? onModeChanged;
  final ValueChanged<CategoryId?>? onCategorySelected;
  final ValueChanged<int>? onMonthSelected;

  @override
  Stream<AnalyticsState> build() => _stream;

  @override
  void setMode(AnalyticsBreakdownMode mode) {
    onModeChanged?.call(mode);
  }

  @override
  void selectCategory(CategoryId? categoryId) {
    onCategorySelected?.call(categoryId);
  }

  @override
  void selectMonth(int index) {
    onMonthSelected?.call(index);
  }
}

void main() {
  group('AnalyticsScreen Widget Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    const shareHousing = CategoryShare(
      category: kFixtureCategoryHousing,
      monthlyAmount: Money.fromCents(85000),
      percentage: 0.85,
      expenseCount: 1,
    );
    const shareSubscriptions = CategoryShare(
      category: kFixtureCategorySubscriptions,
      monthlyAmount: Money.fromCents(15000),
      percentage: 0.15,
      expenseCount: 2,
    );

    final samplePoint = MonthlyCashflowPoint(
      year: 2026,
      month: 6,
      actualOutflow: const Money.fromCents(100000),
      normalizedBaseline: const Money.fromCents(100000),
      previousMonthOutflow: const Money.fromCents(100000),
    );

    final populatedState = AnalyticsState(
      totalMonthly: const Money.fromCents(100000),
      totalYearly: const Money.fromCents(1200000),
      primaryCategoryBreakdown: const [shareHousing, shareSubscriptions],
      tagExposureBreakdown: const [shareHousing, shareSubscriptions],
      mode: AnalyticsBreakdownMode.primaryOnly,
      now: kFixtureReferenceDate,
      cashflowProjection: [samplePoint],
    );

    final emptyState = AnalyticsState(
      totalMonthly: const Money.fromCents(0),
      totalYearly: const Money.fromCents(0),
      primaryCategoryBreakdown: const [],
      tagExposureBreakdown: const [],
      mode: AnalyticsBreakdownMode.primaryOnly,
      now: kFixtureReferenceDate,
    );

    setUp(() {
      fakeClock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: fakeClock);
    });

    tearDown(() async {
      await store.close();
    });

    testWidgets('renders empty state when there are no expenses', (tester) async {
      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [
          analyticsControllerProvider.overrideWith(
            () => _FakeAnalyticsController(Stream.value(emptyState)),
          ),
        ],
        child: const AnalyticsScreen(),
      );

      expect(find.text('Nessun dato analitico'), findsOneWidget);
      expect(find.text('Aggiungi spesa'), findsOneWidget);
      expect(find.byType(AnalyticsOverviewCard), findsNothing);
    });

    testWidgets('renders populated overview, donut, cashflow, and category tiles', (tester) async {
      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [
          analyticsControllerProvider.overrideWith(
            () => _FakeAnalyticsController(Stream.value(populatedState)),
          ),
        ],
        child: const AnalyticsScreen(),
      );

      expect(find.byType(AnalyticsOverviewCard), findsOneWidget);
      expect(find.byType(AnalyticsDonutChartCard), findsOneWidget);
      expect(find.byType(AnalyticsCashflowChartCard), findsOneWidget);
      expect(find.byType(CategoryBreakdownTile), findsNWidgets(2));
      expect(find.text('Housing'), findsAtLeastNWidgets(1));
      expect(find.text('Abbonamenti'), findsAtLeastNWidgets(1));
      expect(find.text('Ripartizione per categoria'), findsOneWidget);
    });

    testWidgets('triggers selectCategory on category breakdown tile tap', (tester) async {
      CategoryId? selectedCat;

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [
          analyticsControllerProvider.overrideWith(
            () => _FakeAnalyticsController(
              Stream.value(populatedState),
              onCategorySelected: (cat) => selectedCat = cat,
            ),
          ),
        ],
        child: const AnalyticsScreen(),
      );

      final tileFinder = find.byType(CategoryBreakdownTile).first;
      await tester.ensureVisible(tileFinder);
      await tester.pumpAndSettle();

      await tester.tap(tileFinder);
      await tester.pumpAndSettle();

      expect(selectedCat, equals(kFixtureCategoryHousing.id));
    });

    testWidgets('triggers selectMonth on cashflow chart bar tap', (tester) async {
      int? selectedMonth;

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [
          analyticsControllerProvider.overrideWith(
            () => _FakeAnalyticsController(
              Stream.value(populatedState),
              onMonthSelected: (idx) => selectedMonth = idx,
            ),
          ),
        ],
        child: const AnalyticsScreen(),
      );

      final cashflowCard = find.byType(AnalyticsCashflowChartCard);
      expect(cashflowCard, findsOneWidget);
      await tester.ensureVisible(cashflowCard);
      await tester.pumpAndSettle();

      final barInkWell = find.descendant(of: cashflowCard, matching: find.byType(InkWell));
      await tester.tap(barInkWell.first);
      await tester.pumpAndSettle();

      expect(selectedMonth, equals(0));
    });

    testWidgets('toggles breakdown mode between primaryOnly and allTags', (tester) async {
      AnalyticsBreakdownMode? toggledMode;

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [
          analyticsControllerProvider.overrideWith(
            () => _FakeAnalyticsController(
              Stream.value(populatedState),
              onModeChanged: (mode) => toggledMode = mode,
            ),
          ),
        ],
        child: const AnalyticsScreen(),
      );

      await tester.tap(find.text('Tutti i tag'));
      await tester.pumpAndSettle();

      expect(toggledMode, equals(AnalyticsBreakdownMode.allTags));
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [
          analyticsControllerProvider.overrideWith(
            () => _FakeAnalyticsController(Stream.value(populatedState)),
          ),
        ],
        child: const AnalyticsScreen(),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'cashflow chart is horizontally scrollable with >= 48dp bars and excludeSemantics',
      (tester) async {
        await tester.pumpAlNetto(
          store: store,
          clock: fakeClock,
          overrides: [
            analyticsControllerProvider.overrideWith(
              () => _FakeAnalyticsController(Stream.value(populatedState)),
            ),
          ],
          child: const AnalyticsScreen(),
        );

        final chartFinder = find.byType(AnalyticsCashflowChartCard);
        expect(chartFinder, findsOneWidget);

        final horizontalScrollFinder = find.descendant(
          of: chartFinder,
          matching: find.byWidgetPredicate(
            (w) => w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
          ),
        );
        expect(horizontalScrollFinder, findsOneWidget);

        final barInkWells = find.descendant(
          of: horizontalScrollFinder,
          matching: find.byType(InkWell),
        );
        final expectedBars = populatedState.cashflowProjection.length;
        expect(barInkWells, findsNWidgets(expectedBars));
        expect(tester.getSize(barInkWells.first).width, greaterThanOrEqualTo(48));

        final barSemanticsFinder = find.descendant(
          of: horizontalScrollFinder,
          matching: find.byWidgetPredicate((w) => w is Semantics && w.excludeSemantics),
        );
        expect(barSemanticsFinder, findsNWidgets(expectedBars));
      },
    );

    group('Analytics Previews Smoke Tests', () {
      for (final variant in PreviewVariant.values) {
        testWidgets('renders previewAnalyticsPopulatedPrimary in ${variant.name}', (tester) async {
          await tester.pumpWidget(
            Builder(builder: (context) => previewAnalyticsPopulatedPrimary(context, variant)),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });

        testWidgets('renders previewAnalyticsCategorySelectedAndPeak in ${variant.name}', (
          tester,
        ) async {
          await tester.pumpWidget(
            Builder(
              builder: (context) => previewAnalyticsCategorySelectedAndPeak(context, variant),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });

        testWidgets('renders previewAnalyticsPopulatedAllTags in ${variant.name}', (tester) async {
          await tester.pumpWidget(
            Builder(builder: (context) => previewAnalyticsPopulatedAllTags(context, variant)),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });

        testWidgets('renders previewAnalyticsEmpty in ${variant.name}', (tester) async {
          await tester.pumpWidget(
            Builder(builder: (context) => previewAnalyticsEmpty(context, variant)),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    });
  });
}
