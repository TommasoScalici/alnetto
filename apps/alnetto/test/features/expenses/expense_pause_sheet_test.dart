import 'package:alnetto/features/expenses/presentation/widgets/expense_pause_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('ExpensePauseSheet Widget Tests', () {
    testWidgets('renders title, subtitle, and segmented button options', (tester) async {
      await tester.pumpAlNetto(child: const Scaffold(body: ExpensePauseSheet()));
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
                result = await ExpensePauseSheet.show(context);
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
      await tester.pumpAlNetto(child: const Scaffold(body: ExpensePauseSheet()));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.calendar_today_rounded), findsNothing);

      await tester.tap(find.text('Fino a una data specifica'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.calendar_today_rounded), findsOneWidget);
      expect(find.text('Data di riattivazione (opzionale)'), findsOneWidget);
    });
  });
}
