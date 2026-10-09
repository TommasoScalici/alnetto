import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('DomainException', () {
    test('GenericDomainException formats message with base DomainException toString', () {
      const exception = GenericDomainException('Generic error');
      expect(exception.message, equals('Generic error'));
      expect(exception.toString(), equals('DomainException: Generic error'));
      expect(exception, isA<DomainException>());
    });

    test('CurrencyMismatchException formats message and retains codes', () {
      const exception = CurrencyMismatchException(expectedCode: 'EUR', actualCode: 'USD');

      expect(exception.expectedCode, 'EUR');
      expect(exception.actualCode, 'USD');
      expect(exception.message, 'Currency mismatch: expected EUR, but got USD.');
      expect(
        exception.toString(),
        'CurrencyMismatchException: '
        'Currency mismatch: expected EUR, but got USD.',
      );
      expect(exception, isA<DomainException>());
      expect(exception, isA<Exception>());
    });
  });
}
