import 'package:alnetto_domain/src/budget/dashboard_display_mode.dart';
import 'package:alnetto_domain/src/ids/user_profile_id.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:meta/meta.dart';

/// Subscription tier for an AlNetto user account.
enum SubscriptionTier {
  /// Free tier with local deterministic categorization and offline storage.
  free,

  /// PRO / Premium tier with Cloud AI, cloud sync, and advanced features.
  pro;

  /// Whether this tier includes PRO features.
  bool get isPro => this == pro;
}

/// Theme preference stored in the user profile.
enum ProfileThemeMode {
  /// Follows system brightness.
  system,

  /// Forces light theme.
  light,

  /// Forces dark theme.
  dark,
}

/// Domain entity representing a user profile (local guest or linked Google account).
@immutable
final class UserProfile {
  /// Creates a [UserProfile] instance.
  const UserProfile({
    required this.id,
    required this.isGuest,
    required this.tier,
    required this.themeMode,
    required this.cloudSyncEnabled,
    required this.createdAt,
    required this.updatedAt,
    this.notificationsEnabled = false,
    this.reminderDaysBefore = 1,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.dashboardDisplayMode = DashboardDisplayMode.accrual,
    this.upcomingWindowDays = defaultUpcomingWindowDays,
    this.email,
    this.displayName,
    this.photoUrl,
    this.baseMonthlyIncome,
    this.lastSyncedAt,
    this.analyticsConsent,
    this.crashlyticsConsent,
  }) : assert(
         analyticsConsent != true || crashlyticsConsent == true,
         'Enabling analytics consent requires crashlytics consent.',
       ),
       assert(
         upcomingWindowDays >= minUpcomingWindowDays && upcomingWindowDays <= maxUpcomingWindowDays,
         'upcomingWindowDays must be between $minUpcomingWindowDays and $maxUpcomingWindowDays.',
       );

  /// Factory creating an initial local guest user profile.
  factory UserProfile.guest({
    required UserProfileId id,
    required DateTime now,
    ProfileThemeMode themeMode = ProfileThemeMode.system,
    bool notificationsEnabled = false,
    int reminderDaysBefore = 1,
    int reminderHour = 9,
    int reminderMinute = 0,
    DashboardDisplayMode dashboardDisplayMode = DashboardDisplayMode.accrual,
    int upcomingWindowDays = defaultUpcomingWindowDays,
    Money? baseMonthlyIncome,
    bool? analyticsConsent,
    bool? crashlyticsConsent,
  }) {
    return UserProfile(
      id: id,
      isGuest: true,
      tier: SubscriptionTier.free,
      themeMode: themeMode,
      cloudSyncEnabled: false,
      notificationsEnabled: notificationsEnabled,
      reminderDaysBefore: reminderDaysBefore,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      dashboardDisplayMode: dashboardDisplayMode,
      upcomingWindowDays: upcomingWindowDays,
      baseMonthlyIncome: baseMonthlyIncome,
      analyticsConsent: analyticsConsent,
      crashlyticsConsent: crashlyticsConsent,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Default number of days included in the Dashboard upcoming expenses window.
  static const int defaultUpcomingWindowDays = 7;

  /// Minimum permitted value for [upcomingWindowDays].
  static const int minUpcomingWindowDays = 1;

  /// Maximum permitted value for [upcomingWindowDays].
  static const int maxUpcomingWindowDays = 90;

  /// Quick-select preset values exposed for [upcomingWindowDays].
  static const List<int> allowedUpcomingWindowPresets = [3, 7, 14, 30];

  /// Unique identifier (UUID for guest, Google UID for linked account).
  final UserProfileId id;

  /// Verified email address (populated when linked with Google).
  final String? email;

  /// Display name of the user.
  final String? displayName;

  /// Avatar image URL.
  final String? photoUrl;

  /// Whether this profile operates in offline-first guest mode.
  final bool isGuest;

  /// Current subscription tier (free or pro).
  final SubscriptionTier tier;

  /// Preferred application theme mode.
  final ProfileThemeMode themeMode;

  /// Whether cloud synchronization is enabled.
  final bool cloudSyncEnabled;

  /// Whether local upcoming deadline notifications are enabled globally.
  final bool notificationsEnabled;

  /// Days before the due date when the notification should be triggered (0..30).
  final int reminderDaysBefore;

  /// Hour of day (0..23) when the notification should be triggered.
  final int reminderHour;

  /// Minute of the hour (0..59) when the notification should be triggered.
  final int reminderMinute;

  /// Preferred calculation and display perspective for the dashboard.
  final DashboardDisplayMode dashboardDisplayMode;

  /// Number of days shown in the Dashboard upcoming expenses window (`1..90`).
  final int upcomingWindowDays;

  /// Default baseline monthly salary / income configured for this profile.
  final Money? baseMonthlyIncome;

  /// Monotonic timestamp of the last successful cloud synchronization.
  final DateTime? lastSyncedAt;

  /// Nullable tri-state GDPR consent for Firebase Analytics (`null` = unasked, `false` = denied, `true` = granted).
  final bool? analyticsConsent;

  /// Nullable tri-state GDPR consent for Firebase Crashlytics (`null` = unasked, `false` = denied, `true` = granted).
  final bool? crashlyticsConsent;

  /// Whether the user has already answered the telemetry consent prompt.
  bool get hasAnsweredTelemetryConsent => analyticsConsent != null && crashlyticsConsent != null;

  /// Timestamp when the profile was first created.
  final DateTime createdAt;

  /// Timestamp when the profile was last modified.
  final DateTime updatedAt;

  /// Returns a copy with updated telemetry consent flags while enforcing the
  /// invariant that enabling [analyticsConsent] implies [crashlyticsConsent].
  UserProfile withTelemetryConsent({bool? analyticsConsent, bool? crashlyticsConsent}) {
    final requestedAnalytics = analyticsConsent ?? this.analyticsConsent;
    final requestedCrashlytics = crashlyticsConsent ?? this.crashlyticsConsent;

    if (analyticsConsent == true) {
      return copyWith(analyticsConsent: true, crashlyticsConsent: true);
    }
    if (crashlyticsConsent == false) {
      return copyWith(
        analyticsConsent: requestedAnalytics == true ? false : requestedAnalytics,
        crashlyticsConsent: false,
      );
    }
    if (requestedAnalytics == true && requestedCrashlytics != true) {
      return copyWith(analyticsConsent: true, crashlyticsConsent: true);
    }
    return copyWith(analyticsConsent: requestedAnalytics, crashlyticsConsent: requestedCrashlytics);
  }

  /// Creates a copy with the given fields replaced.
  UserProfile copyWith({
    UserProfileId? id,
    String? email,
    bool clearEmail = false,
    String? displayName,
    bool clearDisplayName = false,
    String? photoUrl,
    bool clearPhotoUrl = false,
    bool? isGuest,
    SubscriptionTier? tier,
    ProfileThemeMode? themeMode,
    bool? cloudSyncEnabled,
    bool? notificationsEnabled,
    int? reminderDaysBefore,
    int? reminderHour,
    int? reminderMinute,
    DashboardDisplayMode? dashboardDisplayMode,
    int? upcomingWindowDays,
    Money? baseMonthlyIncome,
    bool clearBaseMonthlyIncome = false,
    DateTime? lastSyncedAt,
    bool clearLastSyncedAt = false,
    bool? analyticsConsent,
    bool clearAnalyticsConsent = false,
    bool? crashlyticsConsent,
    bool clearCrashlyticsConsent = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: clearEmail ? null : (email ?? this.email),
      displayName: clearDisplayName ? null : (displayName ?? this.displayName),
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      isGuest: isGuest ?? this.isGuest,
      tier: tier ?? this.tier,
      themeMode: themeMode ?? this.themeMode,
      cloudSyncEnabled: cloudSyncEnabled ?? this.cloudSyncEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      dashboardDisplayMode: dashboardDisplayMode ?? this.dashboardDisplayMode,
      upcomingWindowDays: upcomingWindowDays ?? this.upcomingWindowDays,
      baseMonthlyIncome: clearBaseMonthlyIncome
          ? null
          : (baseMonthlyIncome ?? this.baseMonthlyIncome),
      lastSyncedAt: clearLastSyncedAt ? null : (lastSyncedAt ?? this.lastSyncedAt),
      analyticsConsent: clearAnalyticsConsent ? null : (analyticsConsent ?? this.analyticsConsent),
      crashlyticsConsent: clearCrashlyticsConsent
          ? null
          : (crashlyticsConsent ?? this.crashlyticsConsent),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          id == other.id &&
          email == other.email &&
          displayName == other.displayName &&
          photoUrl == other.photoUrl &&
          isGuest == other.isGuest &&
          tier == other.tier &&
          themeMode == other.themeMode &&
          cloudSyncEnabled == other.cloudSyncEnabled &&
          notificationsEnabled == other.notificationsEnabled &&
          reminderDaysBefore == other.reminderDaysBefore &&
          reminderHour == other.reminderHour &&
          reminderMinute == other.reminderMinute &&
          dashboardDisplayMode == other.dashboardDisplayMode &&
          upcomingWindowDays == other.upcomingWindowDays &&
          baseMonthlyIncome == other.baseMonthlyIncome &&
          lastSyncedAt == other.lastSyncedAt &&
          analyticsConsent == other.analyticsConsent &&
          crashlyticsConsent == other.crashlyticsConsent &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hashAll([
    id,
    email,
    displayName,
    photoUrl,
    isGuest,
    tier,
    themeMode,
    cloudSyncEnabled,
    notificationsEnabled,
    reminderDaysBefore,
    reminderHour,
    reminderMinute,
    dashboardDisplayMode,
    upcomingWindowDays,
    baseMonthlyIncome,
    lastSyncedAt,
    analyticsConsent,
    crashlyticsConsent,
    createdAt,
    updatedAt,
  ]);

  @override
  String toString() =>
      'UserProfile(id: $id, email: $email, isGuest: $isGuest, tier: $tier, mode: $dashboardDisplayMode, upcomingWindowDays: $upcomingWindowDays, baseIncome: $baseMonthlyIncome, cloudSync: $cloudSyncEnabled, notifications: $notificationsEnabled, analyticsConsent: $analyticsConsent, crashlyticsConsent: $crashlyticsConsent)';
}
