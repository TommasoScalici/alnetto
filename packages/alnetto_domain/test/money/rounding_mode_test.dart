import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('roundDivision', () {
    test('throws ArgumentError on division by zero', () {
      expect(
        () => roundDivision(100, 0, RoundingMode.halfUp),
        throwsArgumentError,
      );
    });

    test('returns exact integer when remainder is zero', () {
      for (final mode in RoundingMode.values) {
        expect(roundDivision(100, 10, mode), 10);
        expect(roundDivision(-100, 10, mode), -10);
        expect(roundDivision(100, -10, mode), -10);
        expect(roundDivision(-100, -10, mode), 10);
        expect(roundDivision(0, 5, mode), 0);
      }
    });

    group('positive quotients', () {
      test('halfUp rounds equidistant fractions away from zero', () {
        // 5 / 2 = 2.5 -> 3
        expect(roundDivision(5, 2, RoundingMode.halfUp), 3);
        // 1 / 2 = 0.5 -> 1
        expect(roundDivision(1, 2, RoundingMode.halfUp), 1);
        // 4 / 3 = 1.333... -> 1
        expect(roundDivision(4, 3, RoundingMode.halfUp), 1);
        // 5 / 3 = 1.666... -> 2
        expect(roundDivision(5, 3, RoundingMode.halfUp), 2);
      });

      test('ceil rounds towards positive infinity', () {
        expect(roundDivision(5, 2, RoundingMode.ceil), 3);
        expect(roundDivision(4, 3, RoundingMode.ceil), 2);
        expect(roundDivision(1, 3, RoundingMode.ceil), 1);
      });

      test('floor rounds towards negative infinity', () {
        expect(roundDivision(5, 2, RoundingMode.floor), 2);
        expect(roundDivision(4, 3, RoundingMode.floor), 1);
        expect(roundDivision(5, 3, RoundingMode.floor), 1);
      });

      test('truncate rounds towards zero', () {
        expect(roundDivision(5, 2, RoundingMode.truncate), 2);
        expect(roundDivision(4, 3, RoundingMode.truncate), 1);
        expect(roundDivision(5, 3, RoundingMode.truncate), 1);
      });
    });

    group('negative quotients', () {
      test('halfUp rounds equidistant fractions away from zero', () {
        // -5 / 2 = -2.5 -> -3
        expect(roundDivision(-5, 2, RoundingMode.halfUp), -3);
        // 5 / -2 = -2.5 -> -3
        expect(roundDivision(5, -2, RoundingMode.halfUp), -3);
        // -4 / 3 = -1.333... -> -1
        expect(roundDivision(-4, 3, RoundingMode.halfUp), -1);
        // -5 / 3 = -1.666... -> -2
        expect(roundDivision(-5, 3, RoundingMode.halfUp), -2);
      });

      test('ceil rounds towards positive infinity', () {
        // -5 / 2 = -2.5 -> -2
        expect(roundDivision(-5, 2, RoundingMode.ceil), -2);
        expect(roundDivision(-4, 3, RoundingMode.ceil), -1);
      });

      test('floor rounds towards negative infinity', () {
        // -5 / 2 = -2.5 -> -3
        expect(roundDivision(-5, 2, RoundingMode.floor), -3);
        expect(roundDivision(-4, 3, RoundingMode.floor), -2);
      });

      test('truncate rounds towards zero', () {
        // -5 / 2 = -2.5 -> -2
        expect(roundDivision(-5, 2, RoundingMode.truncate), -2);
        expect(roundDivision(-4, 3, RoundingMode.truncate), -1);
      });
    });
  });
}
