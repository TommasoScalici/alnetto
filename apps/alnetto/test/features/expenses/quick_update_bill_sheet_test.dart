import 'package:alnetto/features/expenses/presentation/widgets/quick_update_bill_sheet.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildTestableWidget({
    required Expense expense,
    required Future<void> Function({required Money amount, required DateTime date}) onSave,
    DateTime? now,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: QuickUpdateBillSheet(expense: expense, now: now, onSave: onSave),
      ),
    );
  }

  group('QuickUpdateBillSheet Widget Tests', () {
    testWidgets('renders initial amount and handles successful save', (tester) async {
      Money? savedAmount;
      DateTime? savedDate;

      final expense = kFixtureExpenseElectricityVariable;

      await tester.pumpWidget(
        buildTestableWidget(
          expense: expense,
          onSave: ({required amount, required date}) async {
            savedAmount = amount;
            savedDate = date;
          },
        ),
      );

      expect(find.byType(QuickUpdateBillSheet), findsOneWidget);
      expect(find.byKey(const Key('quick_update_bill_amount_field')), findsOneWidget);

      // Modify the amount
      await tester.enterText(find.byKey(const Key('quick_update_bill_amount_field')), '125,50');
      await tester.pump();

      // Tap save button
      await tester.tap(find.byKey(const Key('quick_update_bill_save_button')));
      await tester.pumpAndSettle();

      expect(savedAmount, equals(const Money.fromCents(12550)));
      expect(savedDate, isNotNull);
    });

    testWidgets('defaults selectedDate to now when recording first bill (lastBilledDate is null)', (
      tester,
    ) async {
      DateTime? savedDate;
      final firstBillExpense = createFixtureExpense(title: 'Bolletta Gas', isVariableAmount: true);
      final currentNow = DateTime(2026, 6, 15);

      await tester.pumpWidget(
        buildTestableWidget(
          expense: firstBillExpense,
          now: currentNow,
          onSave: ({required amount, required date}) async {
            savedDate = date;
          },
        ),
      );

      await tester.tap(find.byKey(const Key('quick_update_bill_save_button')));
      await tester.pumpAndSettle();

      expect(savedDate, equals(currentNow));
    });

    testWidgets('advances selectedDate to now when previous bill is from an earlier month', (
      tester,
    ) async {
      DateTime? savedDateNextMonth;
      final novemberBillExpense = kFixtureExpenseElectricityVariable; // lastBilledDate: 2026-11-10
      final decemberNow = DateTime(2026, 12, 18);

      await tester.pumpWidget(
        buildTestableWidget(
          expense: novemberBillExpense,
          now: decemberNow,
          onSave: ({required amount, required date}) async {
            savedDateNextMonth = date;
          },
        ),
      );

      await tester.tap(find.byKey(const Key('quick_update_bill_save_button')));
      await tester.pumpAndSettle();
      expect(savedDateNextMonth, equals(decemberNow));
    });

    testWidgets('preserves lastBilledDate when previous bill is already in the current month', (
      tester,
    ) async {
      DateTime? savedDateSameMonth;
      final novemberBillExpense = kFixtureExpenseElectricityVariable; // lastBilledDate: 2026-11-10
      final novemberNow = DateTime(2026, 11, 25);

      await tester.pumpWidget(
        buildTestableWidget(
          expense: novemberBillExpense,
          now: novemberNow,
          onSave: ({required amount, required date}) async {
            savedDateSameMonth = date;
          },
        ),
      );

      await tester.tap(find.byKey(const Key('quick_update_bill_save_button')));
      await tester.pumpAndSettle();
      expect(savedDateSameMonth, equals(DateTime(2026, 11, 10)));
    });

    testWidgets('validates invalid amount and prevents submission', (tester) async {
      var wasCalled = false;

      final expense = kFixtureExpenseElectricityVariable;

      await tester.pumpWidget(
        buildTestableWidget(
          expense: expense,
          onSave: ({required amount, required date}) async {
            wasCalled = true;
          },
        ),
      );

      // Clear or enter invalid
      await tester.enterText(find.byKey(const Key('quick_update_bill_amount_field')), '0');
      await tester.pump();

      await tester.tap(find.byKey(const Key('quick_update_bill_save_button')));
      await tester.pump();

      expect(wasCalled, isFalse);
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final expense = kFixtureExpenseElectricityVariable;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: buildTestableWidget(
            expense: expense,
            onSave: ({required amount, required date}) async {},
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
