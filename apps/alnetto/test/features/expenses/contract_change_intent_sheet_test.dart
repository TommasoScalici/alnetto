import 'package:alnetto/features/expenses/presentation/widgets/contract_change_intent_sheet.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('ContractChangeIntentSheet Widget Tests', () {
    testWidgets('renders title, subtitle, and both option cards', (tester) async {
      await tester.pumpAlNetto(child: const Scaffold(body: ContractChangeIntentSheet()));
      await tester.pumpAndSettle();

      expect(find.text('Modifica condizioni contrattuali'), findsOneWidget);
      expect(
        find.text(
          'Hai modificato le condizioni finanziarie di una spesa con scadenze pregresse consolidate.',
        ),
        findsOneWidget,
      );
      expect(find.text('Nuova tariffa da oggi (Consigliato)'), findsOneWidget);
      expect(find.text('Correggi un errore'), findsOneWidget);
    });

    testWidgets('tapping new rate option pops with newRateFromToday intent', (tester) async {
      ContractChangeIntent? result;

      await tester.pumpAlNetto(
        child: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await ContractChangeIntentSheet.show(context);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nuova tariffa da oggi (Consigliato)'));
      await tester.pumpAndSettle();

      expect(result, equals(ContractChangeIntent.newRateFromToday));
    });

    testWidgets('tapping fix typo option pops with fixTypo intent', (tester) async {
      ContractChangeIntent? result;

      await tester.pumpAlNetto(
        child: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await ContractChangeIntentSheet.show(context);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Correggi un errore'));
      await tester.pumpAndSettle();

      expect(result, equals(ContractChangeIntent.fixTypo));
    });
  });
}
