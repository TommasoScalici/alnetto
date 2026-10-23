import 'package:alnetto/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_auth_actions.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_carousel.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_footer.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_header.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('WelcomeScreen Widget Tests', () {
    testWidgets('renders all welcome sections cleanly', (tester) async {
      await tester.pumpAlNetto(child: const WelcomeScreen());

      expect(find.byType(WelcomeHeader), findsOneWidget);
      expect(find.byType(WelcomeCarousel), findsOneWidget);
      expect(find.byType(WelcomeAuthActions), findsOneWidget);
      expect(find.byType(WelcomeFooter), findsOneWidget);
      expect(find.byType(AnGoogleLogo), findsOneWidget);

      expect(find.text('Spese Fisse & Rate'), findsOneWidget);
      expect(
        find.text(
          'Tieni traccia di mutui, utenze e scadenze mensili in un unico spazio trasparente.',
        ),
        findsOneWidget,
      );
      expect(find.text('Funzionalità Chiave'), findsOneWidget);
      expect(find.text('Continua con Google'), findsOneWidget);
      expect(find.text('OPPURE'), findsOneWidget);
      expect(find.text('Accedi come Ospite'), findsOneWidget);
      expect(
        find.text('I tuoi dati restano sul tuo dispositivo. Sincronizzazione cloud facoltativa'),
        findsOneWidget,
      );
      expect(find.text('Cifratura AES-256 e crittografia attiva'), findsOneWidget);
      expect(find.text('Termini di Servizio'), findsOneWidget);
      expect(find.text('Informativa Privacy'), findsOneWidget);
    });

    testWidgets('triggers guest login callback when Accedi come Ospite is pressed', (tester) async {
      var guestPressed = false;

      await tester.pumpAlNetto(child: WelcomeScreen(onGuestSignIn: () => guestPressed = true));

      final guestButton = find.widgetWithText(FilledButton, 'Accedi come Ospite');
      expect(guestButton, findsOneWidget);

      await tester.ensureVisible(guestButton);
      await tester.tap(guestButton);
      await tester.pumpAndSettle();

      expect(guestPressed, isTrue);
    });

    testWidgets('triggers Google SSO callback when Continua con Google is pressed', (tester) async {
      var googlePressed = false;

      await tester.pumpAlNetto(child: WelcomeScreen(onGoogleSignIn: () => googlePressed = true));

      final googleButton = find.widgetWithText(OutlinedButton, 'Continua con Google');
      expect(googleButton, findsOneWidget);

      await tester.ensureVisible(googleButton);
      await tester.tap(googleButton);
      await tester.pumpAndSettle();

      expect(googlePressed, isTrue);
    });

    testWidgets('shows snackbar when default Google SSO is tapped', (tester) async {
      await tester.pumpAlNetto(child: const WelcomeScreen());

      final googleButton = find.widgetWithText(OutlinedButton, 'Continua con Google');
      await tester.ensureVisible(googleButton);
      await tester.tap(googleButton);
      await tester.pump();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Continua con Google'), findsWidgets);
    });

    testWidgets('navigates carousel slides using next and previous buttons', (tester) async {
      await tester.pumpAlNetto(child: const WelcomeScreen());

      // First slide is visible
      expect(find.text('NOTIFICHE SMART'), findsOneWidget);
      expect(find.text('Avvisi Scadenze Puntuali'), findsOneWidget);

      // Tap next slide chevron
      final nextButton = find.byTooltip('Slide successiva');
      expect(nextButton, findsOneWidget);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      // Second slide is visible
      expect(find.text('PANORAMICA MENSILE'), findsOneWidget);
      expect(find.text('Monitoraggio Spese Ricorrenti'), findsOneWidget);

      // Tap previous slide chevron
      final prevButton = find.byTooltip('Slide precedente');
      expect(prevButton, findsOneWidget);
      await tester.tap(prevButton);
      await tester.pumpAndSettle();

      // Back to first slide
      expect(find.text('NOTIFICHE SMART'), findsOneWidget);
    });

    testWidgets('automatically advances carousel slides after timer interval', (tester) async {
      await tester.pumpAlNetto(child: const WelcomeScreen());

      expect(find.text('NOTIFICHE SMART'), findsOneWidget);

      // Advance by auto-scroll interval (4 seconds)
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      expect(find.text('PANORAMICA MENSILE'), findsOneWidget);
    });

    testWidgets('triggers legal links when tapped', (tester) async {
      var termsPressed = false;
      var privacyPressed = false;

      await tester.pumpAlNetto(
        child: Scaffold(
          body: WelcomeFooter(
            onTermsPressed: () => termsPressed = true,
            onPrivacyPressed: () => privacyPressed = true,
          ),
        ),
      );

      await tester.tap(find.text('Termini di Servizio'));
      await tester.pumpAndSettle();
      expect(termsPressed, isTrue);

      await tester.tap(find.text('Informativa Privacy'));
      await tester.pumpAndSettle();
      expect(privacyPressed, isTrue);
    });
  });
}
