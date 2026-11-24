import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_variable_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/quick_update_bill_sheet.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildTestableWidget({
    required ExpenseDetailState state,
    required Future<void> Function({required Money amount, required DateTime date}) onBillUpdated,
  }) {
    return MaterialApp(
      locale: const Locale('it'),
      theme: AppTheme.light,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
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

    testWidgets(
      'renders placeholder when no last billed amount recorded and passes state.now to sheet',
      (tester) async {
        DateTime? savedDate;
        final currentNow = DateTime(2026, 6, 15);
        final state = ExpenseDetailState(
          expense: createFixtureExpense(title: 'Bolletta Gas', isVariableAmount: true),
          primaryCategory: kFixtureCategoryHousing,
          secondaryCategories: const [],
          now: currentNow,
        );

        await tester.pumpWidget(
          buildTestableWidget(
            state: state,
            onBillUpdated: ({required amount, required date}) async {
              savedDate = date;
            },
          ),
        );

        expect(find.byType(ExpenseDetailVariableCard), findsOneWidget);
        final updateBtnFinder = find.byKey(const Key('expense_detail_update_bill_button'));
        expect(updateBtnFinder, findsOneWidget);

        await tester.tap(updateBtnFinder);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('quick_update_bill_save_button')));
        await tester.pumpAndSettle();

        expect(savedDate, equals(currentNow));
      },
    );

    testWidgets('hides update bill button when variable expense contract has ended', (
      tester,
    ) async {
      final endedVariableExpense = createFixtureExpense(
        title: 'Vecchia Utenza Luce',
        isVariableAmount: true,
        startDate: DateTime(2025),
        endDate: DateTime(2025, 12, 31),
        lastBilledAmount: const Money.fromCents(9800),
        lastBilledDate: DateTime(2025, 12, 10),
      );
      final state = ExpenseDetailState(
        expense: endedVariableExpense,
        primaryCategory: kFixtureCategoryHousing,
        secondaryCategories: const [],
        now: DateTime(2026, 6, 15),
      );

      await tester.pumpWidget(
        buildTestableWidget(
          state: state,
          onBillUpdated: ({required amount, required date}) async {},
        ),
      );

      expect(find.byType(ExpenseDetailVariableCard), findsOneWidget);
      expect(find.text('98,00\u00A0€'), findsOneWidget);
      expect(find.byKey(const Key('expense_detail_update_bill_button')), findsNothing);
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
