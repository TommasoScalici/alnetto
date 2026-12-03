import 'package:alnetto/app/utils/safe_date_picker_bounds.dart';
import 'package:alnetto/features/expenses/presentation/widgets/duration_plan_section.dart';
import 'package:alnetto/features/expenses/presentation/widgets/quick_update_bill_sheet.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('resolveSafeDatePickerBounds', () {
    final minDate = DateTime(2000);
    final maxDate = DateTime(2100);

    test('expands firstDate when initialDate precedes minDate', () {
      final historical = DateTime(1995, 5, 10);
      final bounds = resolveSafeDatePickerBounds(
        initialDate: historical,
        minDate: minDate,
        maxDate: maxDate,
      );

      expect(bounds.firstDate, equals(historical));
      expect(bounds.lastDate, equals(maxDate));
    });

    test('expands lastDate when initialDate exceeds maxDate', () {
      final future = DateTime(2125, 3, 20);
      final bounds = resolveSafeDatePickerBounds(
        initialDate: future,
        minDate: minDate,
        maxDate: maxDate,
      );

      expect(bounds.firstDate, equals(minDate));
      expect(bounds.lastDate, equals(future));
    });

    test('keeps configured bounds when initialDate is within range', () {
      final bounds = resolveSafeDatePickerBounds(
        initialDate: DateTime(2026, 6, 15),
        minDate: minDate,
        maxDate: maxDate,
      );

      expect(bounds.firstDate, equals(minDate));
      expect(bounds.lastDate, equals(maxDate));
    });
  });

  group('DatePicker historical date safety', () {
    testWidgets('DurationPlanSection opens DatePicker for startDate before 2000', (tester) async {
      await tester.pumpAlNetto(
        child: Scaffold(
          body: SingleChildScrollView(
            child: DurationPlanSection(
              isContinuous: false,
              startDate: DateTime(1995, 5, 10),
              totalInstallments: 12,
              yearlyEstimatedCost: null,
              totalContractAmount: null,
              onContinuousToggled: (_) {},
              onStartDateChanged: (_) {},
              onInstallmentsChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.calendar_today_rounded));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(DatePickerDialog), findsOneWidget);
    });

    testWidgets('QuickUpdateBillSheet opens DatePicker for lastBilledDate before 2020', (
      tester,
    ) async {
      final expense = Expense(
        id: const ExpenseId.fromTrusted('exp-historical-bill'),
        title: 'Water Utility',
        amount: const Money.fromCents(4200),
        recurrence: Monthly(1),
        categoryIds: const [CategoryId.fromTrusted('cat-utilities')],
        startDate: DateTime(2015),
        isVariableAmount: true,
        lastBilledDate: DateTime(2018, 6, 15),
      );

      await tester.pumpAlNetto(
        child: Scaffold(
          body: QuickUpdateBillSheet(
            expense: expense,
            onSave: ({required amount, required date}) async {},
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('quick_update_bill_date_tile')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(DatePickerDialog), findsOneWidget);
    });
  });
}
