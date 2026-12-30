import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Entry points from which the AlNetto PRO paywall / waitlist sheet can be opened.
enum ProPaywallSource {
  /// Opened from the "AlNetto PRO" menu item inside the profile bottom sheet.
  profileMenu('profile_menu'),

  /// Opened when a Guest or Free user toggles Cloud Sync.
  cloudSyncGate('cloud_sync_gate'),

  /// Opened from the AI Smart Import banner or PRO gate dialog.
  aiImportGate('ai_import_gate'),

  /// Opened when a Free user taps the expense icon badge to customize or remove it.
  expenseIconGate('expense_icon_gate');

  ProPaywallSource(this.analyticsKey);

  /// Stable telemetry & Firestore key identifying this entry point.
  final String analyticsKey;
}

/// Operating mode of the PRO paywall, supporting waitlist mode and Google Play Billing.
enum ProPaywallMode {
  /// Beta smoke-test waitlist collecting interest in `/pro_waitlist/{uid}`.
  waitlistSmokeTest,

  /// Future Google Play Billing subscription checkout.
  playBilling,
}

/// Snapshot of a user's persisted registration in `/pro_waitlist/{uid}`.
@immutable
final class ProWaitlistEntry {
  /// Creates a [ProWaitlistEntry].
  const ProWaitlistEntry({
    required this.userId,
    required this.email,
    required this.sources,
    required this.lastSource,
    required this.locale,
    required this.appVersion,
    this.displayName,
    this.createdAt,
    this.updatedAt,
  });

  /// Firebase user UID matching the document ID.
  final String userId;

  /// Verified email address for the PRO launch notification.
  final String email;

  /// Optional display name from Google SSO.
  final String? displayName;

  /// Deduplicated list of [ProPaywallSource.analyticsKey] entries that drove interest.
  final List<String> sources;

  /// Most recent [ProPaywallSource.analyticsKey] used.
  final String lastSource;

  /// Active UI language code when joining.
  final String locale;

  /// Application semantic version at registration time.
  final String appVersion;

  /// UTC timestamp of the first waitlist registration.
  final DateTime? createdAt;

  /// UTC timestamp of the most recent update.
  final DateTime? updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProWaitlistEntry &&
          other.userId == userId &&
          other.email == email &&
          other.displayName == displayName &&
          listEquals(other.sources, sources) &&
          other.lastSource == lastSource &&
          other.locale == locale &&
          other.appVersion == appVersion &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    userId,
    email,
    displayName,
    Object.hashAll(sources),
    lastSource,
    locale,
    appVersion,
    createdAt,
    updatedAt,
  );
}

/// Callback signature for logging analytics events.
typedef AnalyticsEventLogger = Future<void> Function(String name, Map<String, Object> parameters);

/// Contract for checking/joining the AlNetto PRO waitlist and recording paywall telemetry.
abstract interface class ProWaitlistService {
  /// Current paywall operating mode.
  ProPaywallMode get mode;

  /// Fetches an existing waitlist entry for [userId], or `null` if not registered.
  Future<ProWaitlistEntry?> fetchEntry({required String userId});

  /// Registers or updates [userId] in `/pro_waitlist/{uid}` idempotently.
  Future<ProWaitlistEntry> joinWaitlist({
    required String userId,
    required String email,
    required ProPaywallSource source,
    required String localeCode,
    required String appVersion,
    String? displayName,
  });

  /// Logs a `pro_paywall_viewed` analytics event for [source].
  Future<void> trackPaywallViewed({required ProPaywallSource source});

  /// Logs a `pro_waitlist_joined` analytics event for [source].
  Future<void> trackWaitlistJoined({required ProPaywallSource source});

  /// Removes [userId] from `/pro_waitlist/{uid}`.
  Future<void> leaveWaitlist({required String userId});
}

/// Production Cloud Firestore & Firebase Analytics implementation of [ProWaitlistService].
final class FirestoreProWaitlistService implements ProWaitlistService {
  /// Creates a [FirestoreProWaitlistService].
  FirestoreProWaitlistService({
    FirebaseFirestore? firestore,
    AnalyticsEventLogger? analyticsLogger,
    this.clock = const SystemClock(),
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _analyticsLogger = analyticsLogger ?? _defaultAnalyticsLogger;

  /// Firestore root collection storing PRO waitlist entries.
  static const String collectionName = 'pro_waitlist';

  /// Firebase Analytics event emitted when the PRO paywall opens.
  static const String eventPaywallViewed = 'pro_paywall_viewed';

  /// Firebase Analytics event emitted when a user joins the PRO waitlist.
  static const String eventWaitlistJoined = 'pro_waitlist_joined';

  final FirebaseFirestore _firestore;
  final AnalyticsEventLogger _analyticsLogger;

  /// Monotonic clock for deterministic UTC timestamps.
  final Clock clock;

  @override
  ProPaywallMode get mode => ProPaywallMode.waitlistSmokeTest;

  @override
  Future<ProWaitlistEntry?> fetchEntry({required String userId}) async {
    final snap = await _firestore.collection(collectionName).doc(userId).get();
    final data = snap.data();
    if (!snap.exists || data == null) return null;

    final rawSources = data['sources'];
    final sources = <String>[
      if (rawSources is List<Object?>)
        for (final item in rawSources)
          if (item is String && item.isNotEmpty) item,
    ];

    return ProWaitlistEntry(
      userId: data['uid'] as String? ?? userId,
      email: data['email'] as String? ?? '',
      displayName: data['display_name'] as String?,
      sources: List<String>.unmodifiable(sources),
      lastSource: data['last_source'] as String? ?? (sources.isNotEmpty ? sources.last : ''),
      locale: data['locale'] as String? ?? 'it',
      appVersion: data['app_version'] as String? ?? '',
      createdAt: _parseTimestamp(data['created_at']),
      updatedAt: _parseTimestamp(data['updated_at']),
    );
  }

  @override
  Future<ProWaitlistEntry> joinWaitlist({
    required String userId,
    required String email,
    required ProPaywallSource source,
    required String localeCode,
    required String appVersion,
    String? displayName,
  }) async {
    final docRef = _firestore.collection(collectionName).doc(userId);
    final existingSnap = await docRef.get();
    final existingData = existingSnap.data();

    final now = clock.now().toUtc();
    final nowIso = now.toIso8601String();
    final existingCreatedAt = existingData?['created_at'];
    final hasCreatedAt =
        existingSnap.exists && existingCreatedAt is String && existingCreatedAt.isNotEmpty;

    await docRef.set(<String, Object?>{
      'uid': userId,
      'email': email,
      'display_name': displayName,
      'sources': FieldValue.arrayUnion(<String>[source.analyticsKey]),
      'last_source': source.analyticsKey,
      'locale': localeCode,
      'app_version': appVersion,
      if (!hasCreatedAt) 'created_at': nowIso,
      'updated_at': nowIso,
    }, SetOptions(merge: true));

    if (!existingSnap.exists) {
      await trackWaitlistJoined(source: source);
    }

    final mergedSources = _mergeSources(existingData?['sources'], source.analyticsKey);
    final resolvedCreatedAt = hasCreatedAt ? (_parseTimestamp(existingCreatedAt) ?? now) : now;

    return ProWaitlistEntry(
      userId: userId,
      email: email,
      displayName: displayName,
      sources: List<String>.unmodifiable(mergedSources),
      lastSource: source.analyticsKey,
      locale: localeCode,
      appVersion: appVersion,
      createdAt: resolvedCreatedAt,
      updatedAt: now,
    );
  }

  @override
  Future<void> trackPaywallViewed({required ProPaywallSource source}) =>
      _safeLogEvent(eventPaywallViewed, <String, Object>{'source': source.analyticsKey});

  @override
  Future<void> trackWaitlistJoined({required ProPaywallSource source}) =>
      _safeLogEvent(eventWaitlistJoined, <String, Object>{'source': source.analyticsKey});

  @override
  Future<void> leaveWaitlist({required String userId}) async {
    await _firestore.collection(collectionName).doc(userId).delete();
  }

  Future<void> _safeLogEvent(String name, Map<String, Object> parameters) async {
    try {
      await _analyticsLogger(name, parameters);
    } on Object {
      // Telemetry failures must never disrupt UX.
    }
  }

  static Future<void> _defaultAnalyticsLogger(String name, Map<String, Object> parameters) async {
    if (Firebase.apps.isEmpty) return;
    await FirebaseAnalytics.instance.logEvent(name: name, parameters: parameters);
  }

  static DateTime? _parseTimestamp(Object? raw) => raw is String ? DateTime.tryParse(raw) : null;

  static List<String> _mergeSources(Object? existingRaw, String newKey) {
    final result = <String>[];
    if (existingRaw is List<Object?>) {
      for (final item in existingRaw) {
        if (item is String && item.isNotEmpty && !result.contains(item)) {
          result.add(item);
        }
      }
    }
    if (!result.contains(newKey)) {
      result.add(newKey);
    }
    return result;
  }
}

/// In-memory fake implementation of [ProWaitlistService] for tests and previews.
final class FakeProWaitlistService implements ProWaitlistService {
  /// Creates a [FakeProWaitlistService].
  FakeProWaitlistService({
    Map<String, ProWaitlistEntry>? initialEntries,
    this.clock = const SystemClock(),
    this.fetchError,
    this.joinError,
    this.leaveError,
  }) : _entries = {...?initialEntries};

  final Map<String, ProWaitlistEntry> _entries;

  /// Monotonic clock for deterministic timestamps.
  final Clock clock;

  /// Optional error thrown by [fetchEntry].
  Object? fetchError;

  /// Optional error thrown by [joinWaitlist].
  Object? joinError;

  /// Optional error thrown by [leaveWaitlist].
  Object? leaveError;

  /// Recorded `pro_paywall_viewed` sources.
  final List<ProPaywallSource> viewedSources = [];

  /// Recorded `pro_waitlist_joined` sources.
  final List<ProPaywallSource> joinedSources = [];

  /// Unmodifiable snapshot of stored waitlist entries keyed by user UID.
  Map<String, ProWaitlistEntry> get entries => Map.unmodifiable(_entries);

  @override
  ProPaywallMode get mode => ProPaywallMode.waitlistSmokeTest;

  @override
  Future<ProWaitlistEntry?> fetchEntry({required String userId}) async {
    if (fetchError != null) Error.throwWithStackTrace(fetchError!, StackTrace.current);
    return _entries[userId];
  }

  @override
  Future<ProWaitlistEntry> joinWaitlist({
    required String userId,
    required String email,
    required ProPaywallSource source,
    required String localeCode,
    required String appVersion,
    String? displayName,
  }) async {
    if (joinError != null) Error.throwWithStackTrace(joinError!, StackTrace.current);
    final now = clock.now().toUtc();
    final existing = _entries[userId];
    final merged = <String>[
      ...?existing?.sources,
      if (!(existing?.sources.contains(source.analyticsKey) ?? false)) source.analyticsKey,
    ];
    final entry = ProWaitlistEntry(
      userId: userId,
      email: email,
      displayName: displayName,
      sources: List<String>.unmodifiable(merged),
      lastSource: source.analyticsKey,
      locale: localeCode,
      appVersion: appVersion,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    _entries[userId] = entry;
    if (existing == null) {
      await trackWaitlistJoined(source: source);
    }
    return entry;
  }

  @override
  Future<void> trackPaywallViewed({required ProPaywallSource source}) async =>
      viewedSources.add(source);

  @override
  Future<void> trackWaitlistJoined({required ProPaywallSource source}) async =>
      joinedSources.add(source);

  @override
  Future<void> leaveWaitlist({required String userId}) async {
    if (leaveError != null) Error.throwWithStackTrace(leaveError!, StackTrace.current);
    _entries.remove(userId);
  }
}
