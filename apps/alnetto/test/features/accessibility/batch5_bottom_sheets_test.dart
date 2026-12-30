import 'package:alnetto/features/expenses/application/expenses_filter_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/contract_change_intent_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_filter_bottom_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_pause_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/quick_update_bill_sheet.dart';
import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/presentation/widgets/import_review_bottom_sheet.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrapApp({required Widget child, MediaQueryData? mediaQuery}) {
  Widget home = Scaffold(body: child);
  if (mediaQuery != null) {
    home = MediaQuery(data: mediaQuery, child: home);
  }
  return MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('it'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

void main() {
  group('Batch 5 bottom sheets cleanup & SafeArea', () {
    testWidgets('ExpenseFilterBottomSheet omits close X and uses SafeArea(top: false)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapApp(
          child: ExpenseFilterBottomSheet(
            filter: const ExpensesFilterState(),
            categories: kFixtureSystemCategories,
            onLifecycleFilterChanged: (_) {},
            onCategorySelected: (_) {},
            onReset: () {},
          ),
        ),
      );

      expect(find.byIcon(Icons.close_rounded), findsNothing);
      expect(find.byIcon(Icons.close), findsNothing);
      final safeArea = tester.widget<SafeArea>(find.byType(SafeArea).first);
      expect(safeArea.top, isFalse);
    });

    testWidgets('QuickUpdateBillSheet omits close X and uses SafeArea(top: false)', (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          child: QuickUpdateBillSheet(
            expense: kFixtureExpenseElectricityVariable,
            onSave: ({required amount, required date}) async {},
          ),
        ),
      );

      expect(find.byIcon(Icons.close_rounded), findsNothing);
      expect(find.byIcon(Icons.close), findsNothing);
      final safeArea = tester.widget<SafeArea>(find.byType(SafeArea).first);
      expect(safeArea.top, isFalse);
    });

    testWidgets('ExpensePauseSheet and ContractChangeIntentSheet use SafeArea(top: false)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapApp(child: ExpensePauseSheet(referenceDate: DateTime(2026, 3, 10))),
      );
      expect(tester.widget<SafeArea>(find.byType(SafeArea).first).top, isFalse);

      await tester.pumpWidget(_wrapApp(child: const ContractChangeIntentSheet()));
      expect(tester.widget<SafeArea>(find.byType(SafeArea).first).top, isFalse);
    });

    testWidgets(
      'ImportReviewBottomSheet omits X, dismisses on Cancel, and fits 200% text scale at 360x800',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final candidates = [
          ImportedExpenseCandidate(
            id: 'cand-1',
            title: 'Netflix',
            amount: const Money.fromCents(1799),
            recurrence: kFixtureExpenseRent.recurrence,
            primaryCategoryId: const CategoryId.fromTrusted('cat-subscriptions'),
            startDate: DateTime(2026, 1, 15),
          ),
        ];

        int? sheetResult = -1;
        await tester.pumpWidget(
          _wrapApp(
            mediaQuery: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(2),
            ),
            child: Builder(
              builder: (ctx) => FilledButton(
                onPressed: () async {
                  sheetResult = await ImportReviewBottomSheet.show(
                    ctx,
                    candidates: candidates,
                    onCommit: (_) async => 1,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.close_rounded), findsNothing);
        expect(find.byKey(const Key('import_review_cancel_button')), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const Key('import_review_cancel_button')));
        await tester.pumpAndSettle();
        expect(sheetResult, isNull);
      },
    );
  });
}
