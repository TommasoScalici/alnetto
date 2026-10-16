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

      expect(Currency.values.length, 12);
      expect(
        Currency.values,
        equals([
          Currency.eur,
          Currency.usd,
          Currency.gbp,
          Currency.chf,
          Currency.cad,
          Currency.aud,
          Currency.jpy,
          Currency.sek,
          Currency.nok,
          Currency.dkk,
          Currency.pln,
          Currency.brl,
        ]),
      );
      expect(Currency.jpy.decimalDigits, 0);
    });

    test('supports value equality and hashCode', () {
      const nzd1 = Currency(code: 'NZD', symbol: r'NZ$');
      const nzd2 = Currency(code: 'NZD', symbol: r'NZ$');
      const usd = Currency.usd;

      expect(nzd1, equals(nzd2));
      expect(nzd1.hashCode, equals(nzd2.hashCode));
      expect(nzd1, isNot(equals(usd)));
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
        expect(Currency.tryFromCode('cad'), equals(Currency.cad));
        expect(Currency.tryFromCode('aud'), equals(Currency.aud));
        expect(Currency.tryFromCode('jpy'), equals(Currency.jpy));
        expect(Currency.tryFromCode('sek'), equals(Currency.sek));
        expect(Currency.tryFromCode('nok'), equals(Currency.nok));
        expect(Currency.tryFromCode('dkk'), equals(Currency.dkk));
        expect(Currency.tryFromCode('pln'), equals(Currency.pln));
        expect(Currency.tryFromCode('brl'), equals(Currency.brl));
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
