import 'package:alnetto/features/expenses/infrastructure/title_sanitizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TitleSanitizer Unit Tests', () {
    test('returns empty string for blank or empty input', () {
      expect(TitleSanitizer.sanitize(''), isEmpty);
      expect(TitleSanitizer.sanitize('   '), isEmpty);
    });

    test('preserves simple transaction titles', () {
      expect(TitleSanitizer.sanitize('Spotify Family'), equals('Spotify Family'));
      expect(TitleSanitizer.sanitize('Abbonamento Netflix 4K'), equals('Abbonamento Netflix 4K'));
    });

    test('strips IBAN codes from titles', () {
      const input = 'Bonifico Affitto IT60X0542811101000000123456';
      expect(TitleSanitizer.sanitize(input), equals('Bonifico Affitto'));
    });

    test('strips monetary amounts in various currencies and formats', () {
      expect(
        TitleSanitizer.sanitize('Ricarica Iliad 50€ mensile'),
        equals('Ricarica Iliad mensile'),
      );
      expect(TitleSanitizer.sanitize('Amazon Prime 49,99 EUR'), equals('Amazon Prime'));
      expect(TitleSanitizer.sanitize(r'Payment for $120 gym fee'), equals('Payment for gym fee'));
    });

    test('strips credit card number patterns', () {
      const input = 'Payment 4111 2222 3333 4444 Gym';
      expect(TitleSanitizer.sanitize(input), equals('Payment Gym'));
    });

    test('strips emails and phone numbers', () {
      const input = 'Lease to john.doe@example.com +39 340 1234567';
      expect(TitleSanitizer.sanitize(input), equals('Lease to'));
    });
  });
}
