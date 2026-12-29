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

  /// Purely reconciles authoritative tier and LWW root profile preferences in memory.
  static ({UserProfile profile, bool shouldSaveProfile, bool shouldUpdateBaseIncome})
  reconcileInMemory({
    required UserProfile effectiveProfile,
    required Map<String, Object?> remoteData,
    required SubscriptionTier remoteTier,
    required DateTime? lastSyncedAt,
  }) {
    var updated = effectiveProfile;
    var shouldSaveLocalProfile = false;
    var shouldUpdateBaseIncome = false;
    final remoteUpdatedAt = parseTimestamp(remoteData['updated_at']);

    if (remoteTier != updated.tier) {
      updated = updated.copyWith(tier: remoteTier, cloudSyncEnabled: remoteTier.isPro);
      shouldSaveLocalProfile = true;
    }

    final isFirstSync = lastSyncedAt == null;
    final isRemoteStrictlyNewer =
        remoteUpdatedAt != null &&
        remoteUpdatedAt.toUtc().isAfter(effectiveProfile.updatedAt.toUtc());

    if (isFirstSync || isRemoteStrictlyNewer) {
      final hasRemoteIncomeKey = remoteData.containsKey('base_monthly_income_minor_units');
      final remoteBaseIncomeMinor = remoteData['base_monthly_income_minor_units'] as int?;
      final remoteCurrencyCode =
          remoteData['base_monthly_income_currency_code'] as String? ?? 'EUR';
      final remoteDisplayModeStr = remoteData['dashboard_display_mode'] as String?;

      final remoteBaseIncome = remoteBaseIncomeMinor != null
          ? Money.fromCents(
              remoteBaseIncomeMinor,
              Currency.tryFromCode(remoteCurrencyCode) ?? Currency.eur,
            )
          : null;

      final shouldApplyIncome = isFirstSync
          ? remoteBaseIncome != null && remoteBaseIncome != updated.baseMonthlyIncome
          : hasRemoteIncomeKey && remoteBaseIncome != updated.baseMonthlyIncome;
      if (shouldApplyIncome) {
        shouldUpdateBaseIncome = true;
        updated = updated.copyWith(
          baseMonthlyIncome: remoteBaseIncome,
          clearBaseMonthlyIncome: remoteBaseIncome == null,
        );
        shouldSaveLocalProfile = true;
      }

      if (remoteDisplayModeStr != null) {
        final remoteDisplayMode = remoteDisplayModeStr == 'cashFlow'
            ? DashboardDisplayMode.cashFlow
            : DashboardDisplayMode.accrual;
        if (remoteDisplayMode != updated.dashboardDisplayMode) {
          updated = updated.copyWith(dashboardDisplayMode: remoteDisplayMode);
          shouldSaveLocalProfile = true;
        }
      }

      final remoteNotificationsEnabled = remoteData['notifications_enabled'] as bool?;
      final remoteReminderDays = remoteData['reminder_days_before'] as int?;
      final remoteReminderHour = remoteData['reminder_hour'] as int?;
      final remoteReminderMinute = remoteData['reminder_minute'] as int?;
      final remoteUpcomingWindowDays = remoteData['upcoming_window_days'] as int?;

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
      if (remoteUpcomingWindowDays != null &&
          remoteUpcomingWindowDays >= UserProfile.minUpcomingWindowDays &&
          remoteUpcomingWindowDays <= UserProfile.maxUpcomingWindowDays &&
          remoteUpcomingWindowDays != updated.upcomingWindowDays) {
        updated = updated.copyWith(upcomingWindowDays: remoteUpcomingWindowDays);
        shouldSaveLocalProfile = true;
      }

      if (isRemoteStrictlyNewer && remoteUpdatedAt.isAfter(updated.updatedAt)) {
        updated = updated.copyWith(updatedAt: remoteUpdatedAt);
      }
    }

    return (
      profile: updated,
      shouldSaveProfile: shouldSaveLocalProfile,
      shouldUpdateBaseIncome: shouldUpdateBaseIncome,
    );
  }

  /// Persists the reconciled profile and base income into [dataStore].
  static Future<void> applyReconciledProfile({
    required AlNettoDataStore dataStore,
    required ({UserProfile profile, bool shouldSaveProfile, bool shouldUpdateBaseIncome}) plan,
    required DateTime now,
  }) async {
    final localProfile = await dataStore.userProfiles.getProfile();
    if (localProfile != null && (localProfile.isGuest || localProfile.id != plan.profile.id)) {
      return;
    }

    if (plan.shouldUpdateBaseIncome) {
      await dataStore.incomes.setBaseIncome(plan.profile.baseMonthlyIncome);
    }

    if (plan.shouldSaveProfile && localProfile != null) {
      await dataStore.userProfiles.saveProfile(
        localProfile.copyWith(
          tier: plan.profile.tier,
          cloudSyncEnabled: plan.profile.cloudSyncEnabled,
          dashboardDisplayMode: plan.profile.dashboardDisplayMode,
          upcomingWindowDays: plan.profile.upcomingWindowDays,
          baseMonthlyIncome: plan.profile.baseMonthlyIncome,
          clearBaseMonthlyIncome: plan.profile.baseMonthlyIncome == null,
          notificationsEnabled: plan.profile.notificationsEnabled,
          reminderDaysBefore: plan.profile.reminderDaysBefore,
          reminderHour: plan.profile.reminderHour,
          reminderMinute: plan.profile.reminderMinute,
          updatedAt: plan.profile.updatedAt,
        ),
      );
    }
  }

  /// Reconciles authoritative tier and LWW root profile preferences into [dataStore].
  static Future<UserProfile> reconcileRemoteProfile({
    required AlNettoDataStore dataStore,
    required UserProfile effectiveProfile,
    required Map<String, Object?> remoteData,
    required SubscriptionTier remoteTier,
    required DateTime? lastSyncedAt,
    required DateTime now,
  }) async {
    final plan = reconcileInMemory(
      effectiveProfile: effectiveProfile,
      remoteData: remoteData,
      remoteTier: remoteTier,
      lastSyncedAt: lastSyncedAt,
    );
    await applyReconciledProfile(dataStore: dataStore, plan: plan, now: now);
    return plan.profile;
  }
}
