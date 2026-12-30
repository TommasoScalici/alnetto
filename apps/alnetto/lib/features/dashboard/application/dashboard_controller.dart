import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/dashboard/application/active_dashboard_display_mode.dart';
import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dashboard_controller.g.dart';

/// Controller providing reactive state and actions for the Dashboard screen.
@riverpod
class DashboardController extends _$DashboardController {
  DateTime? _selectedDate;
  DashboardDisplayMode _displayMode = DashboardDisplayMode.accrual;
  int _upcomingWindowDays = UserProfile.defaultUpcomingWindowDays;
  int? _windowUserOverride;
  MonthlyIncome? _latestIncome;
  List<Expense> _latestExpenses = const [];
  List<Category> _latestCategories = const [];
  bool _hasIncome = false;
  bool _hasExpenses = false;
  bool _hasCategories = false;
  StreamController<DashboardState>? _controller;
  StreamSubscription<MonthlyIncome>? _subIncome;

  @override
  Stream<DashboardState> build() {
    _selectedDate = null;
    _hasIncome = false;
    _hasExpenses = false;
    _hasCategories = false;

    final incomeRepo = ref.watch(incomeRepositoryProvider);
    final expenseRepo = ref.watch(expenseRepositoryProvider);
    final categoryRepo = ref.watch(categoryRepositoryProvider);
    final clock = ref.watch(clockProvider);
    final now = clock.now();

    _displayMode = ref.read(activeDashboardDisplayModeProvider);
    ref.listen<DashboardDisplayMode>(activeDashboardDisplayModeProvider, (previous, next) {
      if (_displayMode != next) {
        _displayMode = next;
        _emitIfReady(clock);
      }
    });

    final initialProfile = ref.read(currentProfileProvider).asData?.value;
    _upcomingWindowDays =
        _windowUserOverride ??
        initialProfile?.upcomingWindowDays ??
        UserProfile.defaultUpcomingWindowDays;
    ref.listen<AsyncValue<UserProfile?>>(currentProfileProvider, (_, next) {
      final profileDays = next.asData?.value?.upcomingWindowDays;
      if (profileDays == null) return;
      if (_windowUserOverride != null) {
        if (profileDays == _windowUserOverride) {
          _windowUserOverride = null;
        } else {
          return;
        }
      }
      if (_upcomingWindowDays != profileDays) {
        _upcomingWindowDays = profileDays;
        _emitIfReady(clock);
      }
    });

    _controller = StreamController<DashboardState>();
    ref.onDispose(() => _controller?.close());

    _subscribeToIncome(incomeRepo, _effectiveYearMonth(now), clock);

    final subExpenses = expenseRepo.watchExpenses().listen((e) {
      _latestExpenses = e;
      _hasExpenses = true;
      _emitIfReady(clock);
    }, onError: _controller?.addError);

    final subCategories = categoryRepo.watchCategories().listen((c) {
      _latestCategories = c;
      _hasCategories = true;
      _emitIfReady(clock);
    }, onError: _controller?.addError);

    ref.onDispose(() {
      unawaited(_subIncome?.cancel());
      unawaited(subExpenses.cancel());
      unawaited(subCategories.cancel());
    });

    return _controller!.stream;
  }

  YearMonth _effectiveYearMonth(DateTime now) {
    final effective = _effectiveDate(now);
    return YearMonth(effective.year, effective.month);
  }

  void _subscribeToIncome(IncomeRepository repo, YearMonth ym, Clock clock) {
    unawaited(_subIncome?.cancel());
    _hasIncome = false;
    _subIncome = repo.watchMonthlyIncome(ym).listen((income) {
      _latestIncome = income;
      _hasIncome = true;
      _emitIfReady(clock);
    }, onError: _controller?.addError);
  }

  void _emitIfReady(Clock clock) {
    if (_hasIncome &&
        _hasExpenses &&
        _hasCategories &&
        _controller != null &&
        !_controller!.isClosed) {
      final now = clock.now();
      final computed = _computeState(
        income: _latestIncome,
        expenses: _latestExpenses,
        categories: _latestCategories,
        now: now,
      );
      _controller!.add(computed);

      if (_selectedDate == null) {
        final reviewService = ref.read(inAppReviewServiceProvider);
        unawaited(
          reviewService
              .checkSafeToSpendMonthClose(
                status: computed.accrualSafeToSpendStatus,
                totalExpenses: computed.accrualTotalExpenses,
                now: now,
              )
              .then((prompted) {
                if (!prompted) {
                  return reviewService.checkDashboardEngagement(
                    status: computed.accrualSafeToSpendStatus,
                    totalExpenses: computed.accrualTotalExpenses,
                    activeExpenseCount: computed.activeExpenseCount,
                  );
                }
                return true;
              })
              .catchError((Object _) => false),
        );
      }
    }
  }

  DateTime _effectiveDate(DateTime now) => _selectedDate ?? now;

  /// Navigates view to the preceding month.
  void previousMonth() {
    final clock = ref.read(clockProvider);
    final now = clock.now();
    final prev = CalendarUtils.addMonths(_effectiveDate(now), -1);
    if (prev.year == now.year && prev.month == now.month) {
      _selectedDate = null;
    } else {
      _selectedDate = DateTime(prev.year, prev.month);
    }
    _subscribeToIncome(ref.read(incomeRepositoryProvider), _effectiveYearMonth(now), clock);
  }

  /// Navigates view to the succeeding month.
  void nextMonth() {
    final clock = ref.read(clockProvider);
    final now = clock.now();
    final next = CalendarUtils.addMonths(_effectiveDate(now), 1);
    if (next.year == now.year && next.month == now.month) {
      _selectedDate = null;
    } else {
      _selectedDate = DateTime(next.year, next.month);
    }
    _subscribeToIncome(ref.read(incomeRepositoryProvider), _effectiveYearMonth(now), clock);
  }

  /// Resets month navigation to the real-time calendar month.
  void resetToCurrentMonth() {
    _selectedDate = null;
    final clock = ref.read(clockProvider);
    _subscribeToIncome(ref.read(incomeRepositoryProvider), _effectiveYearMonth(clock.now()), clock);
  }

  /// Sets the calculation and display mode for the dashboard (accrual vs cashFlow).
  void setDisplayMode(DashboardDisplayMode mode) {
    unawaited(ref.read(activeDashboardDisplayModeProvider.notifier).setMode(mode));
  }

  /// Updates the upcoming bills window in days and persists it to [UserProfile].
  Future<void> setUpcomingWindowDays(int days) async {
    final clamped = days.clamp(
      UserProfile.minUpcomingWindowDays,
      UserProfile.maxUpcomingWindowDays,
    );
    _windowUserOverride = clamped;
    if (_upcomingWindowDays != clamped) {
      _upcomingWindowDays = clamped;
      _emitIfReady(ref.read(clockProvider));
    }
    final repo = ref.read(userProfileRepositoryProvider);
    final profile = await repo.getProfile();
    if (profile != null && profile.upcomingWindowDays != clamped) {
      final clock = ref.read(clockProvider);
      await repo.saveProfile(profile.copyWith(upcomingWindowDays: clamped, updatedAt: clock.now()));
    }
  }

  /// Restores a previously modified or paused expense snapshot.
  Future<void> restoreExpense(Expense expense) async {
    await ref.read(expenseRepositoryProvider).saveExpense(expense);
  }

  /// Computes [DashboardState] deterministically from domain entity snapshots.
  DashboardState _computeState({
    required MonthlyIncome? income,
    required List<Expense> expenses,
    required List<Category> categories,
    required DateTime now,
  }) {
    final isCurrent =
        _selectedDate == null ||
        (_selectedDate!.year == now.year && _selectedDate!.month == now.month);

    final currentMonthStart = DateTime(now.year, now.month);
    final isFuture = !isCurrent && _selectedDate!.isAfter(currentMonthStart);

    final DateTime summaryEvalDate;
    final DateTime upcomingEvalDate;
    if (isCurrent) {
      summaryEvalDate = now;
      upcomingEvalDate = now;
    } else {
      final selected = _selectedDate!;
      final lastDay = CalendarUtils.daysInMonth(selected.year, selected.month);
      if (selected.isBefore(currentMonthStart)) {
        summaryEvalDate = DateTime(selected.year, selected.month, lastDay, 23, 59, 59);
        upcomingEvalDate = summaryEvalDate;
      } else {
        summaryEvalDate = DateTime(selected.year, selected.month, lastDay);
        upcomingEvalDate = DateTime(selected.year, selected.month);
      }
    }

    // 1. Accrual mode (Spalmato / Media)
    final accrualSummary = MonthlyFinancialSummary.compute(
      expenses: expenses,
      mode: DashboardDisplayMode.accrual,
      evalDate: summaryEvalDate,
      income: income,
      isFutureMonth: isFuture,
    );

    // 2. Cash flow mode (Cassa Mese / Esborso effettivo)
    final cashFlowSummary = MonthlyFinancialSummary.compute(
      expenses: expenses,
      mode: DashboardDisplayMode.cashFlow,
      evalDate: summaryEvalDate,
      income: income,
      isFutureMonth: isFuture,
    );

    // Sort upcoming expenses by their next due date
    final candidateExpenses = [
      for (final e in expenses)
        if (!e.isPausedAt(upcomingEvalDate) && !e.isEndedAt(upcomingEvalDate))
          (expense: e, nextDueDate: e.nextDueDate(from: upcomingEvalDate, includeToday: true)),
    ];

    final sortedCandidates =
        [
          for (final item in candidateExpenses)
            if (item.nextDueDate != null) item,
        ]..sort((a, b) {
          final cmp = a.nextDueDate!.compareTo(b.nextDueDate!);
          return cmp != 0 ? cmp : a.expense.id.value.compareTo(b.expense.id.value);
        });

    final activeExpenseCount = sortedCandidates.length;
    final nextScheduledExpense = sortedCandidates.isNotEmpty
        ? sortedCandidates.first.expense
        : null;
    final nextScheduledDueDate = sortedCandidates.isNotEmpty
        ? sortedCandidates.first.nextDueDate
        : null;

    final evalDay = CalendarUtils.dateOnly(upcomingEvalDate);
    final windowCutoff = evalDay.add(Duration(days: _upcomingWindowDays));

    final upcomingExpenses = [
      for (final item in sortedCandidates)
        if (isCurrent
            ? !CalendarUtils.dateOnly(item.nextDueDate!).isAfter(windowCutoff)
            : (item.nextDueDate!.year == _selectedDate!.year &&
                  item.nextDueDate!.month == _selectedDate!.month))
          item.expense,
    ];

    Money? upcomingTotalAmount;
    if (upcomingExpenses.isNotEmpty) {
      final firstCurrency = upcomingExpenses.first.amount.currency;
      final sameCurrency = upcomingExpenses.every((e) => e.amount.currency == firstCurrency);
      if (sameCurrency) {
        final sumCents = upcomingExpenses.fold<int>(0, (sum, e) => sum + e.amount.minorUnits);
        upcomingTotalAmount = Money.fromCents(sumCents, firstCurrency);
      }
    }

    final categoriesById = {for (final c in categories) c.id: c};

    return DashboardState(
      referenceDate: upcomingEvalDate,
      displayMode: _displayMode,
      isCurrentMonth: isCurrent,
      monthlyIncome: income,
      upcomingWindowDays: _upcomingWindowDays,
      upcomingTotalAmount: upcomingTotalAmount,
      activeExpenseCount: activeExpenseCount,
      nextScheduledExpense: nextScheduledExpense,
      nextScheduledDueDate: nextScheduledDueDate,
      accrualTotalExpenses: accrualSummary.totalExpenses,
      accrualDebitedThisMonth: accrualSummary.debitedExpenses,
      accrualRemainingThisMonth: accrualSummary.remainingExpenses,
      accrualSafeToSpendStatus: accrualSummary.safeToSpendStatus,
      cashFlowTotalExpenses: cashFlowSummary.totalExpenses,
      cashFlowDebitedThisMonth: cashFlowSummary.debitedExpenses,
      cashFlowRemainingThisMonth: cashFlowSummary.remainingExpenses,
      cashFlowSafeToSpendStatus: cashFlowSummary.safeToSpendStatus,
      upcomingExpenses: upcomingExpenses,
      allExpenses: expenses,
      categoriesById: categoriesById,
    );
  }

  /// Sets or updates the persistent base monthly salary in user settings.
  Future<void> setBaseIncome(Money? income) async {
    final incomeRepo = ref.read(incomeRepositoryProvider);
    await incomeRepo.setBaseIncome(income);
  }

  /// Sets a one-time quick income override for the currently viewed calendar month.
  Future<void> setIncomeOverride(Money amount, {String? notes}) async {
    final clock = ref.read(clockProvider);
    final now = clock.now();
    final ym = _effectiveYearMonth(now);
    final incomeRepo = ref.read(incomeRepositoryProvider);

    final baseIncome = await incomeRepo.getBaseIncome();
    if (baseIncome != null && amount == baseIncome && (notes == null || notes.trim().isEmpty)) {
      await incomeRepo.deleteOverride(ym);
      return;
    }

    final existing = await incomeRepo.getOverride(ym);
    final override = MonthlyIncomeOverride(
      id: existing?.id ?? IncomeOverrideId('ovr-${now.microsecondsSinceEpoch}'),
      yearMonth: ym,
      amount: amount,
      notes: notes,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    await incomeRepo.setOverride(override);
  }

  /// Removes the income override for the currently viewed calendar month,
  /// reverting to the user's base monthly salary.
  Future<void> deleteIncomeOverride() async {
    final clock = ref.read(clockProvider);
    final ym = _effectiveYearMonth(clock.now());
    final incomeRepo = ref.read(incomeRepositoryProvider);
    await incomeRepo.deleteOverride(ym);
  }

  /// Toggles the paused status of an expense using domain lifecycle methods.
  Future<void> togglePauseExpense(ExpenseId id) async {
    final expenseRepo = ref.read(expenseRepositoryProvider);
    final expense = await expenseRepo.getExpenseById(id);
    if (expense != null) {
      final clock = ref.read(clockProvider);
      final now = clock.now();
      if (expense.isEndedAt(now)) return;
      final updated = expense.isPausedAt(now)
          ? expense.resumeAt(now)
          : expense.pauseAt(
              now,
              intervalId: ExpensePauseIntervalId.generateAt(now),
              createdAt: now,
            );
      await expenseRepo.saveExpense(updated);
    }
  }

  /// Deletes an expense.
  Future<void> deleteExpense(ExpenseId id) async {
    final expenseRepo = ref.read(expenseRepositoryProvider);
    await expenseRepo.deleteExpense(id);
  }
}
