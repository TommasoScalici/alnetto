import 'package:alnetto/features/expenses/application/expense_cadence_synchronizer.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/installments_stepper_slider.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('Installments Stepper & Form Bounds', () {
    test('ExpenseFormState.recalculateEndDate does not throw when totalInstallments is 0', () {
      final state = ExpenseFormState(
        expenseId: null,
        title: 'Test',
        amountText: '10',
        primaryCategoryId: SystemCategories.subscriptionsId,
        secondaryCategoryIds: const <CategoryId>{},
        recurrence: Monthly(20),
        startDate: DateTime(2026, 3),
        endDate: DateTime(2026, 3, 10),
      );

      expect(state.totalInstallments, equals(0));
      expect(
        () => state.recalculateEndDate(recurrence: Monthly(25), startDate: DateTime(2026, 3, 25)),
        returnsNormally,
      );
      expect(
        state.recalculateEndDate(recurrence: Monthly(25), startDate: DateTime(2026, 3, 25)),
        equals(DateTime(2026, 3, 10)),
      );
    });

    test('ExpenseCadenceSynchronizer.onInstallmentsChanged clamps oversized inputs', () {
      final yearlyState = ExpenseFormState(
        expenseId: null,
        title: 'Yearly',
        amountText: '100',
        primaryCategoryId: SystemCategories.subscriptionsId,
        secondaryCategoryIds: const <CategoryId>{},
        recurrence: Yearly(month: 6, dayOfMonth: 15),
        startDate: DateTime(2026, 6, 15),
        endDate: DateTime(2027, 6, 15),
      );

      final updated = ExpenseCadenceSynchronizer.onInstallmentsChanged(yearlyState, 300000);
      expect(updated.endDate?.year, equals(2026 + ExpenseCadenceSynchronizer.maxHorizonYears - 1));
    });

    testWidgets('InstallmentsStepperSlider clamps <6 installments in Years mode to 1 year', (
      tester,
    ) async {
      await tester.pumpAlNetto(
        child: Scaffold(
          body: InstallmentsStepperSlider(
            recurrence: Monthly(1),
            totalInstallments: 3,
            onInstallmentsChanged: (_) {},
          ),
        ),
      );

      await tester.tap(find.text('Anni'));
      await tester.pumpAndSettle();

      expect(find.text('0 anni'), findsNothing);
      expect(find.text('1 anno'), findsOneWidget);
    });

    testWidgets('InstallmentsStepperSlider hides Years toggle for non-Monthly recurrences', (
      tester,
    ) async {
      await tester.pumpAlNetto(
        child: Scaffold(
          body: InstallmentsStepperSlider(
            recurrence: Yearly(month: 1, dayOfMonth: 1),
            totalInstallments: 3,
            onInstallmentsChanged: (_) {},
          ),
        ),
      );

      expect(find.byWidgetPredicate((w) => w is SegmentedButton), findsNothing);
      expect(find.text('Anni'), findsNothing);
    });

    testWidgets('InstallmentsStepperSlider clamps oversized direct dialog input', (tester) async {
      int? lastValue;
      await tester.pumpAlNetto(
        child: Scaffold(
          body: InstallmentsStepperSlider(
            recurrence: Yearly(month: 1, dayOfMonth: 1),
            totalInstallments: 3,
            onInstallmentsChanged: (v) => lastValue = v,
          ),
        ),
      );

      await tester.tap(find.text('3 rate'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '9999');
      await tester.tap(find.text('Conferma'));
      await tester.pumpAndSettle();

      expect(lastValue, equals(ExpenseCadenceSynchronizer.maxHorizonYears));
    });
  });
}
