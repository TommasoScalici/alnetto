import 'dart:async';

import 'package:alnetto/features/home_widget/domain/home_widget_snapshot.dart';
import 'package:home_widget/home_widget.dart';

/// Contract abstracting communication with the native Home Screen Widget.
abstract interface class HomeWidgetService {
  /// Persists the [snapshot] to native shared preferences and prompts the widget to redraw.
  Future<void> updateSnapshot(HomeWidgetSnapshot snapshot);

  /// Clears persisted financial snapshot keys from native shared preferences and refreshes the widget.
  Future<void> clearSnapshot();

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

  static const List<String> _snapshotKeys = [
    'has_budget',
    'has_expenses',
    'remaining_amount',
    'remaining_label',
    'total_expenses',
    'total_expenses_label',
    'budget_limit',
    'budget_limit_label',
    'spent_ratio',
    'spent_percentage',
    'budget_status',
    'budget_status_label',
    'has_next_expense',
    'next_expense_title',
    'next_expense_amount',
    'next_expense_due_date',
    'next_expense_id',
    'currency_symbol',
    'empty_expenses_label',
    'empty_budget_label',
    'add_expense_label',
    'updated_at_millis',
    'expenses_prefix',
    'next_due_label',
    'no_upcoming_expense_label',
    'mode_accrual_label',
    'mode_accrual_short_label',
    'mode_cash_flow_label',
    'mode_cash_flow_short_label',
    'cash_flow_remaining_amount',
    'cash_flow_total_expenses',
    'cash_flow_spent_ratio',
    'cash_flow_spent_percentage',
    'cash_flow_budget_status',
    'cash_flow_budget_status_label',
  ];

  @override
  Future<void> clearSnapshot() async {
    try {
      for (final key in _snapshotKeys) {
        await HomeWidget.saveWidgetData<Object?>(key, null);
      }
      await HomeWidget.updateWidget(
        name: androidWidgetName,
        androidName: androidWidgetName,
        qualifiedAndroidName: qualifiedAndroidWidgetName,
      );
    } on Object catch (_) {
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
