import 'dart:async';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/profile/application/auto_cloud_sync_coordinator.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_mappers.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_profile_reconciler.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _TrackingSyncService implements CloudSyncService {
  int syncCalls = 0;
  RemoteAccountInfo? remoteInfo;
  Completer<void>? gate;
  void Function()? onSyncStart;

  @override
  Future<RemoteAccountInfo?> fetchRemoteAccountInfo({required String userId}) async => remoteInfo;

  @override
  Future<void> deleteCloudData({required String userId}) async {}

  @override
  Future<DateTime> sync({required UserProfile profile}) async {
    syncCalls++;
    onSyncStart?.call();
    if (gate != null) await gate!.future;
    return DateTime.utc(2026, 11, 2, 12);
  }
}

void main() {
  group('Cloud Sync Conflict Resolution & Profile Lifecycle', () {
    late FakeFirebaseFirestore fakeFirestore;
    late FakeClock clock;
    late AlNettoDataStore store;
    final t0 = DateTime.utc(2026, 11, 1, 10);

    UserProfile proProfile({DateTime? lastSyncedAt, Money? baseMonthlyIncome}) => UserProfile(
      id: const UserProfileId('uid-f2'),
      email: 'f2@alnetto.app',
      isGuest: false,
      tier: SubscriptionTier.pro,
      themeMode: ProfileThemeMode.system,
      cloudSyncEnabled: true,
      baseMonthlyIncome: baseMonthlyIncome,
      lastSyncedAt: lastSyncedAt,
      createdAt: t0,
      updatedAt: t0,
    );

    setUp(() async {
      fakeFirestore = FakeFirebaseFirestore();
      clock = FakeClock(t0);
      store = AlNettoDataStore.inMemory(clock: clock);
      await ensureDefaultCategoriesSeeded(store.categories);
    });

    tearDown(() async {
      await store.close();
    });

    test('pulls offline-created remote expense, category, and override with updated_at <= lastSyncedAt', () async {
      final syncService = FirestoreCloudSyncService(
        dataStore: store,
        firestore: fakeFirestore,
        clock: clock,
      );
      final userDoc = fakeFirestore.collection('users').doc('uid-f2');
      final olderTs = t0.subtract(const Duration(hours: 2));
      const catId = CategoryId.fromTrusted('cat-remote-offline');
      const expId = ExpenseId.fromTrusted('exp-remote-offline');

      await userDoc
          .collection('categories')
          .doc(catId.value)
          .set(
            FirestoreCategoryMapper.toFirestore(
              Category(id: catId, name: 'Offline Remote', iconKey: 'star', colorKey: 'blue'),
              now: olderTs,
            ),
          );
      await userDoc
          .collection('expenses')
          .doc(expId.value)
          .set(
            FirestoreExpenseMapper.toFirestore(
              Expense(
                id: expId,
                title: 'Offline Expense',
                amount: const Money.fromCents(2900),
                recurrence: Monthly(5),
                categoryIds: const [catId],
                startDate: olderTs,
              ),
              now: olderTs,
            ),
          );
      await userDoc
          .collection('income_overrides')
          .doc('2026-11')
          .set(
            FirestoreIncomeOverrideMapper.toFirestore(
              MonthlyIncomeOverride(
                id: const IncomeOverrideId.fromTrusted('ovr-2026-11'),
                yearMonth: const YearMonth.fromTrusted(2026, 11),
                amount: const Money.fromCents(310000),
                createdAt: olderTs,
                updatedAt: olderTs,
              ),
              now: olderTs,
            ),
          );

      await syncService.sync(profile: proProfile(lastSyncedAt: t0));

      expect(await store.categories.getCategoryById(catId), isNotNull);
      expect(await store.expenses.getExpenseById(expId), isNotNull);
      expect(await store.incomes.getOverrides(), hasLength(1));
    });

    test(
      'resolves custom category name collision and missing category FKs without deadlock',
      () async {
        final syncService = FirestoreCloudSyncService(
          dataStore: store,
          firestore: fakeFirestore,
          clock: clock,
        );
        await store.categories.saveCategory(
          Category(
            id: const CategoryId.fromTrusted('cat-local-auto'),
            name: 'Auto',
            iconKey: 'directions_car',
            colorKey: 'blue',
          ),
        );
        final userDoc = fakeFirestore.collection('users').doc('uid-f2');
        await userDoc
            .collection('categories')
            .doc('cat-remote-auto')
            .set(
              FirestoreCategoryMapper.toFirestore(
                Category(
                  id: const CategoryId.fromTrusted('cat-remote-auto'),
                  name: 'auto',
                  iconKey: 'directions_car',
                  colorKey: 'teal',
                ),
                now: t0,
              ),
            );
        await userDoc
            .collection('expenses')
            .doc('exp-broken-cat')
            .set(
              FirestoreExpenseMapper.toFirestore(
                Expense(
                  id: const ExpenseId.fromTrusted('exp-broken-cat'),
                  title: 'Orphaned Tag Expense',
                  amount: const Money.fromCents(1900),
                  recurrence: Monthly(10),
                  categoryIds: const [CategoryId.fromTrusted('cat-deleted-elsewhere')],
                  startDate: t0,
                ),
                now: t0,
              ),
            );

        await syncService.sync(profile: proProfile(lastSyncedAt: t0));

        final remoteCat = await store.categories.getCategoryById(
          const CategoryId.fromTrusted('cat-remote-auto'),
        );
        expect(remoteCat?.name, equals('auto (2)'));
        final exp = await store.expenses.getExpenseById(
          const ExpenseId.fromTrusted('exp-broken-cat'),
        );
        expect(exp?.categoryIds.first, equals(SystemCategories.subscriptionsId));
      },
    );

    test(
      'ignores CategoryInUseFailure when remote custom category is still referenced locally',
      () async {
        final syncService = FirestoreCloudSyncService(
          dataStore: store,
          firestore: fakeFirestore,
          clock: clock,
        );
        const catId = CategoryId.fromTrusted('cat-shared');
        await store.categories.saveCategory(
          Category(id: catId, name: 'Shared', iconKey: 'star', colorKey: 'amber'),
        );
        await store.expenses.saveExpense(
          Expense(
            id: const ExpenseId.fromTrusted('exp-local-ref'),
            title: 'Local Ref',
            amount: const Money.fromCents(1200),
            recurrence: Monthly(1),
            categoryIds: const [catId],
            startDate: t0,
          ),
        );
        await syncService.sync(profile: proProfile());

        clock.advance(const Duration(minutes: 10));
        final deleteIso = clock.now().toUtc().toIso8601String();
        await fakeFirestore
            .collection('users')
            .doc('uid-f2')
            .collection('categories')
            .doc(catId.value)
            .update({'deleted_at': deleteIso, 'updated_at': deleteIso});

        await syncService.sync(profile: proProfile(lastSyncedAt: t0));
        expect(await store.categories.getCategoryById(catId), isNotNull);
      },
    );

    test(
      'profile reconciler enforces LWW vs profile.updatedAt, preserves income, and guards Guest',
      () async {
        final localNewer = proProfile(
          lastSyncedAt: t0,
          baseMonthlyIncome: const Money.fromCents(250000),
        ).copyWith(updatedAt: t0.add(const Duration(hours: 3)));
        final olderRemote = t0.add(const Duration(hours: 1)).toIso8601String();

        final lwwPlan = FirestoreProfileReconciler.reconcileInMemory(
          effectiveProfile: localNewer,
          remoteData: {
            'tier': 'pro',
            'base_monthly_income_minor_units': 180000,
            'updated_at': olderRemote,
          },
          remoteTier: SubscriptionTier.pro,
          lastSyncedAt: t0,
        );
        expect(lwwPlan.profile.baseMonthlyIncome, equals(const Money.fromCents(250000)));
        expect(lwwPlan.shouldUpdateBaseIncome, isFalse);

        // First sync keepAndMerge preserves local income when remote income is null.
        final firstSyncLocal = proProfile(baseMonthlyIncome: const Money.fromCents(240000));
        final firstSyncPlan = FirestoreProfileReconciler.reconcileInMemory(
          effectiveProfile: firstSyncLocal,
          remoteData: {'tier': 'pro', 'updated_at': t0.toIso8601String()},
          remoteTier: SubscriptionTier.pro,
          lastSyncedAt: null,
        );
        expect(firstSyncPlan.profile.baseMonthlyIncome, equals(const Money.fromCents(240000)));
        expect(firstSyncPlan.shouldUpdateBaseIncome, isFalse);

        // applyReconciledProfile refuses to overwrite a Guest profile.
        final guest = UserProfile.guest(id: const UserProfileId('guest-1'), now: t0);
        await store.userProfiles.saveProfile(guest);
        await FirestoreProfileReconciler.applyReconciledProfile(
          dataStore: store,
          plan: (profile: proProfile(), shouldSaveProfile: true, shouldUpdateBaseIncome: false),
          now: t0,
        );
        final after = await store.userProfiles.getProfile();
        expect(after?.isGuest, isTrue);
        expect(after?.tier, equals(SubscriptionTier.free));
      },
    );

    test(
      'coalesces concurrent syncNow calls and waits on unlinkGoogleAccount(clearLocalData: false)',
      () async {
        final connectivity = FakeNetworkConnectivityService();
        addTearDown(connectivity.dispose);
        final tracking = _TrackingSyncService()..gate = Completer<void>();
        await store.userProfiles.saveProfile(proProfile());

        final container = ProviderContainer(
          overrides: [
            clockProvider.overrideWithValue(clock),
            dataStoreProvider.overrideWithValue(store),
            authStorageProvider.overrideWithValue(
              InMemoryAuthStorage(
                initial: const AuthenticatedAuthState(
                  user: GoogleAuthUser(id: 'uid-f2', email: 'f2@alnetto.app'),
                ),
              ),
            ),
            networkConnectivityServiceProvider.overrideWithValue(connectivity),
            cloudSyncServiceProvider.overrideWithValue(tracking),
          ],
        );
        final sub = container.listen(profileControllerProvider, (_, _) {});
        addTearDown(() {
          sub.close();
          container.dispose();
        });
        await container.read(profileControllerProvider.future);

        final controller = container.read(profileControllerProvider.notifier);
        final s1 = controller.syncNow();
        final s2 = controller.syncNow();
        await pumpEventQueue();
        expect(tracking.syncCalls, equals(1));

        await controller.unlinkGoogleAccount();
        tracking.gate!.complete();
        await Future.wait([s1, s2]);

        final finalProfile = await store.userProfiles.getProfile();
        expect(finalProfile?.isGuest, isTrue);
        expect(finalProfile?.tier, equals(SubscriptionTier.free));
        expect(finalProfile?.cloudSyncEnabled, isFalse);
      },
    );

    test(
      'reverts linked SQLite profile to Guest on startup when AuthController starts as Guest',
      () async {
        const guestAuth = AuthenticatedAuthState(user: GuestAuthUser());
        final connectivity = FakeNetworkConnectivityService();
        addTearDown(connectivity.dispose);
        await store.userProfiles.saveProfile(proProfile());

        final container = ProviderContainer(
          overrides: [
            clockProvider.overrideWithValue(clock),
            dataStoreProvider.overrideWithValue(store),
            authStorageProvider.overrideWithValue(InMemoryAuthStorage(initial: guestAuth)),
            initialAuthStateProvider.overrideWithValue(guestAuth),
            networkConnectivityServiceProvider.overrideWithValue(connectivity),
          ],
        );
        final sub = container.listen(profileControllerProvider, (_, _) {});
        addTearDown(() {
          sub.close();
          container.dispose();
        });

        await container.read(profileControllerProvider.future);
        await pumpEventQueue();
        expect((await store.userProfiles.getProfile())?.isGuest, isTrue);
      },
    );

    test('refreshes Free Google tier to PRO on resume and triggers initial syncNow', () async {
      const googleAuth = AuthenticatedAuthState(
        user: GoogleAuthUser(id: 'uid-f2', email: 'f2@alnetto.app'),
      );
      final connectivity = FakeNetworkConnectivityService();
      addTearDown(connectivity.dispose);
      final tracking = _TrackingSyncService()
        ..remoteInfo = const RemoteAccountInfo(tier: SubscriptionTier.pro, hasCloudData: false);
      await store.userProfiles.saveProfile(
        proProfile().copyWith(tier: SubscriptionTier.free, cloudSyncEnabled: false),
      );

      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          authStorageProvider.overrideWithValue(InMemoryAuthStorage(initial: googleAuth)),
          networkConnectivityServiceProvider.overrideWithValue(connectivity),
          cloudSyncServiceProvider.overrideWithValue(tracking),
        ],
      );
      final pSub = container.listen(profileControllerProvider, (_, _) {});
      final aSub = container.listen(autoCloudSyncCoordinatorProvider, (_, _) {});
      addTearDown(() {
        pSub.close();
        aSub.close();
        container.dispose();
      });
      await container.read(profileControllerProvider.future);

      container.read(autoCloudSyncCoordinatorProvider.notifier).handleResumeForTest();
      await pumpEventQueue();

      final upgraded = await store.userProfiles.getProfile();
      expect(upgraded?.tier, equals(SubscriptionTier.pro));
      expect(upgraded?.cloudSyncEnabled, isTrue);
      expect(tracking.syncCalls, equals(1));
    });
  });
}
