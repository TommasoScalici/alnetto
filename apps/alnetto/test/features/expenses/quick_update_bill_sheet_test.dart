import 'package:alnetto/features/expenses/presentation/widgets/quick_update_bill_sheet.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestableWidget({
    required Expense expense,
    required Future<void> Function({required Money amount, required DateTime date}) onSave,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: QuickUpdateBillSheet(expense: expense, onSave: onSave),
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
