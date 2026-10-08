import 'dart:async';

import 'package:alnetto/firebase_options.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Initializes core services, telemetry and error handlers before app launch.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await _configureAppCheck();
  await _configureCrashlytics();
  await _configureAnalytics();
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
      unawaited(
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true),
      );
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
