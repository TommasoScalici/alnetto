import 'dart:async';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/data/fake_auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/profile/application/local_user_data_summary.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _DelayedInboundSyncService implements CloudSyncService {
  _DelayedInboundSyncService({required this.dataStore, required this.blocker});

  final AlNettoDataStore dataStore;
  final Completer<void> blocker;

  @override
  Future<RemoteAccountInfo?> fetchRemoteAccountInfo({required String userId}) async =>
      const RemoteAccountInfo(tier: SubscriptionTier.pro, hasCloudData: true);

  @override
  Future<void> deleteCloudData({required String userId}) async {}

  @override
  Future<DateTime> sync({required UserProfile profile}) async {
    await blocker.future;
    await dataStore.expenses.saveExpense(
      Expense(
        id: const ExpenseId.fromTrusted('exp-late-inbound'),
        title: 'Late Inbound Expense',
        amount: const Money.fromCents(1990),
        recurrence: Monthly(5),
        categoryIds: const [SystemCategories.subscriptionsId],
        startDate: DateTime.utc(2026),
      ),
    );
    return DateTime.utc(2026, 11);
  }
}

void main() {
  group('Batch 31 Sync & Wipe Hardening', () {
    late FakeFirebaseFirestore fakeFirestore;
    late FakeClock clock;
    late AlNettoDataStore store;
    final baseTime = DateTime.utc(2026, 11, 1, 10);

    setUp(() async {
      fakeFirestore = FakeFirebaseFirestore();
      clock = FakeClock(baseTime);
      store = AlNettoDataStore.inMemory(clock: clock);
      await ensureDefaultCategoriesSeeded(store.categories);
    });

    tearDown(() async {
      await store.close();
    });

    test('H1: wipeFinancialData clears sync_tombstones so PRO sync preserves cloud data', () async {
      const catId = CategoryId.fromTrusted('cat-custom-h1');
      const expId = ExpenseId.fromTrusted('exp-h1');
      final customCat = Category(
        id: catId,
        name: 'Cloud Custom',
        iconKey: 'star',
        colorKey: 'indigo',
      );
      final expense = Expense(
        id: expId,
        title: 'Cloud Expense',
        amount: const Money.fromCents(2500),
        recurrence: Monthly(10),
        categoryIds: const [catId],
        startDate: baseTime,
      );

      await store.categories.saveCategory(customCat);
      await store.expenses.saveExpense(expense);

      final profile = UserProfile(
        id: const UserProfileId('uid-h1'),
        email: 'pro@alnetto.app',
        isGuest: false,
        tier: SubscriptionTier.pro,
        themeMode: ProfileThemeMode.system,
        cloudSyncEnabled: true,
        createdAt: baseTime,
        updatedAt: baseTime,
      );
      await store.userProfiles.saveProfile(profile);

      final syncService = FirestoreCloudSyncService(
        dataStore: store,
        firestore: fakeFirestore,
        clock: clock,
      );
      await syncService.sync(profile: profile);

      clock.advance(const Duration(minutes: 5));
      await LocalDataStoreHelper.wipeFinancialData(store);

      expect(await store.syncMetadata.getTombstones(entityType: SyncEntityType.expense), isEmpty);
      expect(await store.syncMetadata.getTombstones(entityType: SyncEntityType.category), isEmpty);

      clock.advance(const Duration(minutes: 5));
      await syncService.sync(profile: profile);

      final remoteExpSnap = await fakeFirestore
          .collection('users')
          .doc('uid-h1')
          .collection('expenses')
          .doc('exp-h1')
          .get();
      expect(remoteExpSnap.data()?['deleted_at'], isNull);
    });

    test(
      'H2: inbound sync deletes custom category after deleting referencing expense cleanly',
      () async {
        const catId = CategoryId.fromTrusted('cat-custom-h2');
        const expId = ExpenseId.fromTrusted('exp-h2');
        final customCat = Category(
          id: catId,
          name: 'To Delete',
          iconKey: 'star',
          colorKey: 'indigo',
        );
        final expense = Expense(
          id: expId,
          title: 'Linked Expense',
          amount: const Money.fromCents(1500),
          recurrence: Monthly(12),
          categoryIds: const [catId],
          startDate: baseTime,
        );
        await store.categories.saveCategory(customCat);
        await store.expenses.saveExpense(expense);

        final profile = UserProfile(
          id: const UserProfileId('uid-h2'),
          email: 'pro@alnetto.app',
          isGuest: false,
          tier: SubscriptionTier.pro,
          themeMode: ProfileThemeMode.system,
          cloudSyncEnabled: true,
          createdAt: baseTime,
          updatedAt: baseTime,
        );
        final syncService = FirestoreCloudSyncService(
          dataStore: store,
          firestore: fakeFirestore,
          clock: clock,
        );
        await syncService.sync(profile: profile);

        clock.advance(const Duration(minutes: 10));
        final deleteIso = clock.now().toUtc().toIso8601String();
        final userDoc = fakeFirestore.collection('users').doc('uid-h2');
        await userDoc.collection('expenses').doc('exp-h2').update({
          'deleted_at': deleteIso,
          'updated_at': deleteIso,
        });
        await userDoc.collection('categories').doc('cat-custom-h2').update({
          'deleted_at': deleteIso,
          'updated_at': deleteIso,
        });

        await syncService.sync(profile: profile);

        expect(await store.expenses.getExpenseById(expId), isNull);
        expect(await store.categories.getCategoryById(catId), isNull);
      },
    );

    test(
      'M6: clearLocalData and unlinkGoogleAccount(clearLocalData: true) wait for active sync',
      () async {
        final connectivity = FakeNetworkConnectivityService();
        addTearDown(connectivity.dispose);
        await ensureDefaultProfileSeeded(store.userProfiles, clock: clock);

        final secondBlocker = Completer<void>();
        final secondContainer = ProviderContainer(
          overrides: [
            clockProvider.overrideWithValue(clock),
            dataStoreProvider.overrideWithValue(store),
            authServiceProvider.overrideWithValue(FakeAuthService()),
            authStorageProvider.overrideWithValue(
              InMemoryAuthStorage(
                initial: const AuthenticatedAuthState(
                  user: GoogleAuthUser(id: 'uid-m6', email: 'pro@alnetto.app'),
                ),
              ),
            ),
            networkConnectivityServiceProvider.overrideWithValue(connectivity),
            cloudSyncServiceProvider.overrideWithValue(
              _DelayedInboundSyncService(dataStore: store, blocker: secondBlocker),
            ),
          ],
        );
        final sub = secondContainer.listen(profileControllerProvider, (_, _) {});
        addTearDown(() {
          sub.close();
          secondContainer.dispose();
        });

        await secondContainer.read(profileControllerProvider.future);
        final secondController = secondContainer.read(profileControllerProvider.notifier);
        await store.userProfiles.saveProfile(
          (await store.userProfiles.getProfile())!.copyWith(
            id: const UserProfileId('uid-m6'),
            email: 'pro@alnetto.app',
            isGuest: false,
            tier: SubscriptionTier.pro,
            cloudSyncEnabled: true,
          ),
        );

        final syncFuture = secondController.syncNow();
        await pumpEventQueue();

        var wipeCompleted = false;
        final wipeFuture = secondController.unlinkGoogleAccount(clearLocalData: true).then((_) {
          wipeCompleted = true;
        });
        await pumpEventQueue();
        expect(wipeCompleted, isFalse);

        secondBlocker.complete();
        await Future.wait([syncFuture, wipeFuture]);

        expect(wipeCompleted, isTrue);
        expect(await store.expenses.getExpenses(), isEmpty);
      },
    );
  });
}
