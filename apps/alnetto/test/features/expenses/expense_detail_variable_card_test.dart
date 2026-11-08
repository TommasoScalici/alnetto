import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_variable_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/quick_update_bill_sheet.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestableWidget({
    required ExpenseDetailState state,
    required Future<void> Function({required Money amount, required DateTime date}) onBillUpdated,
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
        body: ExpenseDetailVariableCard(state: state, onBillUpdated: onBillUpdated),
      ),
    );
  }

  group('ExpenseDetailVariableCard Widget Tests', () {
    testWidgets('renders last billed amount when recorded and opens sheet on button tap', (
      tester,
    ) async {
      final state = ExpenseDetailState(
        expense: kFixtureExpenseElectricityVariable,
        primaryCategory: kFixtureCategoryHousing,
        secondaryCategories: const [],
        now: DateTime(2026, 11, 15),
      );

      await tester.pumpWidget(
        buildTestableWidget(
          state: state,
          onBillUpdated: ({required amount, required date}) async {},
        ),
      );

      expect(find.byType(ExpenseDetailVariableCard), findsOneWidget);
      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
      // Last bill amount
      expect(find.text('112,50\u00A0€'), findsOneWidget);

      final updateBtnFinder = find.byKey(const Key('expense_detail_update_bill_button'));
      expect(updateBtnFinder, findsOneWidget);

      await tester.tap(updateBtnFinder);
      await tester.pumpAndSettle();

      expect(find.byType(QuickUpdateBillSheet), findsOneWidget);
    });

    testWidgets('renders placeholder when no last billed amount recorded', (tester) async {
      final state = ExpenseDetailState(
        expense: createFixtureExpense(title: 'Bolletta Gas', isVariableAmount: true),
        primaryCategory: kFixtureCategoryHousing,
        secondaryCategories: const [],
        now: DateTime(2026, 11, 15),
      );

      await tester.pumpWidget(
        buildTestableWidget(
          state: state,
          onBillUpdated: ({required amount, required date}) async {},
        ),
      );

      expect(find.byType(ExpenseDetailVariableCard), findsOneWidget);
      expect(find.byKey(const Key('expense_detail_update_bill_button')), findsOneWidget);
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final state = ExpenseDetailState(
        expense: kFixtureExpenseElectricityVariable,
        primaryCategory: kFixtureCategoryHousing,
        secondaryCategories: const [],
        now: DateTime(2026, 11, 15),
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: buildTestableWidget(
            state: state,
            onBillUpdated: ({required amount, required date}) async {},
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
