import 'package:alnetto/features/dashboard/presentation/widgets/monthly_income_override_sheet.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildTestableSheet({
    required YearMonth yearMonth,
    required void Function(Money amount, String? notes) onSave,
    Money? baseIncome,
    MonthlyIncomeOverride? currentOverride,
    VoidCallback? onResetToBase,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: Scaffold(
        body: SingleChildScrollView(
          child: MonthlyIncomeOverrideSheet(
            yearMonth: yearMonth,
            onSave: onSave,
            baseIncome: baseIncome,
            currentOverride: currentOverride,
            onResetToBase: onResetToBase,
          ),
        ),
      ),
    );
  }

  group('MonthlyIncomeOverrideSheet', () {
    testWidgets('parses localized comma input with CurrencyFormatter.tryParse and submits', (
      tester,
    ) async {
      Money? savedAmount;
      String? savedNotes;

      await tester.pumpWidget(
        buildTestableSheet(
          yearMonth: YearMonth(2026, 11),
          baseIncome: const Money.fromCents(200000),
          onSave: (amount, notes) {
            savedAmount = amount;
            savedNotes = notes;
          },
        ),
      );
      await tester.pumpAndSettle();

      // Enter Italian localized currency amount with comma
      final textFields = find.byType(TextField);
      await tester.enterText(textFields.first, '2.750,50');
      await tester.enterText(textFields.last, 'Premio produzione');
      await tester.pumpAndSettle();

      // Tap Save button
      final saveButton = find.widgetWithText(FilledButton, 'Salva per questo mese');
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(savedAmount, equals(const Money.fromCents(275050)));
      expect(savedNotes, equals('Premio produzione'));
    });

    testWidgets('parses decimal dot input and disables save button when input is blank', (
      tester,
    ) async {
      Money? savedAmount;

      await tester.pumpWidget(
        buildTestableSheet(
          yearMonth: YearMonth(2026, 11),
          baseIncome: const Money.fromCents(200000),
          onSave: (amount, _) => savedAmount = amount,
        ),
      );
      await tester.pumpAndSettle();

      final textFields = find.byType(TextField);

      // Clear input
      await tester.enterText(textFields.first, '');
      await tester.pumpAndSettle();

      final saveButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Salva per questo mese'),
      );
      expect(saveButton.onPressed, isNull);

      // Enter standard dot notation
      await tester.enterText(textFields.first, '3100.25');
      await tester.pumpAndSettle();

      final activeSaveButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Salva per questo mese'),
      );
      expect(activeSaveButton.onPressed, isNotNull);

      await tester.tap(find.widgetWithText(FilledButton, 'Salva per questo mese'));
      await tester.pumpAndSettle();

      expect(savedAmount, equals(const Money.fromCents(310025)));
    });

    testWidgets('triggers onResetToBase when tapping reset button', (tester) async {
      var resetCalled = false;

      final override = MonthlyIncomeOverride(
        id: const IncomeOverrideId.fromTrusted('ovr-1'),
        yearMonth: YearMonth(2026, 11),
        amount: const Money.fromCents(350000),
        notes: 'Bonus',
        createdAt: DateTime(2026, 11),
        updatedAt: DateTime(2026, 11),
      );

      await tester.pumpWidget(
        buildTestableSheet(
          yearMonth: YearMonth(2026, 11),
          baseIncome: const Money.fromCents(200000),
          currentOverride: override,
          onSave: (_, _) {},
          onResetToBase: () => resetCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      final resetButton = find.widgetWithText(OutlinedButton, 'Ripristina stipendio base');
      expect(resetButton, findsOneWidget);
      await tester.tap(resetButton);
      await tester.pumpAndSettle();

      expect(resetCalled, isTrue);
    });

    testWidgets('disables save button and displays error when amount exceeds maximum bound', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestableSheet(
          yearMonth: YearMonth(2026, 11),
          baseIncome: const Money.fromCents(200000),
          onSave: (_, _) {},
        ),
      );
      await tester.pumpAndSettle();

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.first, '1000000'); // 1,000,000.00 EUR > 999,999.99 EUR
      await tester.pumpAndSettle();

      expect(find.text("L'importo massimo consentito è 999.999,99 €"), findsOneWidget);

      final saveButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Salva per questo mese'),
      );
      expect(saveButton.onPressed, isNull);
    });

    testWidgets('disables save button when entered amount equals base income', (tester) async {
      await tester.pumpWidget(
        buildTestableSheet(
          yearMonth: YearMonth(2026, 11),
          baseIncome: const Money.fromCents(200000),
          onSave: (_, _) {},
        ),
      );
      await tester.pumpAndSettle();

      // Initially pre-filled with base income (2.000,00), save button should be disabled
      var saveButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Salva per questo mese'),
      );
      expect(saveButton.onPressed, isNull);

      final textFields = find.byType(TextField);

      // Typing a different amount enables save button
      await tester.enterText(textFields.first, '2200');
      await tester.pumpAndSettle();
      saveButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Salva per questo mese'),
      );
      expect(saveButton.onPressed, isNotNull);

      // Typing back the base income disables save button
      await tester.enterText(textFields.first, '2.000,00');
      await tester.pumpAndSettle();
      saveButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Salva per questo mese'),
      );
      expect(saveButton.onPressed, isNull);
    });

    testWidgets(
      'disables save button when existing override is unchanged, enables on notes change',
      (tester) async {
        final override = MonthlyIncomeOverride(
          id: const IncomeOverrideId.fromTrusted('ovr-1'),
          yearMonth: YearMonth(2026, 11),
          amount: const Money.fromCents(300000),
          notes: 'Bonus',
          createdAt: DateTime(2026, 11),
          updatedAt: DateTime(2026, 11),
        );

        await tester.pumpWidget(
          buildTestableSheet(
            yearMonth: YearMonth(2026, 11),
            baseIncome: const Money.fromCents(200000),
            currentOverride: override,
            onSave: (_, _) {},
          ),
        );
        await tester.pumpAndSettle();

        // Initially unchanged, save button should be disabled
        var saveButton = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Salva per questo mese'),
        );
        expect(saveButton.onPressed, isNull);

        final textFields = find.byType(TextField);

        // Modifying notes enables save button
        await tester.enterText(textFields.last, 'Premio speciale');
        await tester.pumpAndSettle();
        saveButton = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Salva per questo mese'),
        );
        expect(saveButton.onPressed, isNotNull);

        // Entering base income amount disables save button
        await tester.enterText(textFields.first, '2.000,00');
        await tester.pumpAndSettle();
        saveButton = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Salva per questo mese'),
        );
        expect(saveButton.onPressed, isNull);
      },
    );
  });
}
