import 'package:alnetto/features/expenses/presentation/widgets/cadence_day_strip.dart';
import 'package:alnetto/features/expenses/presentation/widgets/contract_change_intent_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_pause_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/quick_update_bill_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/weekday_and_yearly_strips.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_export_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_bottom_sheet.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrapCompact200(Widget child, {required Size size}) {
    return ProviderScope(
      child: MediaQuery(
        data: MediaQueryData(size: size, textScaler: const TextScaler.linear(2)),
        child: MaterialApp(
          locale: const Locale('it'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light,
          home: Scaffold(body: child),
        ),
      ),
    );
  }

  group('Responsive 360dp + 200% TextScale No-Overflow Tests (U3)', () {
    testWidgets('CadenceDayStrip EveryNMonths and WeekdayStrip do not overflow', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        wrapCompact200(
          size: const Size(360, 640),
          SingleChildScrollView(
            child: Column(
              children: [
                CadenceDayStrip(
                  recurrence: EveryNMonths(intervalMonths: 2, dayOfMonth: 15),
                  onRecurrenceChanged: (_) {},
                  onDebitDayChanged: (_) {},
                  onWeeklyDayChanged: (_) {},
                  onYearlyMonthAndDayChanged: (_, _) {},
                ),
                WeekdayStrip(selectedWeekday: 1, onWeekdaySelected: (_) {}),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('Bottom sheets do not overflow on 360x480 at 200% text scale', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 480));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-var'),
        title: 'Luce',
        amount: const Money.fromCents(8500),
        recurrence: Monthly(1),
        categoryIds: [SystemCategories.utilities.id],
        startDate: DateTime(2026),
        isVariableAmount: true,
      );

      for (final sheet in [
        QuickUpdateBillSheet(expense: expense, onSave: ({required amount, required date}) async {}),
        ExpensePauseSheet(referenceDate: DateTime(2026, 6, 15)),
        const ContractChangeIntentSheet(),
        DataExportBottomSheet(onExportSelected: (_) async {}),
        const DataImportBottomSheet(),
      ]) {
        await tester.pumpWidget(wrapCompact200(sheet, size: const Size(360, 480)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });
}
