import 'package:alnetto_domain/src/exceptions/domain_exception.dart';
import 'package:test/test.dart';

void main() {
  group('DomainException Tests', () {
    test('GenericDomainException formats toString correctly', () {
      const exception = GenericDomainException('Something unexpected happened in domain');
      expect(exception.message, equals('Something unexpected happened in domain'));
      expect(
        exception.toString(),
        equals('DomainException: Something unexpected happened in domain'),
      );
    });

    test('CurrencyMismatchException exposes codes and formats toString correctly', () {
      const exception = CurrencyMismatchException(expectedCode: 'EUR', actualCode: 'USD');
      expect(exception.expectedCode, equals('EUR'));
      expect(exception.actualCode, equals('USD'));
      expect(exception.message, equals('Currency mismatch: expected EUR, but got USD.'));
      expect(
        exception.toString(),
        equals('CurrencyMismatchException: Currency mismatch: expected EUR, but got USD.'),
      );
    });
  });
}
