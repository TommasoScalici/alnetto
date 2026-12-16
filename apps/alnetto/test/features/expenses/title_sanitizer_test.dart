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

    test('strips spaced IBANs from titles', () {
      const input = 'Bonifico Affitto DE89 3704 0044 0532 0130 00 mensile';
      expect(TitleSanitizer.sanitize(input), equals('Bonifico Affitto mensile'));
    });

    test('strips foreign ISO 13616 IBANs, Codice Fiscale, and Partita IVA', () {
      expect(TitleSanitizer.sanitize('Rent GB29 NWBK 6016 1331 9268 19'), equals('Rent'));
      expect(TitleSanitizer.sanitize('Rent GB29NWBK60161331926819'), equals('Rent'));
      expect(TitleSanitizer.sanitize('Lease NL91ABNA0417164300'), equals('Lease'));
      expect(TitleSanitizer.sanitize('Sub BE68 5390 0754 7034'), equals('Sub'));
      expect(
        TitleSanitizer.sanitize('Consulenza rssmra85m01h501z P.IVA 01234567890'),
        equals('Consulenza'),
      );
      expect(TitleSanitizer.sanitize('Fattura Partita IVA: IT01234567890'), equals('Fattura'));
    });
  });

  group('TitleSanitizer.sanitizeTabularCell Unit Tests', () {
    test('preserves monetary amounts, symbols, and formatted numbers', () {
      expect(TitleSanitizer.sanitizeTabularCell('-17,99 €'), equals('-17,99 €'));
      expect(TitleSanitizer.sanitizeTabularCell(r'$14.99 USD'), equals(r'$14.99 USD'));
      expect(TitleSanitizer.sanitizeTabularCell('1.200,50 EUR'), equals('1.200,50 EUR'));
      expect(TitleSanitizer.sanitizeTabularCell('12.345.678,90'), equals('12.345.678,90'));
      expect(TitleSanitizer.sanitizeTabularCell('1499'), equals('1499'));
      expect(TitleSanitizer.sanitizeTabularCell('12345678'), equals('12345678'));
      expect(TitleSanitizer.sanitizeTabularCell('20261015'), equals('20261015'));
    });

    test('preserves ISO, slash, and dot dates and four-digit years', () {
      expect(TitleSanitizer.sanitizeTabularCell('2026-10-15'), equals('2026-10-15'));
      expect(TitleSanitizer.sanitizeTabularCell('15/10/2026'), equals('15/10/2026'));
      expect(TitleSanitizer.sanitizeTabularCell('15.10.2026'), equals('15.10.2026'));
    });

    test('strips PII while preserving adjacent amounts and dates', () {
      const input =
          'Affitto IT60X0542811101000000123456 john@example.com +39 340 1234567 -850,00 € 2026-10-01';
      expect(TitleSanitizer.sanitizeTabularCell(input), equals('Affitto -850,00 € 2026-10-01'));
    });

    test('strips CF, P.IVA, foreign IBANs, and international phones in tabular cells', () {
      const input =
          'Enel RSSMRA85M01H501Z IT01234567890 FR7630006000011234567890189 '
          '0039 340 123 4567 (02) 1234-5678 145,20 € 15/11/2026';
      expect(TitleSanitizer.sanitizeTabularCell(input), equals('Enel 145,20 € 15/11/2026'));
    });

    test('strips spaced IBANs and card numbers while collapsing pipes and newlines', () {
      const input =
          'Netflix | DE89 3704 0044 0532 0130 00\n'
          '4111 2222 3333 4444 3782-822463-10005   17.99 EUR';
      expect(TitleSanitizer.sanitizeTabularCell(input), equals('Netflix 17.99 EUR'));
    });
  });
}
