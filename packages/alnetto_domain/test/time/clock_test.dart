import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Clock', () {
    test('SystemClock delegates to DateTime.now', () {
      const clock = SystemClock();
      final before = DateTime.now();
      final clockNow = clock.now();
      final after = DateTime.now();

      expect(clockNow.isAfter(before) || clockNow.isAtSameMomentAs(before), isTrue);
      expect(clockNow.isBefore(after) || clockNow.isAtSameMomentAs(after), isTrue);
    });

    test('FixedClock returns immutable fixed point in time', () {
      final fixed = DateTime.utc(2026, 3, 15, 10, 30);
      final clock = FixedClock(fixed);

      expect(clock.now(), equals(fixed));
      expect(clock.fixedTime, equals(fixed));
    });

    group('FakeClock', () {
      test('initializes with current time and updates via field', () {
        final initial = DateTime.utc(2026, 5, 10);
        final clock = FakeClock(initial);

        expect(clock.now(), equals(initial));
        expect(clock.current, equals(initial));

        final updated = DateTime.utc(2026, 6, 15);
        clock.current = updated;
        expect(clock.now(), equals(updated));
        expect(clock.current, equals(updated));
      });

      test('advance moves clock forward', () {
        final initial = DateTime.utc(2026, 5, 10, 12);
        final clock = FakeClock(initial)..advance(const Duration(hours: 4));
        expect(clock.now(), equals(DateTime.utc(2026, 5, 10, 16)));

        clock.advance(const Duration(days: 2));
        expect(clock.now(), equals(DateTime.utc(2026, 5, 12, 16)));
      });

      test('rewind moves clock backward', () {
        final initial = DateTime.utc(2026, 5, 10);
        final clock = FakeClock(initial)..rewind(const Duration(days: 5));
        expect(clock.now(), equals(DateTime.utc(2026, 5, 5)));
      });
    });
  });
}
