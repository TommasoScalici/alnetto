import 'dart:async';
import 'dart:ui';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/router/app_router.dart';
import 'package:alnetto/features/home_widget/data/home_widget_service.dart';
import 'package:alnetto/features/home_widget/domain/home_widget_snapshot.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_widget_sync_coordinator.g.dart';

/// Container-scoped one-shot flag tracking whether the initial Home Widget
/// launch URI has already been consumed in the current app lifecycle.
@Riverpod(keepAlive: true)
class HomeWidgetInitialLaunchConsumed extends _$HomeWidgetInitialLaunchConsumed {
  bool _consumed = false;

  @override
  bool build() {
    _consumed = false;
    return false;
  }

  /// Marks the initial launch URI as consumed, returning `true` only once per container.
  bool tryConsume() {
    if (_consumed || state) return false;
    _consumed = true;
    // Defer Riverpod state notification until outside any calling provider's build().
    unawaited(
      Future<void>.microtask(() {
        if (ref.mounted) {
          state = true;
        }
      }),
    );
    return true;
  }
}

/// Coordinator synchronizing AlNetto financial state with the native Android Home Screen Widget.
@Riverpod(keepAlive: true)
class HomeWidgetSyncCoordinator extends _$HomeWidgetSyncCoordinator {
  StreamSubscription<Uri?>? _clickSubscription;
  Future<void> _syncChain = Future<void>.value();

  MonthlyIncome? _latestMonthlyIncome;
  List<Expense>? _latestExpenses;

  @override
  void build() {
    final homeWidgetService = ref.watch(homeWidgetServiceProvider);

    unawaited(_clickSubscription?.cancel());
    _clickSubscription = homeWidgetService.widgetClickedStream.listen((uri) {
      if (!ref.mounted || uri == null) return;
      _handleDeepLink(uri);
    });

    if (ref.read(homeWidgetInitialLaunchConsumedProvider.notifier).tryConsume()) {
      unawaited(_checkInitialLaunch(homeWidgetService));
    }

    var shouldSyncInitially = false;
    ref.listen(currentMonthlyIncomeProvider, (previous, next) {
      if (next.isLoading || !next.hasValue) return;
      _latestMonthlyIncome = next.value;
      if (previous != null) {
        _scheduleBackgroundSync();
      } else {
        shouldSyncInitially = true;
      }
    }, fireImmediately: true);

    ref.listen(expensesStreamProvider, (previous, next) {
      if (!next.hasValue) return;
      _latestExpenses = next.value;
      if (previous != null) {
        _scheduleBackgroundSync();
      } else {
        shouldSyncInitially = true;
      }
    }, fireImmediately: true);

    if (shouldSyncInitially) {
      _scheduleBackgroundSync();
    }

    ref.onDispose(() {
      unawaited(_clickSubscription?.cancel());
    });
  }

  Future<void> _checkInitialLaunch(HomeWidgetService service) async {
    try {
      final uri = await service.getInitiallyLaunchedUri();
      if (!ref.mounted || uri == null) return;
      _handleDeepLink(uri);
    } on Object {
      // Gracefully ignore platform channel errors during initial launch inspection.
    }
  }

  void _handleDeepLink(Uri uri) {
    if (uri.scheme != 'alnetto') return;

    final router = ref.read(appRouterProvider);

    // Matches alnetto://expenses/new or alnetto:///expenses/new
    if ((uri.host == 'expenses' && uri.pathSegments.contains('new')) ||
        uri.path == '/expenses/new') {
      router.go('/expenses/new');
      return;
    }

    // Matches alnetto://dashboard or alnetto:///dashboard
    if (uri.host == 'dashboard' || uri.path == '/dashboard') {
      router.go('/dashboard');
      return;
    }

    // Matches alnetto://expenses/:id or alnetto:///expenses/:id
    if (uri.host == 'expenses' && uri.pathSegments.isNotEmpty) {
      final expenseId = uri.pathSegments.first;
      if (expenseId != 'new') {
        router.go('/expenses/$expenseId');
        return;
      }
    }

    if (uri.path.startsWith('/expenses/')) {
      final segments = uri.pathSegments;
      if (segments.length >= 2 && segments.last != 'new') {
        router.go('/expenses/${segments.last}');
      }
    }
  }

  void _scheduleBackgroundSync() {
    unawaited(_syncSafe());
  }

  Future<void> _syncSafe() async {
    try {
      await syncHomeWidget();
    } on Object {
      // Background sync failures must never surface as unhandled async exceptions.
    }
  }

  /// Evaluates domain data and pushes a fresh [HomeWidgetSnapshot] to the platform service.
  Future<void> syncHomeWidget({
    List<Expense>? expensesOverride,
    MonthlyIncome? monthlyIncomeOverride,
    String? localeOverride,
  }) {
    final previous = _syncChain;
    Future<void> run() async {
      try {
        await previous;
      } on Object {
        // Prior sync errors must not block subsequent snapshots.
      }
      await _performSyncHomeWidget(
        expensesOverride: expensesOverride,
        monthlyIncomeOverride: monthlyIncomeOverride,
        localeOverride: localeOverride,
      );
    }

    final nextSync = run();
    _syncChain = nextSync;
    return nextSync;
  }

  Future<void> _performSyncHomeWidget({
    List<Expense>? expensesOverride,
    MonthlyIncome? monthlyIncomeOverride,
    String? localeOverride,
  }) async {
    if (!ref.mounted) return;

    final expenses =
        expensesOverride ??
        _latestExpenses ??
        await ref.read(expenseRepositoryProvider).getExpenses();
    if (!ref.mounted) return;

    final homeWidgetService = ref.read(homeWidgetServiceProvider);
    final clock = ref.read(clockProvider);
    final now = clock.now();
    final ym = YearMonth.fromDateTime(now);

    final platformLocale = PlatformDispatcher.instance.locale;
    final localeCode = localeOverride ?? (platformLocale.languageCode == 'it' ? 'it' : 'en');
    final l10n = lookupAppLocalizations(Locale(localeCode));

    final monthlyIncome =
        monthlyIncomeOverride ??
        _latestMonthlyIncome ??
        await ref.read(incomeRepositoryProvider).getMonthlyIncome(ym);
    if (!ref.mounted) return;

    final summary = MonthlyFinancialSummary.compute(
      expenses: expenses,
      mode: DashboardDisplayMode.accrual,
      evalDate: now,
      income: monthlyIncome,
    );

    final totalMonthly = summary.totalExpenses;
    final safeToSpendStatus = summary.safeToSpendStatus;

    final candidateExpenses = [
      for (final e in expenses)
        if (!e.isPausedAt(now) && !e.isEndedAt(now))
          (expense: e, nextDueDate: e.nextDueDate(from: now, includeToday: true)),
    ];

    final sortedCandidates = [
      for (final item in candidateExpenses)
        if (item.nextDueDate != null) item,
    ]..sort((a, b) => a.nextDueDate!.compareTo(b.nextDueDate!));

    final nextExpense = sortedCandidates.isNotEmpty ? sortedCandidates.first.expense : null;

    final snapshot = HomeWidgetSnapshot.fromDomain(
      totalMonthlyExpenses: totalMonthly,
      hasExpenses: expenses.isNotEmpty,
      locale: localeCode,
      l10n: l10n,
      now: now,
      monthlyIncome: monthlyIncome,
      safeToSpendStatus: safeToSpendStatus,
      nextExpense: nextExpense,
    );

    await homeWidgetService.updateSnapshot(snapshot);
  }
}
