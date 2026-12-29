import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/mappers/monthly_income_override_mapper.dart';
import 'package:alnetto_data/src/mappers/user_profile_mapper.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('MonthlyIncomeOverrideMapper Error Hardening', () {
    test('maps valid row accurately', () {
      const row = db.MonthlyIncomeOverride(
        id: 'ovr-1',
        yearMonth: '2026-05',
        amountMinorUnits: 250000,
        currencyCode: 'EUR',
        notes: 'Bonus',
        createdAt: '2026-05-01T00:00:00.000Z',
        updatedAt: '2026-05-01T00:00:00.000Z',
      );

      final result = MonthlyIncomeOverrideMapper.toDomain(row);
      expect(result.id.value, equals('ovr-1'));
      expect(result.yearMonth, equals(YearMonth(2026, 5)));
      expect(result.amount, equals(const Money.fromCents(250000)));
      expect(result.notes, equals('Bonus'));
    });

    test('converts ArgumentError from corrupt currency or bounds to StorageFailure', () {
      const corruptRow = db.MonthlyIncomeOverride(
        id: 'secret-row-id',
        yearMonth: '2026-05',
        amountMinorUnits: -100,
        currencyCode: 'EUR',
        createdAt: '2026-05-01T00:00:00.000Z',
        updatedAt: '2026-05-01T00:00:00.000Z',
      );

      expect(
        () => MonthlyIncomeOverrideMapper.toDomain(corruptRow),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<StorageFailure>()
                .having((f) => f.operation, 'operation', 'read')
                .having(
                  (f) => f.reason,
                  'reason',
                  'Corrupt monthly income override row in database.',
                )
                .having((f) => f.reason, 'privacy', isNot(contains('secret-row-id')))
                .having((f) => f.cause, 'cause', isA<ArgumentError>()),
          ),
        ),
      );
    });

    test('converts FormatException from corrupt timestamp to StorageFailure', () {
      const corruptRow = db.MonthlyIncomeOverride(
        id: 'ovr-bad-date',
        yearMonth: '2026-05',
        amountMinorUnits: 10000,
        currencyCode: 'EUR',
        createdAt: 'not-a-timestamp',
        updatedAt: '2026-05-01T00:00:00.000Z',
      );

      expect(
        () => MonthlyIncomeOverrideMapper.toDomain(corruptRow),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<StorageFailure>()
                .having((f) => f.operation, 'operation', 'read')
                .having((f) => f.cause, 'cause', isA<FormatException>()),
          ),
        ),
      );
    });
  });

  group('UserProfileMapper Error Hardening', () {
    db.UserProfile validRow({
      String id = 'usr-1',
      String tier = 'free',
      String themeMode = 'system',
      int? baseMonthlyIncomeMinorUnits,
      String baseMonthlyIncomeCurrencyCode = 'EUR',
      int? analyticsConsent,
      int? crashlyticsConsent,
      int upcomingWindowDays = 7,
      String createdAt = '2026-05-01T00:00:00.000Z',
    }) {
      return db.UserProfile(
        id: id,
        isGuest: 1,
        tier: tier,
        themeMode: themeMode,
        cloudSyncEnabled: 0,
        notificationsEnabled: 0,
        reminderDaysBefore: 1,
        reminderHour: 9,
        reminderMinute: 0,
        baseMonthlyIncomeMinorUnits: baseMonthlyIncomeMinorUnits,
        baseMonthlyIncomeCurrencyCode: baseMonthlyIncomeCurrencyCode,
        analyticsConsent: analyticsConsent,
        crashlyticsConsent: crashlyticsConsent,
        dashboardDisplayMode: 'accrual',
        upcomingWindowDays: upcomingWindowDays,
        createdAt: createdAt,
        updatedAt: '2026-05-01T00:00:00.000Z',
      );
    }

    test('preserves non-EUR baseMonthlyIncome currency and normalizes telemetry consent', () {
      final usdRow = validRow(
        baseMonthlyIncomeMinorUnits: 320000,
        baseMonthlyIncomeCurrencyCode: 'USD',
        analyticsConsent: 1,
        crashlyticsConsent: 0,
        upcomingWindowDays: 14,
      );

      final domain = UserProfileMapper.toDomain(usdRow);
      expect(domain.baseMonthlyIncome, equals(const Money.fromCents(320000, Currency.usd)));
      expect(domain.analyticsConsent, isTrue);
      expect(domain.crashlyticsConsent, isTrue);
      expect(domain.upcomingWindowDays, equals(14));

      final companion = UserProfileMapper.toCompanion(domain, now: DateTime.utc(2026, 5));
      expect(companion.upcomingWindowDays.value, equals(14));
    });

    test('converts ArgumentError from invalid enum to StorageFailure without leaking details', () {
      final corruptRow = validRow(id: 'sensitive-profile-id', tier: 'invalid-tier');

      expect(
        () => UserProfileMapper.toDomain(corruptRow),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<StorageFailure>()
                .having((f) => f.operation, 'operation', 'read')
                .having((f) => f.reason, 'reason', 'Corrupt user profile row in database.')
                .having((f) => f.reason, 'privacy', isNot(contains('sensitive-profile-id')))
                .having((f) => f.cause, 'cause', isA<ArgumentError>()),
          ),
        ),
      );
    });

    test('converts ArgumentError from invalid themeMode enum to StorageFailure', () {
      final corruptRow = validRow(themeMode: 'neon-invalid');

      expect(
        () => UserProfileMapper.toDomain(corruptRow),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<StorageFailure>()
                .having((f) => f.operation, 'operation', 'read')
                .having((f) => f.cause, 'cause', isA<ArgumentError>()),
          ),
        ),
      );
    });

    test('converts FormatException from corrupt createdAt to StorageFailure', () {
      final corruptRow = validRow(createdAt: 'not-iso8601');

      expect(
        () => UserProfileMapper.toDomain(corruptRow),
        throwsA(
          isA<AppFailureException>().having(
            (e) => e.failure,
            'failure',
            isA<StorageFailure>()
                .having((f) => f.operation, 'operation', 'read')
                .having((f) => f.cause, 'cause', isA<FormatException>()),
          ),
        ),
      );
    });
  });
}
