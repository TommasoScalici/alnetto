import 'package:alnetto/features/expenses/presentation/widgets/expense_pause_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  final referenceDate = DateTime(2026, 6, 10);

  group('ExpensePauseSheet Widget Tests', () {
    testWidgets('renders title, subtitle, and segmented button options', (tester) async {
      await tester.pumpAlNetto(
        child: Scaffold(body: ExpensePauseSheet(referenceDate: referenceDate)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Metti in pausa spesa'), findsOneWidget);
      expect(
        find.text(
          'Sospende i pagamenti futuri senza cancellare la memoria dei mesi in cui la spesa era attiva ed è stata pagata.',
        ),
        findsOneWidget,
      );
      expect(find.text('A tempo indeterminato'), findsOneWidget);
      expect(find.text('Fino a una data specifica'), findsOneWidget);
      expect(find.text('Conferma pausa'), findsOneWidget);
    });

    testWidgets('confirming with indefinite pause pops with confirmed=true and untilDate=null', (
      tester,
    ) async {
      ({bool confirmed, DateTime? untilDate})? result;

      await tester.pumpAlNetto(
        child: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await ExpensePauseSheet.show(context, referenceDate: referenceDate);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Conferma pausa'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.confirmed, isTrue);
      expect(result!.untilDate, isNull);
    });

    testWidgets('selecting scheduled pause displays date button', (tester) async {
      await tester.pumpAlNetto(
        child: Scaffold(body: ExpensePauseSheet(referenceDate: referenceDate)),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.calendar_today_rounded), findsNothing);

      await tester.tap(find.text('Fino a una data specifica'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.calendar_today_rounded), findsOneWidget);
      expect(find.text('Data di riattivazione (opzionale)'), findsOneWidget);
    });

    testWidgets(
      'disables confirm pause button when scheduled pause is selected without picking a date',
      (tester) async {
        ({bool confirmed, DateTime? untilDate})? result;
        final referenceDate = DateTime(2026, 6, 10);

        await tester.pumpAlNetto(
          child: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  result = await ExpensePauseSheet.show(context, referenceDate: referenceDate);
                },
                child: const Text('Open'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        // Initially indefinite: confirm button is enabled.
        final initialConfirmButton = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Conferma pausa'),
        );
        expect(initialConfirmButton.onPressed, isNotNull);

        // Select scheduled pause without choosing a date: confirm button must be disabled.
        await tester.tap(find.text('Fino a una data specifica'));
        await tester.pumpAndSettle();

        final disabledConfirmButton = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Conferma pausa'),
        );
        expect(disabledConfirmButton.onPressed, isNull);

        // Tapping disabled button must not dismiss the sheet or produce a result.
        await tester.tap(find.text('Conferma pausa'));
        await tester.pumpAndSettle();
        expect(find.byType(ExpensePauseSheet), findsOneWidget);
        expect(result, isNull);

        // Pick a date via DatePicker: confirm button becomes enabled and returns picked date.
        await tester.tap(find.byIcon(Icons.calendar_today_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        final enabledConfirmButton = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Conferma pausa'),
        );
        expect(enabledConfirmButton.onPressed, isNotNull);

        await tester.tap(find.text('Conferma pausa'));
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.confirmed, isTrue);
        expect(result!.untilDate, equals(referenceDate.add(const Duration(days: 30))));
      },
    );
  });
}
