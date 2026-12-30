import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'expense_detail_controller.g.dart';

/// Controller managing details and lifecycle operations for a single expense.
@riverpod
class ExpenseDetailController extends _$ExpenseDetailController {
  Expense? _latestExpense;

  @override
  Stream<ExpenseDetailState?> build(String expenseId) {
    final expenseRepo = ref.watch(expenseRepositoryProvider);
    final categoryRepo = ref.watch(categoryRepositoryProvider);
    final clock = ref.watch(clockProvider);

    final controller = StreamController<ExpenseDetailState?>();
    List<Category>? latestCategories;
    var hasCategories = false;
    var hasExpenses = false;

    void emitIfReady() {
      if (hasExpenses && hasCategories && !controller.isClosed) {
        if (_latestExpense == null) {
          controller.add(null);
        } else {
          final exp = _latestExpense!;
          final catMap = {for (final c in latestCategories!) c.id: c};
          final primaryCat = catMap[exp.primaryCategory];
          final secondaryCats = exp.secondaryCategories
              .map((id) => catMap[id])
              .whereType<Category>()
              .toList(growable: false);

          controller.add(
            ExpenseDetailState(
              expense: exp,
              primaryCategory: primaryCat,
              secondaryCategories: secondaryCats,
              now: clock.now(),
            ),
          );
        }
      }
    }

    final subExpenses = expenseRepo.watchExpenses().listen((expenses) {
      hasExpenses = true;
      _latestExpense = expenses.where((e) => e.id.value == expenseId).firstOrNull;
      emitIfReady();
    }, onError: controller.addError);

    final subCategories = categoryRepo.watchCategories().listen((categories) {
      hasCategories = true;
      latestCategories = categories;
      emitIfReady();
    }, onError: controller.addError);

    ref.onDispose(() {
      unawaited(subExpenses.cancel());
      unawaited(subCategories.cancel());
      unawaited(controller.close());
    });

    return controller.stream;
  }

  /// Toggles the paused status of the current expense using domain lifecycle methods.
  Future<void> togglePause() async {
    final exp = _latestExpense;
    if (exp == null) return;
    final now = ref.read(clockProvider).now();
    if (exp.isEndedAt(now)) return;
    if (exp.isPausedAt(now)) {
      await resumeExpense();
    } else {
      await pauseExpense();
    }
  }

  /// Suspends the current expense as of today, optionally until [until].
  Future<void> pauseExpense({DateTime? until}) async {
    final exp = _latestExpense;
    if (exp == null) return;
    final now = ref.read(clockProvider).now();
    if (exp.isEndedAt(now)) return;
    final repo = ref.read(expenseRepositoryProvider);
    final updated = exp.pauseAt(
      now,
      until: until,
      intervalId: ExpensePauseIntervalId.generateAt(now),
      createdAt: now,
    );
    await repo.saveExpense(updated);
  }

  /// Resumes the current paused expense as of today, closing active pause intervals.
  Future<void> resumeExpense() async {
    final exp = _latestExpense;
    if (exp == null) return;
    final now = ref.read(clockProvider).now();
    if (exp.isEndedAt(now)) return;
    final repo = ref.read(expenseRepositoryProvider);
    final updated = exp.resumeAt(now);
    await repo.saveExpense(updated);
  }

  /// Terminates the recurring contract as of today.
  Future<void> terminateContract() async {
    final exp = _latestExpense;
    if (exp == null) return;
    final now = ref.read(clockProvider).now();
    if (exp.isEndedAt(now)) return;
    final repo = ref.read(expenseRepositoryProvider);
    final updated = exp.terminateAt(now);
    await repo.saveExpense(updated);
  }

  /// Toggles deadline reminder notifications for the current expense.
  Future<void> toggleReminder() async {
    final exp = _latestExpense;
    if (exp == null) return;
    final repo = ref.read(expenseRepositoryProvider);
    final updated = exp.copyWith(reminderEnabled: !exp.reminderEnabled);
    await repo.saveExpense(updated);
  }

  /// Records or updates the latest actual received bill for variable expenses.
  Future<void> updateLastBill({required Money amount, required DateTime date}) async {
    final exp = _latestExpense;
    if (exp == null) return;
    final now = ref.read(clockProvider).now();
    if (exp.isEndedAt(now)) return;
    final repo = ref.read(expenseRepositoryProvider);
    final updated = exp.copyWith(lastBilledAmount: amount, lastBilledDate: date);
    await repo.saveExpense(updated);
  }

  /// Restores a previously captured [expense] snapshot.
  Future<void> restoreExpense(Expense expense) async {
    await ref.read(expenseRepositoryProvider).saveExpense(expense);
  }

  /// Deletes the current expense from persistence.
  Future<void> deleteExpense() async {
    final exp = _latestExpense;
    if (exp == null) return;
    final repo = ref.read(expenseRepositoryProvider);
    await repo.deleteExpense(exp.id);
  }
}
