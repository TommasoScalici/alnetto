import 'package:alnetto_data/src/database/app_database.dart' as db;
import 'package:alnetto_data/src/mappers/date_mapper.dart';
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
      dashboardDisplayMode: Value(profile.dashboardDisplayMode.name),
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
      dashboardDisplayMode: Value(profile.dashboardDisplayMode.name),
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

      final dashboardDisplayMode = row.dashboardDisplayMode == 'cashFlow'
          ? DashboardDisplayMode.cashFlow
          : DashboardDisplayMode.accrual;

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
        baseMonthlyIncome: row.baseMonthlyIncomeMinorUnits != null
            ? Money.fromCents(row.baseMonthlyIncomeMinorUnits!)
            : null,
        lastSyncedAt: lastSyncedAt,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
    } on Exception catch (error) {
      throw AppFailureException(
        StorageFailure(
          operation: 'read',
          reason: 'Failed to map user profile from database row (id: ${row.id}): $error',
          cause: error,
        ),
      );
    }
  }
}
