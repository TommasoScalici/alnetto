import 'package:alnetto/app/legal/external_url_launcher.dart';
import 'package:alnetto/app/legal/legal_links.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  group('LegalLinks Unit Tests', () {
    test('exposes official HTTPS URLs under tommasoscalici.dev for AlNetto', () {
      expect(
        LegalLinks.privacyPolicyUri.toString(),
        'https://tommasoscalici.dev/apps/alnetto/privacy-policy/',
      );
      expect(
        LegalLinks.termsOfServiceUri.toString(),
        'https://tommasoscalici.dev/apps/alnetto/terms-of-service/',
      );
      expect(
        LegalLinks.dataDeletionUri.toString(),
        'https://tommasoscalici.dev/apps/alnetto/data-deletion/',
      );

      expect(LegalLinks.uriFor(LegalDocument.privacyPolicy), LegalLinks.privacyPolicyUri);
      expect(LegalLinks.uriFor(LegalDocument.termsOfService), LegalLinks.termsOfServiceUri);
      expect(LegalLinks.uriFor(LegalDocument.dataDeletion), LegalLinks.dataDeletionUri);
    });
  });

  group('UrlLauncherExternalUrlLauncher Unit Tests', () {
    test('rejects non-HTTPS or empty-host URIs without invoking launcher', () async {
      final attemptedModes = <LaunchMode>[];
      final service = UrlLauncherExternalUrlLauncher(
        launcher: (uri, {required mode}) async {
          attemptedModes.add(mode);
          return true;
        },
      );

      expect(await service.openUrl(Uri.parse('http://tommasoscalici.dev/privacy')), isFalse);
      expect(await service.openUrl(Uri.parse('javascript:alert(1)')), isFalse);
      expect(await service.openUrl(Uri.parse('https:///no-host')), isFalse);
      expect(attemptedModes, isEmpty);
    });

    test('uses inAppBrowserView first and skips externalApplication on success', () async {
      final attemptedModes = <LaunchMode>[];
      final service = UrlLauncherExternalUrlLauncher(
        launcher: (uri, {required mode}) async {
          attemptedModes.add(mode);
          return mode == LaunchMode.inAppBrowserView;
        },
      );

      final opened = await service.openUrl(LegalLinks.privacyPolicyUri);
      expect(opened, isTrue);
      expect(attemptedModes, equals([LaunchMode.inAppBrowserView]));
    });

    test('falls back to externalApplication when inAppBrowserView returns false', () async {
      final attemptedModes = <LaunchMode>[];
      final service = UrlLauncherExternalUrlLauncher(
        launcher: (uri, {required mode}) async {
          attemptedModes.add(mode);
          return mode == LaunchMode.externalApplication;
        },
      );

      final opened = await service.openUrl(LegalLinks.termsOfServiceUri);
      expect(opened, isTrue);
      expect(attemptedModes, equals([LaunchMode.inAppBrowserView, LaunchMode.externalApplication]));
    });

    test(
      'falls back to externalApplication when inAppBrowserView throws PlatformException',
      () async {
        final attemptedModes = <LaunchMode>[];
        final service = UrlLauncherExternalUrlLauncher(
          launcher: (uri, {required mode}) async {
            attemptedModes.add(mode);
            if (mode == LaunchMode.inAppBrowserView) {
              throw PlatformException(code: 'UNAVAILABLE');
            }
            return true;
          },
        );

        final opened = await service.openUrl(LegalLinks.dataDeletionUri);
        expect(opened, isTrue);
        expect(
          attemptedModes,
          equals([LaunchMode.inAppBrowserView, LaunchMode.externalApplication]),
        );
      },
    );

    test('returns false cleanly when both inAppBrowserView and externalApplication fail', () async {
      final serviceFalse = UrlLauncherExternalUrlLauncher(
        launcher: (uri, {required mode}) async => false,
      );
      expect(await serviceFalse.openUrl(LegalLinks.privacyPolicyUri), isFalse);

      final serviceThrowing = UrlLauncherExternalUrlLauncher(
        launcher: (uri, {required mode}) async => throw PlatformException(code: 'NO_HANDLER'),
      );
      expect(await serviceThrowing.openUrl(LegalLinks.privacyPolicyUri), isFalse);
    });
  });

  group('FakeExternalUrlLauncher Unit Tests', () {
    test('records opened URLs in order and returns configured status', () async {
      final fake = FakeExternalUrlLauncher();
      expect(await fake.openUrl(LegalLinks.privacyPolicyUri), isTrue);
      expect(await fake.openUrl(LegalLinks.termsOfServiceUri), isTrue);
      expect(fake.openedUrls, equals([LegalLinks.privacyPolicyUri, LegalLinks.termsOfServiceUri]));
    });
  });
}
