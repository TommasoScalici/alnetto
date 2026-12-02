import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/analytics/application/analytics_controller.dart';
import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/expenses/application/expense_detail_controller.dart';
import 'package:alnetto/features/expenses/application/expenses_list_controller.dart';
import 'package:alnetto/features/home_widget/application/home_widget_sync_coordinator.dart';
import 'package:alnetto/features/settings/application/reminder_sync_coordinator.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'calendar_rollover_coordinator.g.dart';

/// Coordinator detecting calendar day and month rollovers on app resume and
/// invalidating date-sensitive providers and coordinators.
@Riverpod(keepAlive: true)
class CalendarRolloverCoordinator extends _$CalendarRolloverCoordinator {
  AppLifecycleListener? _lifecycleListener;

  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    _initLifecycleListener();

    ref.onDispose(() {
      _lifecycleListener?.dispose();
      _lifecycleListener = null;
    });

    return CalendarUtils.dateOnly(clock.now());
  }

  void _initLifecycleListener() {
    _lifecycleListener?.dispose();
    _lifecycleListener = null;
    try {
      _lifecycleListener = AppLifecycleListener(onStateChange: _handleLifecycleChange);
    } on Object {
      // In headless unit tests without a Flutter binding, lifecycle listener is omitted.
    }
  }

  void _handleLifecycleChange(AppLifecycleState lifecycleState) {
    if (lifecycleState == AppLifecycleState.resumed) {
      checkDateRollover();
    }
  }

  /// Checks whether the calendar date from [clockProvider] has changed since
  /// the last observed date, invalidating date- and month-sensitive providers.
  ///
  /// Returns `true` when a rollover was detected and processed.
  bool checkDateRollover() {
    if (!ref.mounted) return false;
    final currentDate = CalendarUtils.dateOnly(ref.read(clockProvider).now());
    if (currentDate == state) return false;

    state = currentDate;
    ref
      ..invalidate(currentMonthlyIncomeProvider)
      ..invalidate(dashboardControllerProvider)
      ..invalidate(analyticsControllerProvider)
      ..invalidate(expensesListControllerProvider)
      ..invalidate(expenseDetailControllerProvider);

    ref.read(reminderSyncCoordinatorProvider.notifier).refreshReminders();
    unawaited(
      ref
          .read(homeWidgetSyncCoordinatorProvider.notifier)
          .syncHomeWidget()
          .then<void>((_) {}, onError: (Object _) {}),
    );

    return true;
  }
}
