import 'dart:io';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/data/fake_auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto/features/profile/presentation/auth_account_flow_helper.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

class _RecordingCloudSyncService implements CloudSyncService {
  _RecordingCloudSyncService({this.onDelete, this.deleteError});

  final VoidCallback? onDelete;
  final Exception? deleteError;
  final List<String> deletedUserIds = [];

  @override
  Future<RemoteAccountInfo?> fetchRemoteAccountInfo({required String userId}) async => null;

  @override
  Future<DateTime> sync({required UserProfile profile}) async => kFixtureReferenceDate;

  @override
  Future<void> deleteCloudData({required String userId}) async {
    onDelete?.call();
    if (deleteError != null) throw deleteError!;
    deletedUserIds.add(userId);
  }
}

void main() {
  group('B5 Account Deletion & GDPR Compliance Tests', () {
    late AlNettoDataStore store;
    late FakeClock clock;
    late InMemoryAuthStorage authStorage;
    late FakeNetworkConnectivityService connectivity;
    late FakeAuthService fakeAuth;

    setUp(() async {
      clock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: clock);
      authStorage = InMemoryAuthStorage(
        initial: const AuthenticatedAuthState(
          user: GoogleAuthUser(id: 'uid-alice', email: 'alice@gmail.com'),
        ),
      );
      connectivity = FakeNetworkConnectivityService();
      fakeAuth = FakeAuthService(
        initialUser: const GoogleAuthUser(id: 'uid-alice', email: 'alice@gmail.com'),
      );
      await ensureDefaultCategoriesSeeded(store.categories);
      await ensureDefaultProfileSeeded(store.userProfiles, clock: clock);
    });

    tearDown(() async {
      fakeAuth.dispose();
      await connectivity.dispose();
      await store.close();
    });

    Future<void> seedLinkedAliceData() async {
      final profile = await store.userProfiles.getProfile();
      await store.userProfiles.saveProfile(
        profile!.copyWith(
          id: const UserProfileId('uid-alice'),
          email: 'alice@gmail.com',
          isGuest: false,
          tier: SubscriptionTier.pro,
          cloudSyncEnabled: true,
        ),
      );
      await store.incomes.setBaseIncome(const Money.fromCents(250000));
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-alice-1'),
          title: 'Affitto',
          amount: const Money.fromCents(80000),
          recurrence: Monthly(1),
          categoryIds: const [SystemCategories.leasesId],
          startDate: clock.now(),
        ),
      );
      await authStorage.saveLastGoogleAccountHint(
        const PreviousGoogleAccountHint(id: 'uid-alice', email: 'alice@gmail.com'),
      );
    }

    test(
      'FirestoreCloudSyncService.deleteCloudData wipes user tree, waitlist, and chunks >400 docs',
      () async {
        final fakeFirestore = FakeFirebaseFirestore();
        final syncService = FirestoreCloudSyncService(
          dataStore: store,
          firestore: fakeFirestore,
          clock: clock,
        );

        final aliceDoc = fakeFirestore.collection('users').doc('uid-alice');
        await aliceDoc.set({'email': 'alice@gmail.com', 'tier': 'pro'});
        await aliceDoc.collection('categories').doc('cat-1').set({'name': 'Custom'});
        await aliceDoc.collection('income_overrides').doc('ovr-1').set({'amount': 300000});
        for (var i = 0; i < 420; i++) {
          await aliceDoc.collection('expenses').doc('exp-$i').set({'title': 'Expense $i'});
        }
        await fakeFirestore.collection('pro_waitlist').doc('uid-alice').set({
          'uid': 'uid-alice',
          'email': 'alice@gmail.com',
        });

        // Another user's data must remain completely untouched.
        final bobDoc = fakeFirestore.collection('users').doc('uid-bob');
        await bobDoc.set({'email': 'bob@gmail.com'});
        await bobDoc.collection('expenses').doc('exp-bob').set({'title': 'Bob Rent'});

        await syncService.deleteCloudData(userId: 'uid-alice');

        expect((await aliceDoc.get()).exists, isFalse);
        expect((await aliceDoc.collection('expenses').get()).docs, isEmpty);
        expect((await aliceDoc.collection('categories').get()).docs, isEmpty);
        expect((await aliceDoc.collection('income_overrides').get()).docs, isEmpty);
        expect(
          (await fakeFirestore.collection('pro_waitlist').doc('uid-alice').get()).exists,
          isFalse,
        );

        expect((await bobDoc.get()).exists, isTrue);
        expect((await bobDoc.collection('expenses').get()).docs.length, equals(1));
      },
    );

    test('deleteAccountAndData executes re-auth -> cloud delete -> auth delete -> local wipe -> Unauthenticated', () async {
      await seedLinkedAliceData();
      final callOrder = <String>[];

      final syncService = _RecordingCloudSyncService(onDelete: () => callOrder.add('cloud'));
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          authServiceProvider.overrideWithValue(fakeAuth),
          authStorageProvider.overrideWithValue(authStorage),
          networkConnectivityServiceProvider.overrideWithValue(connectivity),
          cloudSyncServiceProvider.overrideWithValue(syncService),
          initialAuthStateProvider.overrideWithValue(
            const AuthenticatedAuthState(
              user: GoogleAuthUser(id: 'uid-alice', email: 'alice@gmail.com'),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final sub = container.listen(profileControllerProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(profileControllerProvider.future);

      final deleted = await container
          .read(profileControllerProvider.notifier)
          .deleteAccountAndData(clearLocalData: true);
      await pumpEventQueue();

      expect(deleted, isTrue);
      expect(fakeAuth.reauthenticateCallCount, equals(1));
      expect(syncService.deletedUserIds, equals(['uid-alice']));
      expect(fakeAuth.deleteAccountCallCount, equals(1));
      expect(callOrder, equals(['cloud']));
      expect(await store.expenses.getExpenses(), isEmpty);
      expect(await store.incomes.getBaseIncome(), isNull);
      expect(await authStorage.loadLastGoogleAccountHint(), isNull);
      expect(container.read(authControllerProvider), isA<UnauthenticatedAuthState>());
      expect(await authStorage.loadSession(), isA<UnauthenticatedAuthState>());
    });

    test(
      'cancelling Google re-authentication aborts without deleting cloud or local data',
      () async {
        await seedLinkedAliceData();
        fakeAuth.shouldCancelReauthentication = true;
        final syncService = _RecordingCloudSyncService();

        final container = ProviderContainer(
          overrides: [
            clockProvider.overrideWithValue(clock),
            dataStoreProvider.overrideWithValue(store),
            authServiceProvider.overrideWithValue(fakeAuth),
            authStorageProvider.overrideWithValue(authStorage),
            networkConnectivityServiceProvider.overrideWithValue(connectivity),
            cloudSyncServiceProvider.overrideWithValue(syncService),
            initialAuthStateProvider.overrideWithValue(
              const AuthenticatedAuthState(
                user: GoogleAuthUser(id: 'uid-alice', email: 'alice@gmail.com'),
              ),
            ),
          ],
        );
        addTearDown(container.dispose);
        final sub = container.listen(profileControllerProvider, (_, _) {});
        addTearDown(sub.close);
        await container.read(profileControllerProvider.future);

        final deleted = await container
            .read(profileControllerProvider.notifier)
            .deleteAccountAndData(clearLocalData: true);
        await pumpEventQueue();

        expect(deleted, isFalse);
        expect(syncService.deletedUserIds, isEmpty);
        expect(fakeAuth.deleteAccountCallCount, equals(0));
        expect((await store.expenses.getExpenses()).length, equals(1));
        expect(container.read(authControllerProvider).user, isA<GoogleAuthUser>());
      },
    );

    test('offline error during cloud deletion aborts before wiping local SQLite data', () async {
      await seedLinkedAliceData();
      final syncService = _RecordingCloudSyncService(
        deleteError: const SocketException('No internet'),
      );

      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(clock),
          dataStoreProvider.overrideWithValue(store),
          authServiceProvider.overrideWithValue(fakeAuth),
          authStorageProvider.overrideWithValue(authStorage),
          networkConnectivityServiceProvider.overrideWithValue(connectivity),
          cloudSyncServiceProvider.overrideWithValue(syncService),
        ],
      );
      addTearDown(container.dispose);
      final sub = container.listen(profileControllerProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(profileControllerProvider.future);

      await expectLater(
        container
            .read(profileControllerProvider.notifier)
            .deleteAccountAndData(clearLocalData: true),
        throwsA(isA<SocketException>()),
      );

      expect(fakeAuth.deleteAccountCallCount, equals(0));
      expect((await store.expenses.getExpenses()).length, equals(1));
      expect(await store.incomes.getBaseIncome(), equals(const Money.fromCents(250000)));
    });

    test(
      'clearLocalData resets local guest data without touching cloud or redirecting to Welcome',
      () async {
        await store.incomes.setBaseIncome(const Money.fromCents(190000));
        final syncService = _RecordingCloudSyncService();

        final container = ProviderContainer(
          overrides: [
            clockProvider.overrideWithValue(clock),
            dataStoreProvider.overrideWithValue(store),
            authServiceProvider.overrideWithValue(fakeAuth),
            authStorageProvider.overrideWithValue(authStorage),
            networkConnectivityServiceProvider.overrideWithValue(connectivity),
            cloudSyncServiceProvider.overrideWithValue(syncService),
            initialAuthStateProvider.overrideWithValue(
              const AuthenticatedAuthState(user: GuestAuthUser()),
            ),
          ],
        );
        addTearDown(container.dispose);
        final sub = container.listen(profileControllerProvider, (_, _) {});
        addTearDown(sub.close);
        await container.read(profileControllerProvider.future);

        await container.read(profileControllerProvider.notifier).clearLocalData();
        await pumpEventQueue();

        expect(syncService.deletedUserIds, isEmpty);
        expect(fakeAuth.deleteAccountCallCount, equals(0));
        expect(await store.incomes.getBaseIncome(), isNull);
        expect(container.read(authControllerProvider).user, isA<GuestAuthUser>());
      },
    );

    testWidgets(
      'deleteAccountWithConfirmation shows confirmation SnackBar on success and network error SnackBar when offline',
      (tester) async {
        await seedLinkedAliceData();
        final offlineSync = _RecordingCloudSyncService(
          deleteError: const SocketException('Offline'),
        );

        await tester.pumpAlNetto(
          store: store,
          clock: clock,
          initialAuthState: const AuthenticatedAuthState(
            user: GoogleAuthUser(id: 'uid-alice', email: 'alice@gmail.com'),
          ),
          overrides: [
            authServiceProvider.overrideWithValue(fakeAuth),
            cloudSyncServiceProvider.overrideWithValue(offlineSync),
          ],
          child: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => FilledButton(
                onPressed: () => AuthAccountFlowHelper.deleteAccountWithConfirmation(context, ref),
                child: const Text('Trigger Delete'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Trigger Delete'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 6));
        await tester.tap(find.text('Elimina tutto definitivamente'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            "Connessione Internet necessaria per eliminare l'account e i dati nel Cloud. Riprova quando sei online.",
          ),
          findsOneWidget,
        );
        expect((await store.expenses.getExpenses()).length, equals(1));
      },
    );

    testWidgets('deleteAccountWithConfirmation shows success SnackBar when deletion completes', (
      tester,
    ) async {
      await seedLinkedAliceData();
      final onlineSync = _RecordingCloudSyncService();

      await tester.pumpAlNetto(
        store: store,
        clock: clock,
        initialAuthState: const AuthenticatedAuthState(
          user: GoogleAuthUser(id: 'uid-alice', email: 'alice@gmail.com'),
        ),
        overrides: [
          authServiceProvider.overrideWithValue(fakeAuth),
          cloudSyncServiceProvider.overrideWithValue(onlineSync),
        ],
        child: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => FilledButton(
              onPressed: () => AuthAccountFlowHelper.deleteAccountWithConfirmation(context, ref),
              child: const Text('Trigger Delete'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trigger Delete'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 6));
      await tester.tap(find.text('Elimina tutto definitivamente'));
      await tester.pumpAndSettle();

      expect(find.text('Account e dati eliminati definitivamente.'), findsOneWidget);
      expect(onlineSync.deletedUserIds, equals(['uid-alice']));
      expect(fakeAuth.deleteAccountCallCount, equals(1));
      expect(await store.expenses.getExpenses(), isEmpty);
    });
  });
}
