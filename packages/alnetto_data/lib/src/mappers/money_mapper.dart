import 'package:alnetto_domain/alnetto_domain.dart';

/// Pure mapping utilities between integer minor units, currency codes, and domain [Money].
abstract final class MoneyMapper {
  /// Converts [Money] to its constituent minor units and ISO 4217 currency code.
  static ({int minorUnits, String currencyCode}) toRowData(Money money) {
    return (minorUnits: money.minorUnits, currencyCode: money.currency.code);
  }

  /// Reconstructs a domain [Money] object from minor units and currency code.
  ///
  /// Throws [AppFailureException] with [StorageFailure] if the currency code
  /// is not recognized.
  static Money fromRowData(int minorUnits, String currencyCode) {
    final currency = Currency.tryFromCode(currencyCode);
    if (currency == null) {
      throw const AppFailureException(
        StorageFailure(operation: 'read', reason: 'Corrupt currency code in database.'),
      );
    }

    return Money.fromCents(minorUnits, currency);
  }
}
