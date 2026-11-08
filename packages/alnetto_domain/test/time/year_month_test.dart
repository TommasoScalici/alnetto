import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('YearMonth', () {
    test('constructs valid instances', () {
      final ym = YearMonth(2026, 11);
      expect(ym.year, equals(2026));
      expect(ym.month, equals(11));
      expect(ym.toString(), equals('2026-11'));
    });

    test('throws ArgumentError on invalid month', () {
      expect(() => YearMonth(2026, 0), throwsArgumentError);
      expect(() => YearMonth(2026, 13), throwsArgumentError);
    });

    test('fromDateTime extracts year and month correctly', () {
      final dt = DateTime(2025, 4, 18, 14, 30);
      final ym = YearMonth.fromDateTime(dt);
      expect(ym.year, equals(2025));
      expect(ym.month, equals(4));
    });

    test('parse and tryParse work on valid YYYY-MM strings', () {
      final ym = YearMonth.parse('2026-05');
      expect(ym.year, equals(2026));
      expect(ym.month, equals(5));

      final parsed = YearMonth.tryParse('2024-12');
      expect(parsed, isNotNull);
      expect(parsed!.year, equals(2024));
      expect(parsed.month, equals(12));
    });

    test('parse throws FormatException on invalid formats', () {
      expect(() => YearMonth.parse('invalid'), throwsFormatException);
      expect(() => YearMonth.parse('2026-13'), throwsFormatException);
      expect(() => YearMonth.parse('2026-00'), throwsFormatException);
      expect(() => YearMonth.parse('2026/05'), throwsFormatException);
      expect(YearMonth.tryParse(null), isNull);
      expect(YearMonth.tryParse('bad'), isNull);
    });

    test('toDateTime normalizes day and clamped bounds', () {
      final ym = YearMonth(2026, 2);
      final dt = ym.toDateTime(day: 15);
      expect(dt.year, equals(2026));
      expect(dt.month, equals(2));
      expect(dt.day, equals(15));

      final dtClamped = ym.toDateTime(day: 31);
      expect(dtClamped.day, equals(28)); // 2026 non-leap

      final dtUtc = ym.toDateTime(isUtc: true);
      expect(dtUtc.isUtc, isTrue);
    });

    test('next, previous, addMonths shift months correctly', () {
      final ym = YearMonth(2026, 12);
      expect(ym.next(), equals(YearMonth(2027, 1)));
      expect(ym.previous(), equals(YearMonth(2026, 11)));
      expect(ym.addMonths(2), equals(YearMonth(2027, 2)));
      expect(ym.addMonths(-14), equals(YearMonth(2025, 10)));
    });

    test('implements comparison operators and sorting correctly', () {
      final ym1 = YearMonth(2025, 12);
      final ym2 = YearMonth(2026, 1);
      final ym3 = YearMonth(2026, 11);

      expect(ym1 < ym2, isTrue);
      expect(ym2 < ym3, isTrue);
      expect(ym1 <= ym1, isTrue);
      expect(ym3 > ym2, isTrue);
      expect(ym3 >= ym3, isTrue);

      final list = [ym3, ym1, ym2]..sort();
      expect(list, equals([ym1, ym2, ym3]));
    });

    test('value equality and hashCode', () {
      final ymA = YearMonth(2026, 11);
      final ymB = YearMonth(2026, 11);
      final ymC = YearMonth(2026, 12);

      expect(ymA, equals(ymB));
      expect(ymA.hashCode, equals(ymB.hashCode));
      expect(ymA, isNot(equals(ymC)));
    });
  });
}
