import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Adapter controlling runtime telemetry collection for Crashlytics and Analytics.
abstract interface class TelemetryConsentService {
  /// Applies persisted user consent flags to the underlying telemetry SDKs.
  Future<void> applyConsent({required bool crashlyticsEnabled, required bool analyticsEnabled});
}

/// Production [TelemetryConsentService] backed by Firebase Crashlytics and Firebase Analytics.
final class FirebaseTelemetryConsentService implements TelemetryConsentService {
  /// Creates a [FirebaseTelemetryConsentService].
  const FirebaseTelemetryConsentService();

  @override
  Future<void> applyConsent({
    required bool crashlyticsEnabled,
    required bool analyticsEnabled,
  }) async {
    if (Firebase.apps.isEmpty) return;

    if (kDebugMode) {
      // Keep telemetry disabled in debug builds to avoid polluting production data.
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(false);
      return;
    }

    final effectiveCrashlytics = crashlyticsEnabled || analyticsEnabled;
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(effectiveCrashlytics);
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(analyticsEnabled);
  }
}

/// In-memory fake [TelemetryConsentService] for unit tests and isolated previews.
final class FakeTelemetryConsentService implements TelemetryConsentService {
  /// Most recently applied Crashlytics collection state.
  bool crashlyticsEnabled = false;

  /// Most recently applied Analytics collection state.
  bool analyticsEnabled = false;

  /// History of all consent applications in chronological order.
  final List<({bool crashlyticsEnabled, bool analyticsEnabled})> applyCalls = [];

  @override
  Future<void> applyConsent({
    required bool crashlyticsEnabled,
    required bool analyticsEnabled,
  }) async {
    this.crashlyticsEnabled = crashlyticsEnabled || analyticsEnabled;
    this.analyticsEnabled = analyticsEnabled;
    applyCalls.add((
      crashlyticsEnabled: this.crashlyticsEnabled,
      analyticsEnabled: this.analyticsEnabled,
    ));
  }
}
