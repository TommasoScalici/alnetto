import 'dart:async';

import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/settings/application/settings_state.dart';
import 'package:alnetto/features/settings/application/theme_mode_controller.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_controller.g.dart';

/// Controller coordinating application settings, budget limits, categories, and theme preferences.
@riverpod
class SettingsController extends _$SettingsController {
  Budget? _latestBudget;
  Money? _latestBaseIncome;
  List<Category>? _latestCategories;
  bool _hasBudgetEmitted = false;
  bool _hasBaseIncomeEmitted = false;
  bool _hasCategoriesEmitted = false;

  @override
  Stream<SettingsState> build() {
    final budgetRepo = ref.watch(budgetRepositoryProvider);
    final incomeRepo = ref.watch(incomeRepositoryProvider);
    final categoryRepo = ref.watch(categoryRepositoryProvider);
    final themeMode = ref.watch(appThemeModeControllerProvider);

    final streamController = StreamController<SettingsState>();

    void emitIfReady() {
      if (_hasBudgetEmitted &&
          _hasBaseIncomeEmitted &&
          _hasCategoriesEmitted &&
          !streamController.isClosed) {
        streamController.add(
          SettingsState(
            currentBudget: _latestBudget,
            baseIncome: _latestBaseIncome,
            categories: List.unmodifiable(_latestCategories ?? const <Category>[]),
            themeMode: themeMode,
          ),
        );
      }
    }

    final budgetSub = budgetRepo.watchCurrentBudget().listen((budget) {
      _latestBudget = budget;
      _hasBudgetEmitted = true;
      emitIfReady();
    }, onError: streamController.addError);

    final incomeSub = incomeRepo.watchBaseIncome().listen((income) {
      _latestBaseIncome = income;
      _hasBaseIncomeEmitted = true;
      emitIfReady();
    }, onError: streamController.addError);

    final categorySub = categoryRepo.watchCategories().listen((categories) {
      _latestCategories = categories;
      _hasCategoriesEmitted = true;
      emitIfReady();
    }, onError: streamController.addError);

    ref.onDispose(() {
      unawaited(budgetSub.cancel());
      unawaited(incomeSub.cancel());
      unawaited(categorySub.cancel());
      unawaited(streamController.close());
    });

    return streamController.stream;
  }

  /// Sets or updates the baseline monthly salary setting.
  Future<void> saveBaseIncome(Money? income) async {
    final incomeRepo = ref.read(incomeRepositoryProvider);
    await incomeRepo.setBaseIncome(income);
  }

  /// Sets or updates the monthly budget threshold.
  Future<void> saveBudget(Money monthlyLimit) async {
    final clock = ref.read(clockProvider);
    final budgetRepo = ref.read(budgetRepositoryProvider);
    final current = await budgetRepo.getCurrentBudget();

    final budget = Budget(
      id: current?.id ?? BudgetId('bud_${clock.now().microsecondsSinceEpoch}'),
      monthlyLimit: monthlyLimit,
      effectiveFrom: current?.effectiveFrom ?? clock.now(),
    );
    await budgetRepo.setBudget(budget);
    await saveBaseIncome(monthlyLimit);
  }

  /// Deletes the currently active budget limit.
  Future<void> deleteBudget() async {
    final budgetRepo = ref.read(budgetRepositoryProvider);
    final current = await budgetRepo.getCurrentBudget();
    if (current != null) {
      await budgetRepo.deleteBudget(current.id);
    }
    await saveBaseIncome(null);
  }

  /// Saves or creates a category entity.
  Future<void> saveCategory({
    required String name,
    required String iconKey,
    required String colorKey,
    CategoryId? id,
  }) async {
    final clock = ref.read(clockProvider);
    final categoryRepo = ref.read(categoryRepositoryProvider);
    final category = Category(
      id: id ?? CategoryId('cat_${clock.now().microsecondsSinceEpoch}'),
      name: name.trim(),
      iconKey: iconKey.trim(),
      colorKey: colorKey.trim(),
    );
    await categoryRepo.saveCategory(category);
  }

  /// Deletes a category by [id].
  ///
  /// Throws [AppFailureException] wrapping [CategoryInUseFailure] if
  /// the category is referenced by one or more expenses.
  Future<void> deleteCategory(CategoryId id) async {
    final categoryRepo = ref.read(categoryRepositoryProvider);
    await categoryRepo.deleteCategory(id);
  }

  /// Toggles visibility for a category (hide/unhide).
  ///
  /// Throws [AppFailureException] wrapping [CategoryCannotBeHiddenFailure] if
  /// attempting to hide a category that is referenced by active expenses.
  Future<void> toggleCategoryHidden(Category category) async {
    final categoryRepo = ref.read(categoryRepositoryProvider);
    if (category.isHidden) {
      await categoryRepo.unhideCategory(category.id);
    } else {
      await categoryRepo.hideCategory(category.id);
    }
  }

  /// Changes the active theme mode.
  Future<void> setThemeMode(ThemeMode mode) async {
    await ref.read(appThemeModeControllerProvider.notifier).setThemeMode(mode);
  }
}
