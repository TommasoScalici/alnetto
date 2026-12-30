import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/mappers/date_mapper.dart';
import 'package:alnetto_data/src/mappers/money_mapper.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/drift.dart';

/// Pure mapping between domain [UserProfile] and Drift persistence entities.
abstract final class UserProfileMapper {
  /// Maps a domain [UserProfile] to a Drift [db.UserProfilesCompanion] for insertion.
  static db.UserProfilesCompanion toCompanion(UserProfile profile, {required DateTime now}) {
    final timestamp = DateMapper.toTimestampString(now);

    return db.UserProfilesCompanion(
      id: Value(profile.id.value),
      email: Value(profile.email),
      displayName: Value(profile.displayName),
      photoUrl: Value(profile.photoUrl),
      isGuest: Value(profile.isGuest ? 1 : 0),
      tier: Value(profile.tier.name),
      themeMode: Value(profile.themeMode.name),
      cloudSyncEnabled: Value(profile.cloudSyncEnabled ? 1 : 0),
      notificationsEnabled: Value(profile.notificationsEnabled ? 1 : 0),
      reminderDaysBefore: Value(profile.reminderDaysBefore),
      reminderHour: Value(profile.reminderHour),
      reminderMinute: Value(profile.reminderMinute),
      baseMonthlyIncomeMinorUnits: Value(profile.baseMonthlyIncome?.minorUnits),
      baseMonthlyIncomeCurrencyCode: Value(
        profile.baseMonthlyIncome?.currency.code ?? Currency.eur.code,
      ),
      analyticsConsent: Value(_boolToNullableInt(profile.analyticsConsent)),
      crashlyticsConsent: Value(_boolToNullableInt(profile.crashlyticsConsent)),
      dashboardDisplayMode: Value(profile.dashboardDisplayMode.name),
      upcomingWindowDays: Value(profile.upcomingWindowDays),
      lastSyncedAt: Value(
        profile.lastSyncedAt != null ? DateMapper.toTimestampString(profile.lastSyncedAt!) : null,
      ),
      createdAt: Value(DateMapper.toTimestampString(profile.createdAt)),
      updatedAt: Value(timestamp),
    );
  }

  /// Maps a domain [UserProfile] to a Drift update companion, preserving [existingCreatedAt].
  static db.UserProfilesCompanion toUpdateCompanion(
    UserProfile profile, {
    required DateTime now,
    String? existingCreatedAt,
  }) {
    final updateTimestamp = DateMapper.toTimestampString(now);

    return db.UserProfilesCompanion(
      id: Value(profile.id.value),
      email: Value(profile.email),
      displayName: Value(profile.displayName),
      photoUrl: Value(profile.photoUrl),
      isGuest: Value(profile.isGuest ? 1 : 0),
      tier: Value(profile.tier.name),
      themeMode: Value(profile.themeMode.name),
      cloudSyncEnabled: Value(profile.cloudSyncEnabled ? 1 : 0),
      notificationsEnabled: Value(profile.notificationsEnabled ? 1 : 0),
      reminderDaysBefore: Value(profile.reminderDaysBefore),
      reminderHour: Value(profile.reminderHour),
      reminderMinute: Value(profile.reminderMinute),
      baseMonthlyIncomeMinorUnits: Value(profile.baseMonthlyIncome?.minorUnits),
      baseMonthlyIncomeCurrencyCode: Value(
        profile.baseMonthlyIncome?.currency.code ?? Currency.eur.code,
      ),
      analyticsConsent: Value(_boolToNullableInt(profile.analyticsConsent)),
      crashlyticsConsent: Value(_boolToNullableInt(profile.crashlyticsConsent)),
      dashboardDisplayMode: Value(profile.dashboardDisplayMode.name),
      upcomingWindowDays: Value(profile.upcomingWindowDays),
      lastSyncedAt: Value(
        profile.lastSyncedAt != null ? DateMapper.toTimestampString(profile.lastSyncedAt!) : null,
      ),
      createdAt: existingCreatedAt != null ? Value(existingCreatedAt) : const Value.absent(),
      updatedAt: Value(updateTimestamp),
    );
  }

  /// Maps a Drift [db.UserProfile] row to a domain [UserProfile].
  static UserProfile toDomain(db.UserProfile row) {
    try {
      final tier = SubscriptionTier.values.byName(row.tier);
      final themeMode = ProfileThemeMode.values.byName(row.themeMode);
      final createdAt = DateTime.parse(row.createdAt);
      final updatedAt = DateTime.parse(row.updatedAt);
      final lastSyncedAt = row.lastSyncedAt != null ? DateTime.parse(row.lastSyncedAt!) : null;
      final analyticsConsent = _nullableIntToBool(row.analyticsConsent);
      final rawCrashlyticsConsent = _nullableIntToBool(row.crashlyticsConsent);
      // Normalize invariant on read so a manually edited/corrupt row cannot break construction.
      final crashlyticsConsent = analyticsConsent == true ? true : rawCrashlyticsConsent;

      final dashboardDisplayMode = row.dashboardDisplayMode == 'cashFlow'
          ? DashboardDisplayMode.cashFlow
          : DashboardDisplayMode.accrual;
      final upcomingWindowDays = row.upcomingWindowDays.clamp(
        UserProfile.minUpcomingWindowDays,
        UserProfile.maxUpcomingWindowDays,
      );

      return UserProfile(
        id: UserProfileId.fromTrusted(row.id),
        email: row.email,
        displayName: row.displayName,
        photoUrl: row.photoUrl,
        isGuest: row.isGuest == 1,
        tier: tier,
        themeMode: themeMode,
        cloudSyncEnabled: row.cloudSyncEnabled == 1,
        notificationsEnabled: row.notificationsEnabled == 1,
        reminderDaysBefore: row.reminderDaysBefore,
        reminderHour: row.reminderHour,
        reminderMinute: row.reminderMinute,
        dashboardDisplayMode: dashboardDisplayMode,
        upcomingWindowDays: upcomingWindowDays,
        baseMonthlyIncome: row.baseMonthlyIncomeMinorUnits != null
            ? MoneyMapper.fromRowData(
                row.baseMonthlyIncomeMinorUnits!,
                row.baseMonthlyIncomeCurrencyCode,
              )
            : null,
        lastSyncedAt: lastSyncedAt,
        analyticsConsent: analyticsConsent,
        crashlyticsConsent: crashlyticsConsent,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
    } on Object catch (error) {
      throw AppFailureException(
        StorageFailure(
          operation: 'read',
          reason: 'Corrupt user profile row in database.',
          cause: error,
        ),
      );
    }
  }

  static int? _boolToNullableInt(bool? value) => switch (value) {
    true => 1,
    false => 0,
    null => null,
  };

  static bool? _nullableIntToBool(int? value) => switch (value) {
    1 => true,
    0 => false,
    _ => null,
  };
}
