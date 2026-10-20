import 'package:alnetto/features/analytics/application/analytics_controller.dart';
import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto/features/analytics/presentation/previews/analytics_previews.dart';
import 'package:alnetto/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:alnetto/features/analytics/presentation/widgets/analytics_overview_card.dart';
import 'package:alnetto/features/analytics/presentation/widgets/category_breakdown_tile.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_alnetto.dart';

class _FakeAnalyticsController extends AnalyticsController {
  _FakeAnalyticsController(this._stream, {this.onModeChanged});

  final Stream<AnalyticsState> _stream;
  final ValueChanged<AnalyticsBreakdownMode>? onModeChanged;

  @override
  Stream<AnalyticsState> build() => _stream;

  @override
  void setMode(AnalyticsBreakdownMode mode) {
    onModeChanged?.call(mode);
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

    final populatedState = AnalyticsState(
      totalMonthly: const Money.fromCents(100000),
      totalYearly: const Money.fromCents(1200000),
      primaryCategoryBreakdown: const [shareHousing, shareSubscriptions],
      tagExposureBreakdown: const [shareHousing, shareSubscriptions],
      mode: AnalyticsBreakdownMode.primaryOnly,
      now: kFixtureReferenceDate,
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

    testWidgets('renders populated overview and category tiles', (tester) async {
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
      expect(find.byType(CategoryBreakdownTile), findsNWidgets(2));
      expect(find.text('Housing'), findsNWidgets(2)); // Overview top category + tile
      expect(find.text('Subscriptions'), findsOneWidget);
      expect(find.text('Ripartizione per categoria'), findsOneWidget);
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

    group('Analytics Previews Smoke Tests', () {
      for (final variant in PreviewVariant.values) {
        testWidgets('renders previewAnalyticsPopulatedPrimary in ${variant.name}', (tester) async {
          await tester.pumpWidget(
            Builder(builder: (context) => previewAnalyticsPopulatedPrimary(context, variant)),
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
