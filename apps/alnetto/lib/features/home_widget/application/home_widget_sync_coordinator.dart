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

/// Coordinator synchronizing AlNetto financial state with the native Android Home Screen Widget.
@Riverpod(keepAlive: true)
class HomeWidgetSyncCoordinator extends _$HomeWidgetSyncCoordinator {
  StreamSubscription<Uri?>? _clickSubscription;

  Budget? _latestBudget;
  MonthlyIncome? _latestMonthlyIncome;
  List<Expense>? _latestExpenses;

  @override
  void build() {
    final homeWidgetService = ref.watch(homeWidgetServiceProvider);

    _clickSubscription = homeWidgetService.widgetClickedStream.listen((uri) {
      if (uri != null) {
        _handleDeepLink(uri);
      }
    });

    unawaited(_checkInitialLaunch(homeWidgetService));

    ref.listen(currentBudgetProvider, (previous, next) {
      _latestBudget = next.value;
      unawaited(syncHomeWidget());
    });

    ref.listen(currentMonthlyIncomeProvider, (previous, next) {
      _latestMonthlyIncome = next.value;
      unawaited(syncHomeWidget());
    });

    ref.listen(expensesStreamProvider, (previous, next) {
      _latestExpenses = next.value;
      unawaited(syncHomeWidget());
    });

    _latestBudget = ref.watch(currentBudgetProvider).value;
    _latestMonthlyIncome = ref.watch(currentMonthlyIncomeProvider).value;
    _latestExpenses = ref.watch(expensesStreamProvider).value;
    if (_latestExpenses != null) {
      unawaited(syncHomeWidget());
    }

    ref.onDispose(() {
      unawaited(_clickSubscription?.cancel());
    });
  }

  Future<void> _checkInitialLaunch(HomeWidgetService service) async {
    final uri = await service.getInitiallyLaunchedUri();
    if (uri != null) {
      _handleDeepLink(uri);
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

  /// Evaluates domain data and pushes a fresh [HomeWidgetSnapshot] to the platform service.
  Future<void> syncHomeWidget({
    List<Expense>? expensesOverride,
    Budget? budgetOverride,
    MonthlyIncome? monthlyIncomeOverride,
    String? localeOverride,
  }) async {
    final expenses =
        expensesOverride ??
        _latestExpenses ??
        await ref.read(expenseRepositoryProvider).getExpenses();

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

    final budget =
        budgetOverride ??
        _latestBudget ??
        await ref.read(budgetRepositoryProvider).getCurrentBudget();

    final currency = monthlyIncome.hasIncome
        ? monthlyIncome.effectiveIncome.currency
        : (budget?.monthlyLimit.currency ?? Currency.eur);

    final activeExpenses = [
      for (final e in expenses)
        if (e.isActiveAt(now)) e,
    ];

    final totalMonthly = activeExpenses.fold(
      Money.zero(currency),
      (sum, e) => sum + e.monthlyEquivalent,
    );

    SafeToSpendStatus? safeToSpendStatus;
    if (monthlyIncome.hasIncome) {
      safeToSpendStatus = SafeToSpendStatus.calculate(
        effectiveIncome: monthlyIncome.effectiveIncome,
        totalExpenses: totalMonthly,
      );
    }

    BudgetStatus? budgetStatus;
    if (budget != null) {
      budgetStatus = BudgetStatus.calculate(
        totalExpenses: totalMonthly,
        budgetLimit: budget.monthlyLimit,
      );
    }

    final candidateExpenses = [
      for (final e in expenses)
        if (!e.isPaused && !e.isEndedAt(now))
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
      activeBudget: budget,
      budgetStatus: budgetStatus,
      monthlyIncome: monthlyIncome,
      safeToSpendStatus: safeToSpendStatus,
      nextExpense: nextExpense,
    );

    await homeWidgetService.updateSnapshot(snapshot);
  }
}
