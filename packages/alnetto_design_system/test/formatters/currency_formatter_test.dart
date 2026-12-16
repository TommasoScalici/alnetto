import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CurrencyFormatter', () {
    group('format', () {
      test('formats EUR in Italian locale with default symbol and grouping', () {
        const money = Money.fromCents(148550);
        final formatted = CurrencyFormatter.format(money, locale: 'it_IT');

        expect(formatted, contains('1.485,50'));
        expect(formatted, contains('€'));
      });

      test('formats EUR in US English locale', () {
        const money = Money.fromCents(148550);
        final formatted = CurrencyFormatter.format(money, locale: 'en_US');

        expect(formatted, '€1,485.50');
      });

      test('formats negative amounts correctly', () {
        const money = Money.fromCents(-148550);
        final formattedIt = CurrencyFormatter.format(money, locale: 'it_IT');
        final formattedEn = CurrencyFormatter.format(money, locale: 'en_US');

        expect(formattedIt, contains('-1.485,50'));
        expect(formattedEn, '-€1,485.50');
      });

      test('formats zero without negative sign', () {
        const money = Money.fromCents(0);
        final formatted = CurrencyFormatter.format(money, locale: 'it_IT');

        expect(formatted, contains('0,00'));
        expect(formatted, isNot(contains('-')));
      });

      test('formats 0-decimal currency (JPY)', () {
        const money = Money.fromCents(1500, Currency.jpy);
        final formattedIt = CurrencyFormatter.format(money, locale: 'it_IT');
        final formattedEn = CurrencyFormatter.format(money, locale: 'en_US');

        expect(formattedIt, contains('1.500'));
        expect(formattedIt, contains('¥'));
        expect(formattedIt, isNot(contains(',00')));

        expect(formattedEn, '¥1,500');
      });

      test('formats without symbol when includeSymbol is false', () {
        const money = Money.fromCents(148550);
        final formattedIt = CurrencyFormatter.format(money, locale: 'it_IT', includeSymbol: false);
        final formattedEn = CurrencyFormatter.format(money, locale: 'en_US', includeSymbol: false);

        expect(formattedIt, '1.485,50');
        expect(formattedEn, '1,485.50');
      });

      test('formats in compact mode', () {
        const money = Money.fromCents(150000);
        final formattedIt = CurrencyFormatter.format(money, locale: 'it_IT', compact: true);
        final formattedEn = CurrencyFormatter.format(money, locale: 'en_US', compact: true);

        expect(formattedIt, contains('K'));
        expect(formattedIt, contains('€'));
        expect(formattedEn, contains('K'));
        expect(formattedEn, contains('€'));
      });

      test('formats compact without symbol', () {
        const money = Money.fromCents(150000);
        final formatted = CurrencyFormatter.format(
          money,
          locale: 'en_US',
          compact: true,
          includeSymbol: false,
        );

        expect(formatted, '1.5K');
      });
    });

    group('formatCents', () {
      test('formats minor units directly matching format', () {
        final fromCents = CurrencyFormatter.formatCents(148550, locale: 'it_IT');
        final fromMoney = CurrencyFormatter.format(const Money.fromCents(148550), locale: 'it_IT');

        expect(fromCents, fromMoney);
      });
    });

    group('splitParts', () {
      test('splits positive EUR in Italian locale', () {
        const money = Money.fromCents(148550);
        final parts = CurrencyFormatter.splitParts(money, locale: 'it_IT');

        expect(parts.symbol, '€');
        expect(parts.integerPart, '1.485');
        expect(parts.signedIntegerPart, '1.485');
        expect(parts.decimalSeparator, ',');
        expect(parts.decimalDigits, '50');
        expect(parts.decimalPart, ',50');
        expect(parts.sign, '');
        expect(parts.isNegative, isFalse);
        expect(parts.isSymbolLeading, isFalse);
        expect(parts.prefix, '');
        expect(parts.suffix, contains('€'));
      });

      test('splits negative EUR in Italian locale', () {
        const money = Money.fromCents(-148550);
        final parts = CurrencyFormatter.splitParts(money, locale: 'it_IT');

        expect(parts.symbol, '€');
        expect(parts.integerPart, '1.485');
        expect(parts.signedIntegerPart, '-1.485');
        expect(parts.decimalSeparator, ',');
        expect(parts.decimalDigits, '50');
        expect(parts.decimalPart, ',50');
        expect(parts.sign, '-');
        expect(parts.isNegative, isTrue);
        expect(parts.prefix, '-');
        expect(parts.suffix, contains('€'));
      });

      test('splits EUR in English locale with leading symbol', () {
        const money = Money.fromCents(148550);
        final parts = CurrencyFormatter.splitParts(money, locale: 'en_US');

        expect(parts.symbol, '€');
        expect(parts.integerPart, '1,485');
        expect(parts.decimalSeparator, '.');
        expect(parts.decimalDigits, '50');
        expect(parts.decimalPart, '.50');
        expect(parts.isSymbolLeading, isTrue);
        expect(parts.prefix, '€');
        expect(parts.suffix, '');
      });

      test('splits negative EUR in English locale', () {
        const money = Money.fromCents(-148550);
        final parts = CurrencyFormatter.splitParts(money, locale: 'en_US');

        expect(parts.sign, '-');
        expect(parts.prefix, '-€');
        expect(parts.integerPart, '1,485');
        expect(parts.signedIntegerPart, '-1,485');
      });

      test('splits 0-decimal currency (JPY)', () {
        const money = Money.fromCents(1500, Currency.jpy);
        final parts = CurrencyFormatter.splitParts(money, locale: 'it_IT');

        expect(parts.symbol, '¥');
        expect(parts.integerPart, '1.500');
        expect(parts.decimalSeparator, isNull);
        expect(parts.decimalDigits, isNull);
        expect(parts.decimalPart, isNull);
      });

      test('supports destructuring via toRecord', () {
        const money = Money.fromCents(148550);
        final parts = CurrencyFormatter.splitParts(money, locale: 'it_IT');
        final (:symbol, :integerPart, :decimalPart) = parts.toRecord();

        expect(symbol, '€');
        expect(integerPart, '1.485');
        expect(decimalPart, ',50');
      });

      test('implements value equality, hashCode, and toString', () {
        const money = Money.fromCents(148550);
        final parts1 = CurrencyFormatter.splitParts(money, locale: 'it_IT');
        final parts2 = CurrencyFormatter.splitParts(money, locale: 'it_IT');

        expect(parts1, equals(parts2));
        expect(parts1.hashCode, equals(parts2.hashCode));
        expect(parts1.toString(), contains('CurrencyParts'));
      });
    });

    group('formatSemantics', () {
      test('formats accessibility description in Italian', () {
        const money = Money.fromCents(148550);
        final semantics = CurrencyFormatter.formatSemantics(money, locale: 'it_IT');

        expect(semantics, '1.485,50 euro');
      });

      test('formats accessibility description with unit suffix', () {
        const money = Money.fromCents(1299);
        final semantics = CurrencyFormatter.formatSemantics(
          money,
          locale: 'it_IT',
          unitSuffix: 'al mese',
        );

        expect(semantics, '12,99 euro al mese');
      });

      test('resolves English currency names for USD', () {
        const money = Money.fromCents(2500, Currency.usd);
        final semantics = CurrencyFormatter.formatSemantics(money, locale: 'en_US');

        expect(semantics, '25.00 dollars');
      });
    });

    group('parse & tryParse', () {
      test('parses Italian standard formatted string', () {
        final money = CurrencyFormatter.parse('1.485,50 €');
        expect(money.minorUnits, 148550);
        expect(money.currency, Currency.eur);
      });

      test('parses English standard formatted string', () {
        final money = CurrencyFormatter.parse('€1,485.50');
        expect(money.minorUnits, 148550);
      });

      test('parses plain unformatted numbers with comma or dot', () {
        expect(CurrencyFormatter.parse('1485,50').minorUnits, 148550);
        expect(CurrencyFormatter.parse('1485.50').minorUnits, 148550);
        expect(CurrencyFormatter.parse('1485,5').minorUnits, 148550);
        expect(CurrencyFormatter.parse('1485').minorUnits, 148500);
      });

      test('parses negative amounts and accounting brackets', () {
        expect(CurrencyFormatter.parse('-1485,50').minorUnits, -148550);
        expect(CurrencyFormatter.parse('-€1,485.50').minorUnits, -148550);
        expect(CurrencyFormatter.parse('(1485,50 €)').minorUnits, -148550);
        expect(CurrencyFormatter.parse('(10.00)').minorUnits, -1000);
      });

      test('parses fractional amounts without integer part', () {
        expect(CurrencyFormatter.parse(',50').minorUnits, 50);
        expect(CurrencyFormatter.parse('.50').minorUnits, 50);
        expect(CurrencyFormatter.parse('-,99').minorUnits, -99);
      });

      test('parses zero values', () {
        expect(CurrencyFormatter.parse('0').minorUnits, 0);
        expect(CurrencyFormatter.parse('0,00').minorUnits, 0);
        expect(CurrencyFormatter.parse('-0').minorUnits, 0);
      });

      test('handles non-breaking spaces and irregular spaces', () {
        expect(CurrencyFormatter.parse('  1 485,50 \u00A0 € ').minorUnits, 148550);
      });

      test('rounds extra fractional digits using halfUp', () {
        // 10.555 -> 10.56 -> 1056 cents
        expect(CurrencyFormatter.parse('10,555').minorUnits, 1056);
        // 10.554 -> 10.55 -> 1055 cents
        expect(CurrencyFormatter.parse('10,554').minorUnits, 1055);
      });

      test('parses 0-decimal currency (JPY)', () {
        final money = CurrencyFormatter.parse('1.500 ¥', currency: Currency.jpy, locale: 'it_IT');
        expect(money.minorUnits, 1500);
        expect(money.currency, Currency.jpy);
      });

      test('tryParse returns null on invalid input', () {
        expect(CurrencyFormatter.tryParse(null), isNull);
        expect(CurrencyFormatter.tryParse(''), isNull);
        expect(CurrencyFormatter.tryParse('   '), isNull);
        expect(CurrencyFormatter.tryParse('abc'), isNull);
        expect(CurrencyFormatter.tryParse('--10'), isNull);
        expect(CurrencyFormatter.tryParse('10,20,30'), isNull);
        expect(CurrencyFormatter.tryParse('92233720368547759'), isNull);
        expect(CurrencyFormatter.tryParse('9999999999999999999999'), isNull);
        expect(CurrencyFormatter.tryParse('92233720368547758,08'), isNull);
      });

      test('parse throws FormatException on invalid input', () {
        expect(() => CurrencyFormatter.parse('invalid'), throwsA(isA<FormatException>()));
      });

      test('parses 3-digit grouping symmetrically between en and it locales', () {
        expect(CurrencyFormatter.tryParse('2,500', locale: 'en')?.minorUnits, 250000);
        expect(CurrencyFormatter.tryParse('2,500', locale: 'en_US')?.minorUnits, 250000);
        expect(CurrencyFormatter.tryParse('1.500', locale: 'en')?.minorUnits, 150);
        expect(CurrencyFormatter.tryParse('1,500.25', locale: 'en_US')?.minorUnits, 150025);
        expect(CurrencyFormatter.tryParse('75,50', locale: 'en_US')?.minorUnits, 7550);

        expect(CurrencyFormatter.tryParse('1.500', locale: 'it')?.minorUnits, 150000);
        expect(CurrencyFormatter.tryParse('2,500', locale: 'it_IT')?.minorUnits, 250);
        expect(CurrencyFormatter.tryParse('1.500,25', locale: 'it_IT')?.minorUnits, 150025);
      });
    });

    group('parseCents & tryParseCents', () {
      test('converts strings directly to integer cents', () {
        expect(CurrencyFormatter.parseCents('14,99 €'), 1499);
        expect(CurrencyFormatter.tryParseCents('14,99 €'), 1499);
        expect(CurrencyFormatter.tryParseCents('invalid'), isNull);
      });
    });
  });
}
