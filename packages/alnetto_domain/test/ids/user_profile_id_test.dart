import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('UserProfileId', () {
    test('creates UserProfileId and validates value equality and hashCode', () {
      const id1 = UserProfileId('usr_123');
      const id2 = UserProfileId('usr_123');
      const id3 = UserProfileId('usr_456');

      expect(id1, equals(id2));
      expect(id1.hashCode, equals(id2.hashCode));
      expect(id1, isNot(equals(id3)));
      expect(id1, isNot(equals('usr_123')));
      expect(id1.value, equals('usr_123'));
      expect(id1.toString(), equals('UserProfileId(usr_123)'));
    });

    test('UserProfileId.fromTrusted creates instance matching regular constructor', () {
      final trusted = UserProfileId.fromTrusted('usr_abc');
      expect(trusted.value, equals('usr_abc'));
      expect(trusted, equals(const UserProfileId('usr_abc')));
    });

    test('UserProfileId.generate uses provided clock timestamp', () {
      final fakeClock = FakeClock(DateTime.utc(2026, 6, 15, 12));
      final generated = UserProfileId.generate(fakeClock);

      expect(generated.value, equals('usr_${fakeClock.now().microsecondsSinceEpoch}'));

      final sysGenerated = UserProfileId.generate();
      expect(sysGenerated.value, startsWith('usr_'));
    });
  });
}
