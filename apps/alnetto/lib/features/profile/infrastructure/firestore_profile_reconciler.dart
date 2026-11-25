import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Reconciles remote Firestore root profile metadata into local persistence.
abstract final class FirestoreProfileReconciler {
  /// Parses a [SubscriptionTier] strictly, defaulting unknown values to [SubscriptionTier.free].
  static SubscriptionTier parseTier(Object? raw) {
    if (raw == SubscriptionTier.pro.name) {
      return SubscriptionTier.pro;
    }
    return SubscriptionTier.free;
  }

  /// Parses an optional ISO-8601 timestamp string.
  static DateTime? parseTimestamp(Object? raw) {
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  /// Returns `true` when [remoteUpdatedAt] is newer than [lastSyncedAt] or no prior sync ran.
  static bool isRemoteNewer(DateTime? remoteUpdatedAt, DateTime? lastSyncedAt) =>
      lastSyncedAt == null || (remoteUpdatedAt != null && remoteUpdatedAt.isAfter(lastSyncedAt));

  /// Reconciles authoritative tier and LWW root profile preferences into [dataStore].
  static Future<UserProfile> reconcileRemoteProfile({
    required AlNettoDataStore dataStore,
    required UserProfile effectiveProfile,
    required Map<String, Object?> remoteData,
    required SubscriptionTier remoteTier,
    required DateTime? lastSyncedAt,
    required DateTime now,
  }) async {
    var updated = effectiveProfile;
    var shouldSaveLocalProfile = false;
    final remoteUpdatedAt = parseTimestamp(remoteData['updated_at']);

    if (remoteTier != updated.tier) {
      updated = updated.copyWith(tier: remoteTier, cloudSyncEnabled: remoteTier.isPro);
      shouldSaveLocalProfile = true;
    }

    if (isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
      final remoteBaseIncomeMinor = remoteData['base_monthly_income_minor_units'] as int?;
      final remoteCurrencyCode =
          remoteData['base_monthly_income_currency_code'] as String? ?? 'EUR';
      final remoteDisplayModeStr = remoteData['dashboard_display_mode'] as String?;

      final remoteBaseIncome = remoteBaseIncomeMinor != null
          ? Money.fromCents(remoteBaseIncomeMinor, Currency.fromCode(remoteCurrencyCode))
          : null;
      final remoteDisplayMode = remoteDisplayModeStr == 'cashFlow'
          ? DashboardDisplayMode.cashFlow
          : DashboardDisplayMode.accrual;

      if (remoteBaseIncome != updated.baseMonthlyIncome) {
        await dataStore.incomes.setBaseIncome(remoteBaseIncome);
        updated = updated.copyWith(
          baseMonthlyIncome: remoteBaseIncome,
          clearBaseMonthlyIncome: remoteBaseIncome == null,
        );
        shouldSaveLocalProfile = true;
      }

      if (remoteDisplayMode != updated.dashboardDisplayMode) {
        updated = updated.copyWith(dashboardDisplayMode: remoteDisplayMode);
        shouldSaveLocalProfile = true;
      }

      final remoteNotificationsEnabled = remoteData['notifications_enabled'] as bool?;
      final remoteReminderDays = remoteData['reminder_days_before'] as int?;
      final remoteReminderHour = remoteData['reminder_hour'] as int?;
      final remoteReminderMinute = remoteData['reminder_minute'] as int?;

      if (remoteNotificationsEnabled != null &&
          remoteNotificationsEnabled != updated.notificationsEnabled) {
        updated = updated.copyWith(notificationsEnabled: remoteNotificationsEnabled);
        shouldSaveLocalProfile = true;
      }
      if (remoteReminderDays != null && remoteReminderDays != updated.reminderDaysBefore) {
        updated = updated.copyWith(reminderDaysBefore: remoteReminderDays);
        shouldSaveLocalProfile = true;
      }
      if (remoteReminderHour != null && remoteReminderHour != updated.reminderHour) {
        updated = updated.copyWith(reminderHour: remoteReminderHour);
        shouldSaveLocalProfile = true;
      }
      if (remoteReminderMinute != null && remoteReminderMinute != updated.reminderMinute) {
        updated = updated.copyWith(reminderMinute: remoteReminderMinute);
        shouldSaveLocalProfile = true;
      }
    }

    if (shouldSaveLocalProfile) {
      final localProfile = await dataStore.userProfiles.getProfile();
      if (localProfile != null) {
        await dataStore.userProfiles.saveProfile(
          localProfile.copyWith(
            tier: updated.tier,
            cloudSyncEnabled: updated.cloudSyncEnabled,
            dashboardDisplayMode: updated.dashboardDisplayMode,
            baseMonthlyIncome: updated.baseMonthlyIncome,
            clearBaseMonthlyIncome: updated.baseMonthlyIncome == null,
            notificationsEnabled: updated.notificationsEnabled,
            reminderDaysBefore: updated.reminderDaysBefore,
            reminderHour: updated.reminderHour,
            reminderMinute: updated.reminderMinute,
            updatedAt: now,
          ),
        );
      }
    }

    return updated;
  }
}
