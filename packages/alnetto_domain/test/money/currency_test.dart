import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Currency', () {
    test('predefined currencies have expected properties', () {
      expect(Currency.eur.code, 'EUR');
      expect(Currency.eur.symbol, '€');
      expect(Currency.eur.decimalDigits, 2);

      expect(Currency.usd.code, 'USD');
      expect(Currency.usd.symbol, r'$');

      expect(Currency.gbp.code, 'GBP');
      expect(Currency.gbp.symbol, '£');

      expect(Currency.chf.code, 'CHF');
      expect(Currency.chf.symbol, 'CHF');

      expect(Currency.values, equals([Currency.eur, Currency.usd, Currency.gbp, Currency.chf]));
    });

    test('supports value equality and hashCode', () {
      const jpy1 = Currency(code: 'JPY', symbol: '¥', decimalDigits: 0);
      const jpy2 = Currency(code: 'JPY', symbol: '¥', decimalDigits: 0);
      const usd = Currency.usd;

      expect(jpy1, equals(jpy2));
      expect(jpy1.hashCode, equals(jpy2.hashCode));
      expect(jpy1, isNot(equals(usd)));
    });

    test('toString returns the ISO 4217 code', () {
      expect(Currency.eur.toString(), 'EUR');
      expect(Currency.usd.toString(), 'USD');
    });

    test('asserts that currency code must be exactly 3 letters', () {
      expect(() => Currency(code: 'EU', symbol: '€'), throwsA(isA<AssertionError>()));
      expect(() => Currency(code: 'EURO', symbol: '€'), throwsA(isA<AssertionError>()));
    });

    group('fromCode and tryFromCode', () {
      test('tryFromCode returns matching currency case-insensitively with trimming', () {
        expect(Currency.tryFromCode('EUR'), equals(Currency.eur));
        expect(Currency.tryFromCode('  usd '), equals(Currency.usd));
        expect(Currency.tryFromCode('gbp'), equals(Currency.gbp));
        expect(Currency.tryFromCode('ChF'), equals(Currency.chf));
        expect(Currency.tryFromCode('UNKNOWN'), isNull);
        expect(Currency.tryFromCode(''), isNull);
      });

      test('fromCode returns matching currency or throws ArgumentError', () {
        expect(Currency.fromCode('EUR'), equals(Currency.eur));
        expect(Currency.fromCode('usd'), equals(Currency.usd));
        expect(() => Currency.fromCode('XYZ'), throwsArgumentError);
      });
    });
  });
}
