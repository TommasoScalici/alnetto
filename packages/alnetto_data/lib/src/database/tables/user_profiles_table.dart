import 'package:drift/drift.dart';

/// User profiles persistence table definition matching schema.dbml.
class UserProfiles extends Table {
  @override
  String get tableName => 'user_profiles';

  /// Stable unique identifier (UUID v4 for guest or Google UID).
  TextColumn get id => text()();

  /// Verified email address (nullable for guest).
  TextColumn get email => text().nullable()();

  /// User display name (nullable for guest).
  TextColumn get displayName => text().named('display_name').nullable()();

  /// Avatar photo URL (nullable for guest).
  TextColumn get photoUrl => text().named('photo_url').nullable()();

  /// Boolean flag: 1 (guest) or 0 (linked account).
  IntColumn get isGuest =>
      integer().named('is_guest').customConstraint('NOT NULL DEFAULT 1 CHECK(is_guest IN (0,1))')();

  /// Subscription tier: free | pro.
  TextColumn get tier =>
      text().customConstraint("NOT NULL DEFAULT 'free' CHECK(tier IN ('free', 'pro'))")();

  /// Theme preference: system | light | dark.
  TextColumn get themeMode => text()
      .named('theme_mode')
      .customConstraint(
        "NOT NULL DEFAULT 'system' CHECK(theme_mode IN ('system', 'light', 'dark'))",
      )();

  /// Boolean flag: 0 (disabled) or 1 (enabled).
  IntColumn get cloudSyncEnabled => integer()
      .named('cloud_sync_enabled')
      .customConstraint('NOT NULL DEFAULT 0 CHECK(cloud_sync_enabled IN (0,1))')();

  /// Boolean flag: 0 (disabled) or 1 (enabled).
  IntColumn get notificationsEnabled => integer()
      .named('notifications_enabled')
      .customConstraint('NOT NULL DEFAULT 0 CHECK(notifications_enabled IN (0,1))')();

  /// Days before due date (0..30).
  IntColumn get reminderDaysBefore => integer()
      .named('reminder_days_before')
      .customConstraint(
        'NOT NULL DEFAULT 1 CHECK(reminder_days_before >= 0 AND reminder_days_before <= 30)',
      )();

  /// Hour of day (0..23).
  IntColumn get reminderHour => integer()
      .named('reminder_hour')
      .customConstraint('NOT NULL DEFAULT 9 CHECK(reminder_hour >= 0 AND reminder_hour <= 23)')();

  /// Minute of hour (0..59).
  IntColumn get reminderMinute => integer()
      .named('reminder_minute')
      .customConstraint(
        'NOT NULL DEFAULT 0 CHECK(reminder_minute >= 0 AND reminder_minute <= 59)',
      )();

  /// Default monthly base salary in integer minor units (nullable).
  IntColumn get baseMonthlyIncomeMinorUnits => integer()
      .named('base_monthly_income_minor_units')
      .nullable()
      .customConstraint(
        'CHECK(base_monthly_income_minor_units IS NULL OR base_monthly_income_minor_units >= 0)',
      )();

  /// ISO 4217 currency code for [baseMonthlyIncomeMinorUnits] (defaults to EUR).
  TextColumn get baseMonthlyIncomeCurrencyCode => text()
      .named('base_monthly_income_currency_code')
      .customConstraint("NOT NULL DEFAULT 'EUR'")();

  /// Nullable tri-state GDPR consent for Firebase Analytics (`null` = unasked, 0 = denied, 1 = granted).
  IntColumn get analyticsConsent => integer()
      .named('analytics_consent')
      .nullable()
      .customConstraint('CHECK(analytics_consent IS NULL OR analytics_consent IN (0,1))')();

  /// Nullable tri-state GDPR consent for Firebase Crashlytics (`null` = unasked, 0 = denied, 1 = granted).
  IntColumn get crashlyticsConsent => integer()
      .named('crashlytics_consent')
      .nullable()
      .customConstraint('CHECK(crashlytics_consent IS NULL OR crashlytics_consent IN (0,1))')();

  /// Dashboard view perspective preference: accrual | cashFlow.
  TextColumn get dashboardDisplayMode => text()
      .named('dashboard_display_mode')
      .customConstraint(
        "NOT NULL DEFAULT 'accrual' CHECK(dashboard_display_mode IN ('accrual', 'cashFlow'))",
      )();

  /// Dashboard upcoming expenses window in days (1..90).
  IntColumn get upcomingWindowDays => integer()
      .named('upcoming_window_days')
      .customConstraint(
        'NOT NULL DEFAULT 7 CHECK(upcoming_window_days >= 1 AND upcoming_window_days <= 90)',
      )();

  /// RFC 3339 timestamp of last successful sync.
  TextColumn get lastSyncedAt => text().named('last_synced_at').nullable()();

  /// ISO-8601 creation timestamp.
  TextColumn get createdAt => text().named('created_at')();

  /// ISO-8601 update timestamp.
  TextColumn get updatedAt => text().named('updated_at')();

  @override
  Set<Column> get primaryKey => {id};
}
