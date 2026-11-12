import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Money', () {
    test('constructors initialize minorUnits and currency correctly', () {
      const money = Money.fromCents(1550);
      expect(money.minorUnits, 1550);
      expect(money.currency, Currency.eur);

      const zero = Money.zero();
      expect(zero.minorUnits, 0);
      expect(zero.currency, Currency.eur);

      const dollarZero = Money.zero(Currency.usd);
      expect(dollarZero.minorUnits, 0);
      expect(dollarZero.currency, Currency.usd);

      expect(Money.maxAllowedMinorUnits, 99999999);
    });

    test('sign getters behave correctly', () {
      const positive = Money.fromCents(100);
      const negative = Money.fromCents(-100);
      const zero = Money.zero();

      expect(positive.isPositive, isTrue);
      expect(positive.isNegative, isFalse);
      expect(positive.isZero, isFalse);

      expect(negative.isPositive, isFalse);
      expect(negative.isNegative, isTrue);
      expect(negative.isNonNegative, isFalse);
      expect(negative.isZero, isFalse);

      expect(zero.isPositive, isFalse);
      expect(zero.isNegative, isFalse);
      expect(zero.isNonNegative, isTrue);
      expect(zero.isZero, isTrue);

      expect(positive.isNonNegative, isTrue);
    });

    test('abs returns absolute money amount', () {
      const negative = Money.fromCents(-2500);
      const positive = Money.fromCents(2500);

      expect(negative.abs(), equals(positive));
      expect(positive.abs(), equals(positive));
    });

    group('arithmetic operations', () {
      test('addition of matching currencies succeeds', () {
        const a = Money.fromCents(1500);
        const b = Money.fromCents(250);
        expect(a + b, equals(const Money.fromCents(1750)));
      });

      test('subtraction of matching currencies succeeds', () {
        const a = Money.fromCents(1500);
        const b = Money.fromCents(250);
        expect(a - b, equals(const Money.fromCents(1250)));
      });

      test('negation works properly', () {
        const a = Money.fromCents(500);
        final negated = -a;
        expect(negated, equals(const Money.fromCents(-500)));
        expect(-negated, equals(a));
      });

      test('multiplication by integer multiplier succeeds', () {
        const a = Money.fromCents(150);
        expect(a * 3, equals(const Money.fromCents(450)));
        expect(a * 0, equals(const Money.fromCents(0)));
        expect(a * -2, equals(const Money.fromCents(-300)));
      });

      test('division operator / uses halfUp rounding by default', () {
        const a = Money.fromCents(1000); // 10.00 EUR / 3 = 3.3333 -> 333 cents
        expect(a / 3, equals(const Money.fromCents(333)));

        const b = Money.fromCents(1000); // 10.00 EUR / 6 = 1.6666 -> 167 cents
        expect(b / 6, equals(const Money.fromCents(167)));

        const c = Money.fromCents(5); // 5 cents / 2 = 2.5 -> 3 cents
        expect(c / 2, equals(const Money.fromCents(3)));
      });

      test('dividedBy supports custom RoundingMode', () {
        const a = Money.fromCents(1000);
        expect(
          a.dividedBy(3, roundingMode: RoundingMode.floor),
          equals(const Money.fromCents(333)),
        );
        expect(a.dividedBy(3, roundingMode: RoundingMode.ceil), equals(const Money.fromCents(334)));
      });

      test('tabular matrix for division with all RoundingMode strategies', () {
        final cases = <(int cents, int divisor, RoundingMode mode, int expectedCents)>[
          (1000, 3, RoundingMode.halfUp, 333),
          (1000, 3, RoundingMode.floor, 333),
          (1000, 3, RoundingMode.ceil, 334),
          (1000, 3, RoundingMode.truncate, 333),
          (-1000, 3, RoundingMode.halfUp, -333),
          (-1000, 3, RoundingMode.floor, -334),
          (-1000, 3, RoundingMode.ceil, -333),
          (-1000, 3, RoundingMode.truncate, -333),
          (5, 2, RoundingMode.halfUp, 3),
          (-5, 2, RoundingMode.halfUp, -3),
          (7, 2, RoundingMode.floor, 3),
          (7, 2, RoundingMode.ceil, 4),
        ];

        for (final (cents, divisor, mode, expected) in cases) {
          final result = Money.fromCents(cents).dividedBy(divisor, roundingMode: mode);
          expect(
            result.minorUnits,
            equals(expected),
            reason: '$cents / $divisor with $mode should equal $expected',
          );
        }
      });

      test('division by zero throws ArgumentError', () {
        const a = Money.fromCents(100);
        expect(() => a / 0, throwsArgumentError);
        expect(() => a.dividedBy(0), throwsArgumentError);
      });
    });

    group('currency mismatch checks', () {
      const eur = Money.fromCents(100);
      const usd = Money.fromCents(100, Currency.usd);

      test('addition throws CurrencyMismatchException', () {
        expect(() => eur + usd, throwsA(isA<CurrencyMismatchException>()));
      });

      test('subtraction throws CurrencyMismatchException', () {
        expect(() => eur - usd, throwsA(isA<CurrencyMismatchException>()));
      });

      test('comparison throws CurrencyMismatchException', () {
        expect(() => eur < usd, throwsA(isA<CurrencyMismatchException>()));
        expect(() => eur > usd, throwsA(isA<CurrencyMismatchException>()));
        expect(() => eur <= usd, throwsA(isA<CurrencyMismatchException>()));
        expect(() => eur >= usd, throwsA(isA<CurrencyMismatchException>()));
        expect(() => eur.compareTo(usd), throwsA(isA<CurrencyMismatchException>()));
      });
    });

    group('comparisons and equality', () {
      test('compares amounts with same currency', () {
        const small = Money.fromCents(100);
        const large = Money.fromCents(500);
        const equalSmall = Money.fromCents(100);

        expect(small < large, isTrue);
        expect(large > small, isTrue);
        expect(small <= equalSmall, isTrue);
        expect(small >= equalSmall, isTrue);
        expect(small == equalSmall, isTrue);
        expect(small.compareTo(large), isNegative);
        expect(large.compareTo(small), isPositive);
        expect(small.compareTo(equalSmall), isZero);
      });

      test('equality and hashCode respect currency and minorUnits', () {
        const a = Money.fromCents(100);
        const b = Money.fromCents(100);
        const c = Money.fromCents(100, Currency.usd);
        const d = Money.fromCents(200);

        expect(a, equals(b));
        expect(a.hashCode, equals(b.hashCode));

        expect(a, isNot(equals(c)));
        expect(a, isNot(equals(d)));
      });

      test('toString returns debug representation with minor units', () {
        const a = Money.fromCents(1500);
        expect(a.toString(), 'Money(1500 minor units EUR)');
      });
    });
  });
}
