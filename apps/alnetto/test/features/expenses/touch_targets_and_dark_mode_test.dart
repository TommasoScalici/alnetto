import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_display_mode_toggle.dart';
import 'package:alnetto/features/expenses/presentation/widgets/cadence_day_strip.dart';
import 'package:alnetto/features/expenses/presentation/widgets/day_of_month_strip.dart';
import 'package:alnetto/features/expenses/presentation/widgets/hero_amount_field.dart';
import 'package:alnetto/features/expenses/presentation/widgets/weekday_and_yearly_strips.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrapWithTheme(ThemeData theme, Widget child) {
  return MaterialApp(
    locale: const Locale('it'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: theme,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('Batch 11 Touch Targets (>= 48dp) & Dark Mode Tonal Surfaces', () {
    testWidgets('DashboardDisplayModeToggle meets >= 48dp height', (tester) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          AppTheme.light,
          DashboardDisplayModeToggle(mode: DashboardDisplayMode.accrual, onModeChanged: (_) {}),
        ),
      );
      await tester.pumpAndSettle();

      final size = tester.getSize(find.byType(SegmentedButton<DashboardDisplayMode>));
      expect(size.height, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
    });

    testWidgets('CadenceDayStrip segmented controls meet >= 48dp height', (tester) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          AppTheme.light,
          CadenceDayStrip(
            recurrence: Monthly(15),
            onRecurrenceChanged: (_) {},
            onDebitDayChanged: (_) {},
            onWeeklyDayChanged: (_) {},
            onYearlyMonthAndDayChanged: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final segmentedButtons = find.byType(SegmentedButton<CadenceMode>);
      expect(segmentedButtons, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        final size = tester.getSize(segmentedButtons.at(i));
        expect(size.height, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
      }
    });

    testWidgets('DayOfMonthStrip and WeekdayStrip buttons meet >= 48x48dp touch target', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          AppTheme.light,
          Column(
            children: [
              DayOfMonthStrip(selectedDay: 1, onDaySelected: (_) {}),
              WeekdayStrip(selectedWeekday: 1, onWeekdaySelected: (_) {}),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dayInkWell = find.descendant(
        of: find.byKey(const Key('day_button_15')),
        matching: find.byType(InkWell),
      );
      final daySize = tester.getSize(dayInkWell);
      expect(daySize.width, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
      expect(daySize.height, greaterThanOrEqualTo(AppSpacing.minTouchTarget));

      final weekdayInkWells = find.descendant(
        of: find.byType(WeekdayStrip),
        matching: find.byType(InkWell),
      );
      expect(weekdayInkWells, findsNWidgets(7));
      final weekdaySize = tester.getSize(weekdayInkWells.first);
      expect(weekdaySize.width, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
      expect(weekdaySize.height, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
    });

    testWidgets('DayOfMonthStrip and HeroAmountField avoid surfaceContainerLowest in Dark mode', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrapWithTheme(
          AppTheme.dark,
          Column(
            children: [
              DayOfMonthStrip(selectedDay: 1, onDaySelected: (_) {}),
              HeroAmountField(controller: controller, onChanged: (_) {}, onPresetSelected: (_) {}),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final unselectedDayContainer = tester.widget<Container>(
        find.descendant(
          of: find.byKey(const Key('day_button_2')),
          matching: find.byWidgetPredicate((w) => w is Container && w.decoration is BoxDecoration),
        ),
      );
      final dayDecoration = unselectedDayContainer.decoration! as BoxDecoration;
      expect(dayDecoration.color, equals(AppTheme.dark.colorScheme.surfaceContainer));
      expect(dayDecoration.color, isNot(equals(AppTheme.dark.colorScheme.surfaceContainerLowest)));

      final chip = tester.widget<ActionChip>(find.byType(ActionChip).first);
      expect(chip.backgroundColor, equals(AppTheme.dark.colorScheme.surfaceContainer));
      expect(chip.backgroundColor, isNot(equals(AppTheme.dark.colorScheme.surfaceContainerLowest)));
    });
  });
}
