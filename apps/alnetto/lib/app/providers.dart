import 'package:alnetto/app/legal/external_url_launcher.dart';
import 'package:alnetto/features/engagement/infrastructure/fake_in_app_review_service.dart';
import 'package:alnetto/features/engagement/infrastructure/in_app_review_service.dart';
import 'package:alnetto/features/engagement/infrastructure/platform_in_app_review_service.dart';
import 'package:alnetto/features/expenses/infrastructure/cascading_smart_categorizer.dart';
import 'package:alnetto/features/expenses/infrastructure/gemini_smart_categorizer.dart';
import 'package:alnetto/features/home_widget/data/home_widget_service.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto/features/profile/infrastructure/pro_waitlist_service.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto/features/settings/infrastructure/telemetry_consent_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

/// Optional pre-seeded [UserProfile] loaded before `runApp()` so the initial router
/// redirect evaluates consent status without flashing `/dashboard`.
@Riverpod(keepAlive: true)
UserProfile? initialUserProfile(Ref ref) => null;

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

/// Stream provider emitting updates to the full list of [MonthlyIncomeOverride] entities.
@Riverpod(keepAlive: true)
Stream<List<MonthlyIncomeOverride>> incomeOverridesStream(Ref ref) {
  return ref.watch(incomeRepositoryProvider).watchOverrides();
}

/// Stream provider emitting updates to the evaluated [MonthlyIncome] for the active calendar month.
@Riverpod(keepAlive: true)
Stream<MonthlyIncome> currentMonthlyIncome(Ref ref) {
  final clock = ref.watch(clockProvider);
  final ym = YearMonth.fromDateTime(clock.now());
  return ref.watch(incomeRepositoryProvider).watchMonthlyIncome(ym);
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
  final categorizer = CascadingSmartCategorizer(
    localCategorizer: local,
    cloudCategorizer: cloud,
    cloudDebounceDuration: isPro
        ? CascadingSmartCategorizer.defaultCloudDebounceDuration
        : Duration.zero,
  );
  ref.onDispose(categorizer.dispose);
  return categorizer;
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
  return FlutterLocalNotificationService(clock: ref.watch(clockProvider));
}

/// Provider exposing the [TelemetryConsentService] for runtime SDK consent binding.
@Riverpod(keepAlive: true)
TelemetryConsentService telemetryConsentService(Ref ref) {
  if (Firebase.apps.isEmpty) {
    return FakeTelemetryConsentService();
  }
  return const FirebaseTelemetryConsentService();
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

/// Provider for the platform [SharedPreferences] instance.
/// Defaults to null in tests and previews; overridden with [SharedPreferences.getInstance()] at app bootstrap.
@Riverpod(keepAlive: true)
SharedPreferences? sharedPreferences(Ref ref) => null;

/// Provider exposing the [InAppReviewService] for user engagement and store reviews.
/// Defaults to [FakeInAppReviewService] when [sharedPreferencesProvider] is null.
@Riverpod(keepAlive: true)
InAppReviewService inAppReviewService(Ref ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final clock = ref.watch(clockProvider);
  if (prefs != null) {
    return PlatformInAppReviewService(
      inAppReview: InAppReview.instance,
      prefs: prefs,
      clock: clock,
    );
  }
  return FakeInAppReviewService(clock: clock);
}

/// Provider exposing the [ProWaitlistService] for AlNetto PRO waitlist & telemetry.
///
/// Automatically provides [FakeProWaitlistService] when Firebase is not initialized
/// (such as tests and isolated widget previews).
@Riverpod(keepAlive: true)
ProWaitlistService proWaitlistService(Ref ref) {
  final clock = ref.watch(clockProvider);
  if (Firebase.apps.isEmpty) {
    return FakeProWaitlistService(clock: clock);
  }
  return FirestoreProWaitlistService(clock: clock);
}

/// Provider exposing [ExternalUrlLauncher] for opening external HTTPS legal pages.
@Riverpod(keepAlive: true)
ExternalUrlLauncher externalUrlLauncher(Ref ref) {
  return const UrlLauncherExternalUrlLauncher();
}

/// Provider exposing the active [CloudSyncService].
///
/// In tests or preview environments where Firebase is not initialized,
/// automatically provides [OfflineCloudSyncService].
@Riverpod(keepAlive: true)
CloudSyncService cloudSyncService(Ref ref) {
  final clock = ref.watch(clockProvider);
  final store = ref.watch(dataStoreProvider);
  if (Firebase.apps.isEmpty) {
    return OfflineCloudSyncService(clock: clock);
  }
  return FirestoreCloudSyncService(dataStore: store, clock: clock);
}
