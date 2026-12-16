import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto/features/analytics/presentation/widgets/category_breakdown_tile.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_detail_hero_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_card.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_editor_dialog.dart';
import 'package:alnetto/features/settings/presentation/widgets/income_editor_dialog.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(ThemeData theme, Widget child) {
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
  group('Batch 12 Surface, Dialog & Dark Mode Unification', () {
    testWidgets(
      'ExpenseFormCard, ExpenseDetailHeroCard, and CategoryBreakdownTile use AnSurfaceCard and avoid surfaceContainerLowest in Dark mode',
      (tester) async {
        final detailState = ExpenseDetailState(
          expense: kFixtureExpenseRent,
          primaryCategory: kFixtureCategoryHousing,
          secondaryCategories: const [],
          now: kFixtureReferenceDate,
        );
        const share = CategoryShare(
          category: kFixtureCategoryHousing,
          monthlyAmount: Money.fromCents(85000),
          percentage: 0.5,
          expenseCount: 1,
        );

        await tester.pumpWidget(
          _wrap(
            AppTheme.dark,
            Column(
              children: [
                const ExpenseFormCard(child: Text('Form Content')),
                ExpenseDetailHeroCard(state: detailState),
                const CategoryBreakdownTile(share: share),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AnSurfaceCard), findsNWidgets(3));
        final cards = tester.widgetList<Card>(find.byType(Card)).toList();
        expect(cards, hasLength(3));
        for (final card in cards) {
          expect(card.color, isNot(equals(AppTheme.dark.colorScheme.surfaceContainerLowest)));
        }
      },
    );

    testWidgets('CategoryEditorDialog and IncomeEditorDialog inherit global dialogTheme shapeXl', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          AppTheme.light,
          CategoryEditorDialog(onSave: ({required name, required iconKey, required colorKey}) {}),
        ),
      );
      await tester.pumpAndSettle();

      final categoryDialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
      expect(categoryDialog.shape, isNull);
      expect(AppTheme.light.dialogTheme.shape, equals(AppRadii.shapeXl));

      await tester.pumpWidget(
        _wrap(
          AppTheme.light,
          IncomeEditorDialog(currentIncome: const Money.fromCents(200000), onSave: (_) async {}),
        ),
      );
      await tester.pumpAndSettle();

      final incomeDialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
      expect(incomeDialog.shape, isNull);
    });
  });
}
