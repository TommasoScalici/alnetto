import 'package:alnetto/features/settings/presentation/widgets/settings_account_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
      // Guests do not see sign out button
      expect(find.text('Disconnetti'), findsNothing);
      expect(find.text('Collega account Google'), findsOneWidget);
    });

    testWidgets('shows confirmation dialog before signing out for authenticated account', (
      tester,
    ) async {
      var signedOut = false;

      await tester.pumpAlNetto(
        child: Scaffold(
          body: SettingsAccountCard(
            isGuest: false,
            userDisplayName: 'Mario Rossi',
            userEmail: 'mario.rossi@example.com',
            onSignOut: () => signedOut = true,
          ),
        ),
      );

      expect(find.text('Mario Rossi'), findsOneWidget);
      expect(find.text('mario.rossi@example.com'), findsOneWidget);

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

    testWidgets('triggers onLinkGoogle when Google link button is tapped', (tester) async {
      var linked = false;
      await tester.pumpAlNetto(
        child: Scaffold(
          body: SettingsAccountCard(onSignOut: () {}, onLinkGoogle: () => linked = true),
        ),
      );

      await tester.tap(find.text('Collega account Google'));
      await tester.pump();

      expect(linked, isTrue);
    });

    testWidgets('shows delete account button only for authenticated users when provided', (
      tester,
    ) async {
      var deleted = false;
      await tester.pumpAlNetto(
        child: Scaffold(
          body: SettingsAccountCard(
            isGuest: false,
            userDisplayName: 'Mario Rossi',
            userEmail: 'mario.rossi@example.com',
            onSignOut: () {},
            onDeleteAccount: () => deleted = true,
          ),
        ),
      );

      final deleteButton = find.byKey(const Key('settings_account_delete_button'));
      expect(deleteButton, findsOneWidget);
      await tester.tap(deleteButton);
      await tester.pump();
      expect(deleted, isTrue);
    });
  });
}
