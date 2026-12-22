import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/legal/external_url_launcher.dart';
import 'package:alnetto/app/legal/legal_links.dart';
import 'package:alnetto/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_auth_actions.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_carousel.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_footer.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_header.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

      expect(find.text('Al Netto per te'), findsWidgets);
      expect(
        find.text('Zero scontrini.\nProteggi i tuoi costi fissi, goditi il resto.'),
        findsOneWidget,
      );
      expect(find.text('Funzionalità Chiave'), findsOneWidget);
      expect(find.text('Continua con Google'), findsOneWidget);
      expect(find.text('OPPURE'), findsOneWidget);
      expect(find.text('Accedi come Ospite'), findsOneWidget);
      expect(find.text('Archiviazione privata 100% sul dispositivo'), findsOneWidget);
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

    testWidgets('executes default Google SSO when tapped without custom callback', (tester) async {
      await tester.pumpAlNetto(child: const WelcomeScreen());

      final googleButton = find.widgetWithText(OutlinedButton, 'Continua con Google');
      await tester.ensureVisible(googleButton);
      await tester.tap(googleButton);
      await tester.pumpAndSettle();

      expect(find.byType(WelcomeScreen), findsOneWidget);
    });

    testWidgets('Guest sign-in loading does not show spinner inside Google SSO button', (
      tester,
    ) async {
      await tester.pumpAlNetto(
        settle: false,
        child: Scaffold(
          body: WelcomeAuthActions(
            isGuestLoading: true,
            onGuestSignIn: () {},
            onGoogleSignIn: () {},
          ),
        ),
      );
      await tester.pump();

      expect(
        find.descendant(
          of: find.byType(OutlinedButton),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsNothing,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('navigates carousel slides using next and previous buttons', (tester) async {
      await tester.pumpAlNetto(child: const WelcomeScreen());

      // First slide is visible
      expect(find.text('CAPIENZA REALE'), findsOneWidget);

      // Tap next slide chevron
      final nextButton = find.byTooltip('Slide successiva');
      expect(nextButton, findsOneWidget);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      // Second slide is visible
      expect(find.text('ZERO SCONTRINI'), findsOneWidget);
      expect(find.text('Addio Tracciamento Quotidiano'), findsOneWidget);

      // Tap previous slide chevron
      final prevButton = find.byTooltip('Slide precedente');
      expect(prevButton, findsOneWidget);
      await tester.tap(prevButton);
      await tester.pumpAndSettle();

      // Back to first slide
      expect(find.text('CAPIENZA REALE'), findsOneWidget);
    });

    testWidgets('automatically advances carousel slides after timer interval', (tester) async {
      await tester.pumpAlNetto(child: const WelcomeScreen());

      expect(find.text('CAPIENZA REALE'), findsOneWidget);

      // Advance by auto-scroll interval (4 seconds)
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      expect(find.text('ZERO SCONTRINI'), findsOneWidget);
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

    testWidgets('opens Terms of Service and Privacy Policy URLs when tapped on WelcomeScreen', (
      tester,
    ) async {
      final fakeLauncher = FakeExternalUrlLauncher();
      await tester.pumpAlNetto(urlLauncher: fakeLauncher, child: const WelcomeScreen());

      final termsLink = find.text('Termini di Servizio');
      await tester.ensureVisible(termsLink);
      final termsTarget = find.ancestor(of: termsLink, matching: find.byType(InkWell));
      expect(tester.getSize(termsTarget).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(termsTarget).width, greaterThanOrEqualTo(48));
      await tester.tap(termsTarget);
      await tester.pumpAndSettle();

      final privacyLink = find.text('Informativa Privacy');
      await tester.ensureVisible(privacyLink);
      final privacyTarget = find.ancestor(of: privacyLink, matching: find.byType(InkWell));
      expect(tester.getSize(privacyTarget).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(privacyTarget).width, greaterThanOrEqualTo(48));
      await tester.tap(privacyTarget);
      await tester.pumpAndSettle();

      expect(
        fakeLauncher.openedUrls,
        equals([LegalLinks.termsOfServiceUri, LegalLinks.privacyPolicyUri]),
      );
    });

    testWidgets('shows localized SnackBar when legal URL launch fails on WelcomeScreen', (
      tester,
    ) async {
      final fakeLauncher = FakeExternalUrlLauncher(shouldSucceed: false);
      await tester.pumpAlNetto(urlLauncher: fakeLauncher, child: const WelcomeScreen());

      final termsLink = find.text('Termini di Servizio');
      await tester.ensureVisible(termsLink);
      await tester.tap(termsLink);
      await tester.pumpAndSettle();

      expect(
        find.text('Impossibile aprire il link. Verifica la connessione o il browser predefinito.'),
        findsOneWidget,
      );
    });

    testWidgets('WelcomeCarousel touch targets meet 48x48dp minimum', (tester) async {
      await tester.pumpAlNetto(child: const WelcomeScreen());

      final carouselFinder = find.byType(WelcomeCarousel);
      final carouselContext = tester.element(carouselFinder);
      final l10n = carouselContext.l10n;

      for (final tooltip in [l10n.welcomePrevSlideTooltip, l10n.welcomeNextSlideTooltip]) {
        final button = find.descendant(of: carouselFinder, matching: find.byTooltip(tooltip));
        final size = tester.getSize(button);
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }

      for (var i = 1; i <= 5; i++) {
        final indicator = find.descendant(
          of: carouselFinder,
          matching: find.bySemanticsLabel(l10n.welcomeSlideIndicatorA11y(i)),
        );
        final size = tester.getSize(indicator);
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets(
      'WelcomeCarousel pauses auto-scroll when accessibleNavigation or disableAnimations is active',
      (tester) async {
        for (final mediaData in const [
          MediaQueryData(accessibleNavigation: true),
          MediaQueryData(disableAnimations: true),
        ]) {
          await tester.pumpAlNetto(
            child: MediaQuery(
              data: mediaData,
              child: const Scaffold(body: WelcomeCarousel()),
            ),
          );

          final l10n = tester.element(find.byType(WelcomeCarousel)).l10n;
          expect(find.text(l10n.welcomeFeature1Title), findsOneWidget);

          await tester.pump(const Duration(seconds: 5));
          await tester.pump();
          expect(find.text(l10n.welcomeFeature1Title), findsOneWidget);

          // Tapping next button must not re-enable auto-scroll while suspended.
          await tester.tap(find.byTooltip(l10n.welcomeNextSlideTooltip));
          await tester.pumpAndSettle();
          expect(find.text(l10n.welcomeFeature2Title), findsOneWidget);

          await tester.pump(const Duration(seconds: 5));
          await tester.pump();
          expect(find.text(l10n.welcomeFeature2Title), findsOneWidget);
        }
      },
    );
  });
}
