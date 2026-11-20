import 'dart:async';

import 'package:alnetto/features/home_widget/domain/home_widget_snapshot.dart';
import 'package:home_widget/home_widget.dart';

/// Contract abstracting communication with the native Home Screen Widget.
abstract interface class HomeWidgetService {
  /// Persists the [snapshot] to native shared preferences and prompts the widget to redraw.
  Future<void> updateSnapshot(HomeWidgetSnapshot snapshot);

  /// Retrieves the URI that launched the application from a widget click, if any.
  Future<Uri?> getInitiallyLaunchedUri();

  /// Stream emitting URIs when widget elements are tapped while the app is in background/foreground.
  Stream<Uri?> get widgetClickedStream;
}

/// Production implementation of [HomeWidgetService] backed by `package:home_widget`.
final class FlutterHomeWidgetService implements HomeWidgetService {
  /// Name of the Android widget receiver class.
  static const String androidWidgetName = 'AlNettoGlanceWidgetReceiver';

  /// Fully qualified class name for the Android widget receiver.
  static const String qualifiedAndroidWidgetName =
      'dev.tommasoscalici.alnetto.widget.AlNettoGlanceWidgetReceiver';

  bool _initialLaunchConsumed = false;

  @override
  Future<void> updateSnapshot(HomeWidgetSnapshot snapshot) async {
    try {
      for (final entry in snapshot.toWidgetData().entries) {
        final value = entry.value;
        if (value is String) {
          await HomeWidget.saveWidgetData<String>(entry.key, value);
        } else if (value is bool) {
          await HomeWidget.saveWidgetData<bool>(entry.key, value);
        } else if (value is int) {
          await HomeWidget.saveWidgetData<int>(entry.key, value);
        } else if (value is double) {
          await HomeWidget.saveWidgetData<double>(entry.key, value);
        }
      }

      await HomeWidget.updateWidget(
        name: androidWidgetName,
        androidName: androidWidgetName,
        qualifiedAndroidName: qualifiedAndroidWidgetName,
      );
    } on Exception catch (_) {
      // Gracefully ignore channel exceptions on unsupported platforms or headless test runners.
    }
  }

  @override
  Future<Uri?> getInitiallyLaunchedUri() async {
    if (_initialLaunchConsumed) return null;
    _initialLaunchConsumed = true;
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } on Exception catch (_) {
      return null;
    }
  }

  @override
  Stream<Uri?> get widgetClickedStream => HomeWidget.widgetClicked;
}
