import 'package:alnetto/features/expenses/infrastructure/cascading_smart_categorizer.dart';
import 'package:alnetto/features/expenses/infrastructure/gemini_smart_categorizer.dart';
import 'package:alnetto/features/home_widget/data/home_widget_service.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'providers.g.dart';

/// Provider for the global monotonic [Clock], defaulting to [SystemClock].
/// Can be overridden in tests or previews with a [FakeClock].
@Riverpod(keepAlive: true)
Clock clock(Ref ref) => const SystemClock();

/// Provider for the persistent [AlNettoDataStore] composition root.
/// Must be overridden in ProviderScope at bootstrap time or during tests.
@Riverpod(keepAlive: true)
AlNettoDataStore dataStore(Ref ref) {
  throw UnimplementedError(
    'dataStoreProvider must be initialized via ProviderScope overrides in bootstrap or tests.',
  );
}

/// Provider exposing the domain [CategoryRepository] contract.
@Riverpod(keepAlive: true)
CategoryRepository categoryRepository(Ref ref) {
  return ref.watch(dataStoreProvider).categories;
}

/// Provider exposing the domain [BudgetRepository] contract.
@Riverpod(keepAlive: true)
BudgetRepository budgetRepository(Ref ref) {
  return ref.watch(dataStoreProvider).budgets;
}

/// Provider exposing the domain [ExpenseRepository] contract.
@Riverpod(keepAlive: true)
ExpenseRepository expenseRepository(Ref ref) {
  return ref.watch(dataStoreProvider).expenses;
}

/// Provider exposing the domain [UserProfileRepository] contract.
@Riverpod(keepAlive: true)
UserProfileRepository userProfileRepository(Ref ref) {
  return ref.watch(dataStoreProvider).userProfiles;
}

/// Provider exposing the domain [IncomeRepository] contract.
@Riverpod(keepAlive: true)
IncomeRepository incomeRepository(Ref ref) {
  return ref.watch(dataStoreProvider).incomes;
}

/// Stream provider emitting updates to the active [UserProfile].
@Riverpod(keepAlive: true)
Stream<UserProfile?> currentProfile(Ref ref) {
  return ref.watch(userProfileRepositoryProvider).watchProfile();
}

/// Stream provider emitting updates to the persistent base monthly income.
@Riverpod(keepAlive: true)
Stream<Money?> currentBaseIncome(Ref ref) {
  return ref.watch(incomeRepositoryProvider).watchBaseIncome();
}

/// Stream provider emitting updates to the evaluated [MonthlyIncome] for the active calendar month.
@Riverpod(keepAlive: true)
Stream<MonthlyIncome> currentMonthlyIncome(Ref ref) {
  final clock = ref.watch(clockProvider);
  final ym = YearMonth.fromDateTime(clock.now());
  return ref.watch(incomeRepositoryProvider).watchMonthlyIncome(ym);
}

/// Stream provider emitting updates to the currently active [Budget].
@Riverpod(keepAlive: true)
Stream<Budget?> currentBudget(Ref ref) {
  return ref.watch(budgetRepositoryProvider).watchCurrentBudget();
}

/// Stream provider emitting updates to the full list of [Expense] entities.
@Riverpod(keepAlive: true)
Stream<List<Expense>> expensesStream(Ref ref) {
  return ref.watch(expenseRepositoryProvider).watchExpenses();
}

/// Stream provider emitting updates to the full list of [Category] entities.
@Riverpod(keepAlive: true)
Stream<List<Category>> categoriesStream(Ref ref) {
  return ref.watch(categoryRepositoryProvider).watchCategories();
}

/// Provider exposing the hybrid [SmartCategorizer] engine combining local and cloud AI.
@Riverpod(keepAlive: true)
SmartCategorizer smartCategorizer(Ref ref) {
  final local = LocalSmartCategorizer(
    expenseRepository: ref.watch(expenseRepositoryProvider),
    categoryRepository: ref.watch(categoryRepositoryProvider),
  );
  final isPro = ref.watch(currentProfileProvider).value?.tier.isPro ?? false;
  final cloud = isPro ? GeminiSmartCategorizer() : const _NoOpSmartCategorizer();
  return CascadingSmartCategorizer(localCategorizer: local, cloudCategorizer: cloud);
}

final class _NoOpSmartCategorizer implements SmartCategorizer {
  const _NoOpSmartCategorizer();

  @override
  Future<List<CategorySuggestion>> suggest({
    required String title,
    String? languageCode,
    int limit = 3,
  }) async => const [];
}

/// Provider exposing the platform [NotificationService] adapter for upcoming alerts.
@Riverpod(keepAlive: true)
NotificationService notificationService(Ref ref) {
  return FlutterLocalNotificationService();
}

/// Provider exposing the [NetworkConnectivityService] adapter.
@Riverpod(keepAlive: true)
NetworkConnectivityService networkConnectivityService(Ref ref) {
  return ConnectivityPlusNetworkService();
}

/// Provider exposing the [HomeWidgetService] adapter for native Android Home Screen widgets.
@Riverpod(keepAlive: true)
HomeWidgetService homeWidgetService(Ref ref) {
  return FlutterHomeWidgetService();
}
