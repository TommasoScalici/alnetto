import 'package:alnetto/features/expenses/presentation/previews/expenses_previews.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Expenses Previews Smoke Tests', () {
    for (final variant in PreviewVariant.values) {
      testWidgets('renders previewExpensesListPopulated in ${variant.name}', (tester) async {
        await tester.pumpWidget(
          Builder(builder: (context) => previewExpensesListPopulated(context, variant)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('renders previewExpensesListEmpty in ${variant.name}', (tester) async {
        await tester.pumpWidget(
          Builder(builder: (context) => previewExpensesListEmpty(context, variant)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('renders previewExpenseDetailOngoing in ${variant.name}', (tester) async {
        await tester.pumpWidget(
          Builder(builder: (context) => previewExpenseDetailOngoing(context, variant)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('renders previewExpenseDetailLoan in ${variant.name}', (tester) async {
        await tester.pumpWidget(
          Builder(builder: (context) => previewExpenseDetailLoan(context, variant)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('renders previewExpenseFormNew in ${variant.name}', (tester) async {
        await tester.pumpWidget(
          Builder(builder: (context) => previewExpenseFormNew(context, variant)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('renders previewExpenseFormEdit in ${variant.name}', (tester) async {
        await tester.pumpWidget(
          Builder(builder: (context) => previewExpenseFormEdit(context, variant)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
