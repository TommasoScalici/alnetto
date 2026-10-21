import 'package:alnetto/features/settings/presentation/widgets/settings_account_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('SettingsAccountCard Widget Tests', () {
    testWidgets('renders guest account information and actions cleanly', (tester) async {
      await tester.pumpAlNetto(
        child: Scaffold(body: SettingsAccountCard(onSignOut: () {})),
      );

      expect(find.text('Accesso come Ospite'), findsOneWidget);
      expect(
        find.text('I tuoi dati sono salvati esclusivamente su questo dispositivo.'),
        findsOneWidget,
      );
      expect(find.text('Disconnetti'), findsOneWidget);
      expect(find.text('Collega Account Google'), findsOneWidget);
    });

    testWidgets('shows confirmation dialog before signing out', (tester) async {
      var signedOut = false;

      await tester.pumpAlNetto(
        child: Scaffold(body: SettingsAccountCard(onSignOut: () => signedOut = true)),
      );

      // Tap Disconnetti button
      await tester.tap(find.text('Disconnetti'));
      await tester.pumpAndSettle();

      // Dialog is shown
      expect(find.text('Conferma disconnessione'), findsOneWidget);
      expect(
        find.text(
          'I tuoi dati locali rimarranno salvati sul dispositivo. Potrai accedere nuovamente in qualsiasi momento.',
        ),
        findsOneWidget,
      );

      // Cancel dialog
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(signedOut, isFalse);

      // Tap Disconnetti again and confirm
      await tester.tap(find.text('Disconnetti'));
      await tester.pumpAndSettle();

      // In the dialog, tap confirm button
      final confirmButton = find.widgetWithText(FilledButton, 'Disconnetti');
      expect(confirmButton, findsOneWidget);
      await tester.tap(confirmButton);
      await tester.pumpAndSettle();

      expect(signedOut, isTrue);
    });

    testWidgets('shows snackbar when Google link button is tapped', (tester) async {
      await tester.pumpAlNetto(
        child: Scaffold(body: SettingsAccountCard(onSignOut: () {})),
      );

      await tester.tap(find.text('Collega Account Google'));
      await tester.pump();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.text('La sincronizzazione cloud sarà disponibile nei prossimi aggiornamenti.'),
        findsOneWidget,
      );
    });
  });
}
