import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto/features/analytics/presentation/widgets/analytics_cashflow_chart_card.dart';
import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_upcoming_list.dart';
import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto/features/expenses/application/expenses_list_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/cadence_day_strip.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expenses_list_view.dart';
import 'package:alnetto/features/expenses/presentation/widgets/weekday_and_yearly_strips.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('Bug 16 Localization Regression Tests', () {
    testWidgets('CadenceDayStrip localizes interval months in IT and EN', (tester) async {
      final widget = CadenceDayStrip(
        recurrence: EveryNMonths(intervalMonths: 3, dayOfMonth: 15),
        onRecurrenceChanged: (_) {},
        onDebitDayChanged: (_) {},
        onWeeklyDayChanged: (_) {},
        onYearlyMonthAndDayChanged: (_, _) {},
      );

      await tester.pumpAlNetto(child: widget);
      expect(find.text('2 mesi'), findsOneWidget);
      expect(find.text('3 mesi'), findsOneWidget);
      expect(find.text('6 mesi'), findsOneWidget);

      await tester.pumpAlNetto(locale: const Locale('en'), child: widget);
      expect(find.text('2 months'), findsOneWidget);
      expect(find.text('3 months'), findsOneWidget);
      expect(find.text('6 months'), findsOneWidget);
    });

    testWidgets('WeekdayStrip localizes weekday abbreviations in IT and EN', (tester) async {
      final widget = WeekdayStrip(selectedWeekday: 1, onWeekdaySelected: (_) {});

      await tester.pumpAlNetto(child: widget);
      expect(find.text('Lun'), findsOneWidget);
      expect(find.text('Dom'), findsOneWidget);

      await tester.pumpAlNetto(locale: const Locale('en'), child: widget);
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Sun'), findsOneWidget);
    });

    testWidgets('YearlyMonthAndDayStrip localizes month abbreviations in IT and EN', (
      tester,
    ) async {
      final widget = YearlyMonthAndDayStrip(month: 1, dayOfMonth: 10, onChanged: (_, _) {});

      await tester.pumpAlNetto(child: widget);
      expect(find.text('Gen'), findsOneWidget);
      expect(find.text('Giu'), findsOneWidget);

      await tester.pumpAlNetto(locale: const Locale('en'), child: widget);
      expect(find.text('Jan'), findsOneWidget);
      expect(find.text('Jun'), findsOneWidget);
    });

    testWidgets('AnalyticsCashflowChartCard localizes peak month semantics in IT and EN', (
      tester,
    ) async {
      final peakPoint = MonthlyCashflowPoint(
        year: 2026,
        month: 3,
        actualOutflow: const Money.fromCents(25000),
        normalizedBaseline: const Money.fromCents(10000),
      );
      final state = AnalyticsState(
        totalMonthly: const Money.fromCents(10000),
        totalYearly: const Money.fromCents(120000),
        primaryCategoryBreakdown: const [],
        tagExposureBreakdown: const [],
        mode: AnalyticsBreakdownMode.primaryOnly,
        now: DateTime(2026, 3),
        cashflowProjection: [peakPoint],
      );
      final widget = SingleChildScrollView(
        child: AnalyticsCashflowChartCard(state: state, onMonthSelected: (_) {}),
      );

      await tester.pumpAlNetto(child: widget);
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.label?.contains('Mese di picco') ?? false),
        ),
        findsOneWidget,
      );

      await tester.pumpAlNetto(locale: const Locale('en'), child: widget);
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.label?.contains('Peak month') ?? false),
        ),
        findsOneWidget,
      );
    });

    testWidgets('ExpensesListView and DashboardUpcomingList pass localized paused semantics', (
      tester,
    ) async {
      final pausedExpense = kFixtureExpensePausedSpotify;
      final categoriesById = <CategoryId, Category>{for (final c in kFixtureCategories) c.id: c};
      final listState = ExpensesListState(
        allExpenses: [pausedExpense],
        filteredExpenses: [pausedExpense],
        categoriesById: categoriesById,
        filter: const ExpensesFilterState(),
        totalFilteredMonthlyEquivalent: const Money.zero(),
        now: kFixtureReferenceDate,
      );

      await tester.pumpAlNetto(
        locale: const Locale('en'),
        child: ExpensesListView(state: listState, onResetFilters: () {}),
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.label?.contains('Paused') ?? false),
        ),
        findsOneWidget,
      );

      await tester.pumpAlNetto(
        child: DashboardUpcomingList(
          upcomingExpenses: [pausedExpense],
          categoriesById: categoriesById,
          referenceDate: kFixtureReferenceDate,
        ),
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.label?.contains('In pausa') ?? false),
        ),
        findsOneWidget,
      );
    });
  });
}
