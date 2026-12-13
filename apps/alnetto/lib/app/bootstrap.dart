import 'dart:async';

import 'package:alnetto/firebase_options.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/widgets.dart';

/// Initializes core services, telemetry and error handlers before app launch.
Future<void> bootstrap({bool enableTelemetry = true}) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (enableTelemetry) {
    await initializeFirebaseTelemetry();
  }
}

/// Initializes Firebase and telemetry subsystems with isolated error handling so
/// offline-first startup never crashes on devices without Google Play Services.
@visibleForTesting
Future<void> initializeFirebaseTelemetry({
  Future<void> Function()? initializeApp,
  Future<void> Function()? configureAppCheck,
  Future<void> Function()? configureCrashlytics,
  Future<void> Function()? configureAnalytics,
}) async {
  try {
    await (initializeApp ?? _defaultInitializeFirebaseApp)();
  } on Object {
    // Keep Firebase.apps empty so composition-root providers fall back offline.
    return;
  }

  for (final step in [
    configureAppCheck ?? _configureAppCheck,
    configureCrashlytics ?? _configureCrashlytics,
    configureAnalytics ?? _configureAnalytics,
  ]) {
    try {
      await step();
    } on Object {
      // Continue offline-first startup on degraded or restricted GMS devices.
    }
  }
}

Future<void> _defaultInitializeFirebaseApp() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

/// Creates the production [AlNettoDataStore] backed by a private SQLite file via [driftDatabase].
AlNettoDataStore createProductionDataStore({Clock clock = const SystemClock()}) {
  final executor = driftDatabase(name: 'alnetto');
  return AlNettoDataStore.fromExecutor(executor, clock: clock);
}

/// Standard default categories populated upon first launch:
/// the 8 canonical system pillar categories strictly ordered alphabetically.
const List<Category> kDefaultInitialCategories = SystemCategories.all;

/// Seeds default categories into [repository] if missing.
///
/// Ensures all 8 canonical system pillar categories are present in persistence,
/// preserving any existing categories or custom user tags without overwriting.
Future<void> ensureDefaultCategoriesSeeded(
  CategoryRepository repository, {
  List<Category>? defaultCategories,
}) async {
  final existing = await repository.getCategories();
  final existingMap = {for (final c in existing) c.id: c};

  final categoriesToSeed = defaultCategories ?? kDefaultInitialCategories;
  for (final category in categoriesToSeed) {
    final current = existingMap[category.id];
    if (current == null) {
      await repository.saveCategory(category);
    } else if (SystemCategories.isSystem(category.id)) {
      // Reconcile canonical system metadata (name, iconKey, colorKey) across upgrades,
      // while preserving the user's isHidden toggle.
      if (current.name != category.name ||
          current.iconKey != category.iconKey ||
          current.colorKey != category.colorKey) {
        await repository.saveCategory(category.copyWith(isHidden: current.isHidden));
      }
    }
  }
}

/// Seeds a default guest [UserProfile] into [repository] if missing.
///
/// Ensures an offline-first guest profile is always present upon initial launch.
Future<UserProfile> ensureDefaultProfileSeeded(
  UserProfileRepository repository, {
  Clock clock = const SystemClock(),
}) async {
  final existing = await repository.getProfile();
  if (existing != null) {
    return existing;
  }

  final now = clock.now();
  final guestProfile = UserProfile.guest(id: UserProfileId.generate(clock), now: now);
  await repository.saveProfile(guestProfile);
  return guestProfile;
}

Future<void> _configureAppCheck() async {
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
  );
}

Future<void> _configureCrashlytics() async {
  // Keep Crashlytics disabled at boot until explicit user opt-in consent is loaded and applied.
  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);

  if (!kDebugMode) {
    // Wire fatal error handlers so they are ready once the user enables Crashlytics consent
    // (they remain inert while collection is disabled).
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

    // Pass all uncaught asynchronous errors to Crashlytics.
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(FirebaseCrashlytics.instance.recordError(error, stack, fatal: true));
      return true;
    };
  }
}

Future<void> _configureAnalytics() async {
  // Keep Analytics disabled at boot; collection requires explicit user opt-in consent.
  await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(false);
}
