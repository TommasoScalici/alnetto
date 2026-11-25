import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_notes_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_title_category_card.dart';
import 'package:alnetto/features/expenses/presentation/widgets/hero_amount_field.dart';
import 'package:alnetto/features/expenses/presentation/widgets/quick_update_bill_sheet.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildFrame(Widget child) {
    return MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  group('Expense Input Decorations & Placeholder Formatting Tests', () {
    testWidgets(
      'ExpenseNotesCard configures hintMaxLines: 2, alignLabelWithHint, and inherits theme border',
      (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          buildFrame(ExpenseNotesCard(controller: controller, onChanged: (_) {})),
        );

        final textField = tester.widget<TextField>(
          find.descendant(
            of: find.byKey(const Key('expense_form_notes_text_field')),
            matching: find.byType(TextField),
          ),
        );

        final decoration = textField.decoration;
        expect(decoration, isNotNull);
        expect(decoration?.hintMaxLines, equals(2));
        expect(decoration?.alignLabelWithHint, isTrue);
        // Inherits the unified M3 inputDecorationTheme border (AppRadii.brMd) rather than local 4dp OutlineInputBorder()
        expect(
          decoration?.border,
          equals(
            const OutlineInputBorder(borderRadius: AppRadii.brMd, borderSide: BorderSide.none),
          ),
        );
      },
    );

    testWidgets(
      'HeroAmountField disables outer borders, uses tabular figures on hint, and prevents clipping',
      (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          buildFrame(
            HeroAmountField(controller: controller, onChanged: (_) {}, onPresetSelected: (_) {}),
          ),
        );

        final textField = tester.widget<TextField>(
          find.byKey(const Key('expense_form_amount_text_field')),
        );

        final decoration = textField.decoration;
        expect(decoration, isNotNull);
        expect(decoration?.filled, isFalse);
        expect(decoration?.border, equals(InputBorder.none));
        expect(decoration?.enabledBorder, equals(InputBorder.none));
        expect(decoration?.focusedBorder, equals(InputBorder.none));
        expect(decoration?.errorBorder, equals(InputBorder.none));
        expect(decoration?.focusedErrorBorder, equals(InputBorder.none));
        expect(decoration?.disabledBorder, equals(InputBorder.none));
        expect(
          decoration?.hintStyle?.fontFeatures?.contains(const FontFeature.tabularFigures()),
          isTrue,
        );
      },
    );

    testWidgets(
      'ExpenseTitleCategoryCard and QuickUpdateBillSheet inherit theme input decoration without local OutlineInputBorder',
      (tester) async {
        final titleController = TextEditingController();
        addTearDown(titleController.dispose);

        final formState = ExpenseFormState.initial(
          today: DateTime(2026, 6, 15),
          currency: Currency.eur,
          categories: SystemCategories.all,
        );

        await tester.pumpWidget(
          buildFrame(
            Column(
              children: [
                ExpenseTitleCategoryCard(
                  controller: titleController,
                  formState: formState,
                  onTitleChanged: (_) {},
                  onSuggestionSelected: (_) {},
                  onPrimaryCategoryChanged: (_) {},
                  onSecondaryCategoryToggled: (_) {},
                  onAddSecondaryTagPressed: () {},
                ),
                QuickUpdateBillSheet(
                  expense: kFixtureExpenseElectricityVariable,
                  onSave: ({required amount, required date}) async {},
                ),
              ],
            ),
          ),
        );

        const expectedThemeBorder = OutlineInputBorder(
          borderRadius: AppRadii.brMd,
          borderSide: BorderSide.none,
        );

        final titleField = tester.widget<TextField>(
          find.descendant(
            of: find.byKey(const Key('expense_form_title_text_field')),
            matching: find.byType(TextField),
          ),
        );
        expect(titleField.decoration?.border, equals(expectedThemeBorder));

        final billField = tester.widget<TextField>(
          find.descendant(
            of: find.byKey(const Key('quick_update_bill_amount_field')),
            matching: find.byType(TextField),
          ),
        );
        expect(billField.decoration?.border, equals(expectedThemeBorder));
      },
    );
  });
}
