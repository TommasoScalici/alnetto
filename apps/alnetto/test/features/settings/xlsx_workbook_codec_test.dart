import 'package:alnetto/features/settings/infrastructure/xlsx_workbook_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('XlsxWorkbookCodec', () {
    test('encodes and decodes multi-tab workbook with row contents', () {
      const summarySheet = XlsxSheet(
        name: 'Riepilogo',
        rows: [
          ['Parametro', 'Valore'],
          ['Totale Mensile', '120.50 EUR'],
          ['Budget', '300.00 EUR'],
        ],
      );

      const expensesSheet = XlsxSheet(
        name: 'Spese Ricorrenti',
        rows: [
          ['Titolo', 'Importo', 'Pilastro'],
          ['Spotify Family', '14.99', 'cat-subscriptions'],
          ['Assicurazione Auto & Moto', '450.00', 'cat-insurance'],
        ],
      );

      final bytes = XlsxWorkbookCodec.encode([summarySheet, expensesSheet]);
      expect(bytes, isNotEmpty);

      final decodedSheets = XlsxWorkbookCodec.decode(bytes);
      expect(decodedSheets.length, 2);

      expect(decodedSheets[0].name, 'Riepilogo');
      expect(decodedSheets[0].rows.length, 3);
      expect(decodedSheets[0].rows[0], ['Parametro', 'Valore']);
      expect(decodedSheets[0].rows[1], ['Totale Mensile', '120.50 EUR']);

      expect(decodedSheets[1].name, 'Spese Ricorrenti');
      expect(decodedSheets[1].rows.length, 3);
      expect(decodedSheets[1].rows[0], ['Titolo', 'Importo', 'Pilastro']);
      expect(decodedSheets[1].rows[2][0], 'Assicurazione Auto & Moto');
    });

    test('properly escapes and unescapes XML characters in cells', () {
      const sheet = XlsxSheet(
        name: 'Test Escape',
        rows: [
          ['Symbols', 'Quotes'],
          ['AT&T <Fiber> > 1Gbps', 'Special "quoted" & \'single\' test'],
        ],
      );

      final bytes = XlsxWorkbookCodec.encode([sheet]);
      final decoded = XlsxWorkbookCodec.decode(bytes);

      expect(decoded.first.rows[1][0], 'AT&T <Fiber> > 1Gbps');
      expect(decoded.first.rows[1][1], 'Special "quoted" & \'single\' test');
    });
  });
}
