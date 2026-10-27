import 'package:alnetto/features/settings/infrastructure/csv_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CsvCodec', () {
    test('encodes and decodes simple rows with comma delimiter', () {
      final rows = [
        ['title', 'amount', 'category'],
        ['Spotify', '14.99', 'Subscriptions'],
        ['Netflix', '17.99', 'Subscriptions'],
      ];

      final encoded = CsvCodec.encode(rows, prependBom: false);
      expect(
        encoded,
        'title,amount,category\r\nSpotify,14.99,Subscriptions\r\nNetflix,17.99,Subscriptions',
      );

      final decoded = CsvCodec.decode(encoded);
      expect(decoded, rows);
    });

    test('prepends UTF-8 BOM when requested', () {
      final rows = [
        ['Titolo', 'Importo'],
        ['Caffè', '1.20'],
      ];

      final encoded = CsvCodec.encode(rows);
      expect(encoded.startsWith(CsvCodec.utf8Bom), isTrue);

      // Decoding strips the BOM transparently
      final decoded = CsvCodec.decode(encoded);
      expect(decoded, rows);
    });

    test('escapes cells containing delimiters, quotes, and newlines', () {
      final rows = [
        ['title', 'notes'],
        ['Enel Energia', 'Bolletta con "sconto", bimestrale\nseconda riga'],
        ['Affitto; Roma', 'Canone locazione'],
      ];

      final encoded = CsvCodec.encode(rows, prependBom: false);
      final decoded = CsvCodec.decode(encoded);

      expect(decoded.length, 3);
      expect(decoded[1][0], 'Enel Energia');
      expect(decoded[1][1], 'Bolletta con "sconto", bimestrale\nseconda riga');
      expect(decoded[2][0], 'Affitto; Roma');
      expect(decoded[2][1], 'Canone locazione');
    });

    test('auto-detects semicolon delimiter (European Excel format)', () {
      const csv = 'Titolo;Importo;Cadenza\r\nSpotify;14,99;Mensile\r\nNetflix;17,99;Mensile';
      final decoded = CsvCodec.decode(csv);

      expect(decoded.length, 3);
      expect(decoded[0], ['Titolo', 'Importo', 'Cadenza']);
      expect(decoded[1], ['Spotify', '14,99', 'Mensile']);
      expect(decoded[2], ['Netflix', '17,99', 'Mensile']);
    });

    test('handles empty or whitespace-only CSV input gracefully', () {
      expect(CsvCodec.decode(''), isEmpty);
      expect(CsvCodec.decode('   \n  \r\n  '), isEmpty);
    });
  });
}
