import 'package:alnetto_data/src/mappers/money_mapper.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('MoneyMapper', () {
    test('maps Money to minorUnits and currencyCode', () {
      const money = Money.fromCents(1250);
      final rowData = MoneyMapper.toRowData(money);

      expect(rowData.minorUnits, 1250);
      expect(rowData.currencyCode, 'EUR');
    });

    test('reconstructs Money across all supported ISO 4217 currencies', () {
      for (final currency in Currency.values) {
        final original = Money.fromCents(5000, currency);
        final rowData = MoneyMapper.toRowData(original);
        final restored = MoneyMapper.fromRowData(rowData.minorUnits, rowData.currencyCode);

        expect(restored, equals(original));
        expect(restored.currency, currency);
      }
    });

    test('reconstructs zero amount correctly', () {
      const zeroMoney = Money.zero(Currency.usd);
      final rowData = MoneyMapper.toRowData(zeroMoney);
      final restored = MoneyMapper.fromRowData(rowData.minorUnits, rowData.currencyCode);

      expect(restored, equals(zeroMoney));
      expect(restored.isZero, isTrue);
    });

    test('throws AppFailureException on unrecognized currency code', () {
      expect(
        () => MoneyMapper.fromRowData(1000, 'XYZ'),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<StorageFailure>().having(
              (f) => f.reason,
              'reason',
              contains('Corrupt currency code in database'),
            ),
          ),
        ),
      );
    });
  });
}
