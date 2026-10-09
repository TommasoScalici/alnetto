import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Result', () {
    test('Success holds value and exposes state getters', () {
      const result = Result<int>.success(42);

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.dataOrNull, equals(42));
      expect(result.failureOrNull, isNull);
      expect(result.toString(), equals('Success(42)'));
    });

    test('Failure holds failure and exposes state getters', () {
      const failure = EmptyFieldFailure(fieldName: 'title');
      const result = Result<int>.failure(failure);

      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.dataOrNull, isNull);
      expect(result.failureOrNull, equals(failure));
      expect(result.toString(), contains('EmptyFieldFailure'));
    });

    test('fold evaluates onSuccess for Success and onFailure for Failure', () {
      const success = Result<int>.success(10);
      const failure = Result<int>.failure(UnexpectedFailure(message: 'boom'));

      final successOutput = success.fold(
        onSuccess: (val) => 'val: $val',
        onFailure: (err) => 'err: ${err.debugMessage}',
      );
      final failureOutput = failure.fold(
        onSuccess: (val) => 'val: $val',
        onFailure: (err) => 'err: ${err.debugMessage}',
      );

      expect(successOutput, equals('val: 10'));
      expect(failureOutput, contains('boom'));
    });

    test('map transforms value when Success and preserves Failure', () {
      const success = Result<int>.success(5);
      const failure = Result<int>.failure(InvalidWeekdayFailure(attemptedWeekday: 9));

      final mappedSuccess = success.map((v) => v * 2);
      final mappedFailure = failure.map((v) => v * 2);

      expect(mappedSuccess, equals(const Result<int>.success(10)));
      expect(mappedFailure.isFailure, isTrue);
      expect(mappedFailure.failureOrNull, equals(const InvalidWeekdayFailure(attemptedWeekday: 9)));
    });

    test('flatMap chains computations and propagates failures', () {
      const success = Result<int>.success(5);
      const failure = Result<int>.failure(InvalidWeekdayFailure(attemptedWeekday: 9));

      final chainedSuccess = success.flatMap((v) => Result<String>.success('val_$v'));
      final chainedFailure = success.flatMap(
        (v) => const Result<String>.failure(EmptyFieldFailure(fieldName: 'chain')),
      );
      final propagatedFailure = failure.flatMap((v) => Result<String>.success('val_$v'));

      expect(chainedSuccess, equals(const Result<String>.success('val_5')));
      expect(
        chainedFailure,
        equals(const Result<String>.failure(EmptyFieldFailure(fieldName: 'chain'))),
      );
      expect(
        propagatedFailure,
        equals(const Result<String>.failure(InvalidWeekdayFailure(attemptedWeekday: 9))),
      );
    });

    test('supports equality and hashCode', () {
      const s1 = Result<String>.success('hello');
      const s2 = Result<String>.success('hello');
      const s3 = Result<String>.success('world');

      expect(s1, equals(s2));
      expect(s1.hashCode, equals(s2.hashCode));
      expect(s1, isNot(equals(s3)));

      const f1 = Result<String>.failure(InvalidMonthFailure(attemptedMonth: 15));
      const f2 = Result<String>.failure(InvalidMonthFailure(attemptedMonth: 15));
      const f3 = Result<String>.failure(InvalidMonthFailure(attemptedMonth: 20));

      expect(f1, equals(f2));
      expect(f1.hashCode, equals(f2.hashCode));
      expect(f1, isNot(equals(f3)));
      expect(s1, isNot(equals(f1)));
    });

    test('supports exhaustive switch pattern matching', () {
      const result = Result<String>.success('test');

      final description = switch (result) {
        Success(:final value) => 'Got: $value',
        Failure(:final failure) => 'Failed: ${failure.debugMessage}',
      };

      expect(description, equals('Got: test'));
    });
  });
}
