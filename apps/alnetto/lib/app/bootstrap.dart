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
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

    await _configureAppCheck();
    await _configureCrashlytics();
    await _configureAnalytics();
  }
}

/// Creates the production [AlNettoDataStore] backed by a private SQLite file via [driftDatabase].
AlNettoDataStore createProductionDataStore({Clock clock = const SystemClock()}) {
  final executor = driftDatabase(name: 'alnetto');
  return AlNettoDataStore.fromExecutor(executor, clock: clock);
}

/// Standard default categories populated upon first launch.
final List<Category> kDefaultInitialCategories = List.unmodifiable([
  Category(
    id: const CategoryId.fromTrusted('cat-housing'),
    name: 'Casa',
    iconKey: 'home',
    colorKey: 'emerald',
  ),
  Category(
    id: const CategoryId.fromTrusted('cat-subscriptions'),
    name: 'Abbonamenti',
    iconKey: 'subscriptions',
    colorKey: 'indigo',
  ),
  Category(
    id: const CategoryId.fromTrusted('cat-utilities'),
    name: 'Utenze',
    iconKey: 'bolt',
    colorKey: 'cyan',
  ),
  Category(
    id: const CategoryId.fromTrusted('cat-transport'),
    name: 'Trasporti',
    iconKey: 'directions_car',
    colorKey: 'amber',
  ),
  Category(
    id: const CategoryId.fromTrusted('cat-mortgage'),
    name: 'Mutuo',
    iconKey: 'account_balance',
    colorKey: 'blue',
  ),
  Category(
    id: const CategoryId.fromTrusted('cat-fitness'),
    name: 'Fitness',
    iconKey: 'fitness_center',
    colorKey: 'rose',
  ),
]);

/// Seeds default categories into [repository] if the store contains no categories.
///
/// This operation is completely idempotent: if any category already exists,
/// no insertions are performed.
Future<void> ensureDefaultCategoriesSeeded(
  CategoryRepository repository, {
  List<Category>? defaultCategories,
}) async {
  final existing = await repository.getCategories();
  if (existing.isNotEmpty) {
    return;
  }

  final categoriesToSeed = defaultCategories ?? kDefaultInitialCategories;
  for (final category in categoriesToSeed) {
    await repository.saveCategory(category);
  }
}

Future<void> _configureAppCheck() async {
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
  );
}

Future<void> _configureCrashlytics() async {
  if (kDebugMode) {
    // In debug mode, disable Crashlytics collection to prevent polluting logs.
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
  } else {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);

    // Pass all uncaught Flutter framework errors to Crashlytics.
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

    // Pass all uncaught asynchronous errors to Crashlytics.
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(FirebaseCrashlytics.instance.recordError(error, stack, fatal: true));
      return true;
    };
  }
}

Future<void> _configureAnalytics() async {
  if (kDebugMode) {
    // Disable analytics tracking in debug to prevent test data pollution.
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(false);
  } else {
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
  }
}
