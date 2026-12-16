import 'dart:async';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/data/fake_auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:alnetto/features/profile/application/local_user_data_summary.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto/features/profile/presentation/widgets/account_flow_dialogs.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_bottom_sheet.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_dialogs.dart';
import 'package:alnetto/features/settings/presentation/screens/settings_screen.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

class _OfflinePendingSyncService implements CloudSyncService {
  @override
  Future<RemoteAccountInfo?> fetchRemoteAccountInfo({required String userId}) async =>
      const RemoteAccountInfo(tier: SubscriptionTier.pro, hasCloudData: true);

  @override
  Future<DateTime> sync({required UserProfile profile}) async => kFixtureReferenceDate;

  @override
  Future<void> deleteCloudData({required String userId}) async {}
}

void main() {
  group('Auth & Account Flow UI Integration Tests', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;
    late FakeNetworkConnectivityService fakeConnectivity;

    setUp(() async {
      fakeClock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: fakeClock);
      fakeConnectivity = FakeNetworkConnectivityService();
      await ensureDefaultCategoriesSeeded(store.categories);
      final seeded = await ensureDefaultProfileSeeded(store.userProfiles, clock: fakeClock);
      await store.userProfiles.saveProfile(
        seeded.withTelemetryConsent(analyticsConsent: false, crashlyticsConsent: false),
      );

      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.platformDispatcher.views.first.physicalSize = const Size(1080, 2400);
      binding.platformDispatcher.views.first.devicePixelRatio = 2.0;
    });

    tearDown(() async {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.platformDispatcher.views.first.resetPhysicalSize();
      binding.platformDispatcher.views.first.resetDevicePixelRatio();
      await fakeConnectivity.dispose();
      await store.close();
    });

    Future<void> seedSampleExpense() async {
      await store.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-local-1'),
          title: 'Abbonamento Musica',
          amount: const Money.fromCents(1099),
          recurrence: Monthly(1),
          categoryIds: const [SystemCategories.subscriptionsId],
          startDate: fakeClock.now(),
        ),
      );
    }

    testWidgets(
      'WelcomeScreen shows localized SnackBar on SSO failure and stays silent on cancel',
      (tester) async {
        final fakeAuth = FakeAuthService()..shouldFailOnSignIn = true;
        addTearDown(fakeAuth.dispose);

        await tester.pumpAlNetto(
          store: store,
          clock: fakeClock,
          initialAuthState: const UnauthenticatedAuthState(),
          overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
          child: const WelcomeScreen(),
        );

        final googleFinder = find.text('Continua con Google');
        await tester.ensureVisible(googleFinder);
        await tester.tap(googleFinder);
        await tester.pumpAndSettle();

        expect(
          find.text(
            "Connessione assente o instabile durante l'accesso con Google. Riprova tra poco.",
          ),
          findsOneWidget,
        );
        expect((await store.userProfiles.getProfile())?.isGuest, isTrue);

        // Dismiss SnackBar and verify silent user cancellation shows no error SnackBar
        ScaffoldMessenger.of(tester.element(find.byType(WelcomeScreen))).clearSnackBars();
        await tester.pump();
        fakeAuth
          ..shouldFailOnSignIn = false
          ..shouldCancelOnSignIn = true;

        await tester.tap(googleFinder);
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsNothing);
      },
    );

    testWidgets(
      'SettingsScreen shows merge dialog when local data exists and handles keep, clear, cancel',
      (tester) async {
        await seedSampleExpense();
        final fakeAuth = FakeAuthService();
        addTearDown(fakeAuth.dispose);

        await tester.pumpAlNetto(
          store: store,
          clock: fakeClock,
          overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
          child: const SettingsScreen(),
        );

        final linkFinder = find.text('Collega account Google');
        await tester.scrollUntilVisible(linkFinder, 100);
        await tester.tap(linkFinder);
        await tester.pumpAndSettle();

        // Merge confirmation dialog appears instead of silent merge
        expect(find.text('Dati locali presenti sul dispositivo'), findsOneWidget);
        expect(find.text('1 spesa salvata in locale'), findsOneWidget);

        // Cancel aborts linking AND cleans up Firebase/Google session
        await tester.tap(find.text('Annulla'));
        await tester.pumpAndSettle();
        expect(fakeAuth.signOutCallCount, equals(1));
        expect((await store.userProfiles.getProfile())?.isGuest, isTrue);
        expect((await store.expenses.getExpenses()).length, equals(1));

        // Keep and merge retains local expense under linked account
        await tester.tap(linkFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mantieni e collega i dati locali'));
        await tester.pumpAndSettle();
        expect((await store.userProfiles.getProfile())?.isGuest, isFalse);
        expect((await store.expenses.getExpenses()).length, equals(1));
      },
    );

    testWidgets('SettingsScreen warns on cross-account Google switch and wipes when requested', (
      tester,
    ) async {
      await seedSampleExpense();
      final storage = InMemoryAuthStorage(
        initial: const AuthenticatedAuthState(user: GuestAuthUser()),
      );
      await storage.saveLastGoogleAccountHint(
        const PreviousGoogleAccountHint(id: 'alice-id', email: 'alice@gmail.com'),
      );

      final fakeAuth = FakeAuthService()
        ..defaultUser = const GoogleAuthUser(
          id: 'bob-id',
          email: 'bob@gmail.com',
          displayName: 'Bob',
        );
      addTearDown(fakeAuth.dispose);

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        authStorage: storage,
        overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
        child: const SettingsScreen(),
      );

      final linkFinder = find.text('Collega account Google');
      await tester.scrollUntilVisible(linkFinder, 100);
      await tester.tap(linkFinder);
      await tester.pumpAndSettle();

      expect(find.text('Cambio account Google rilevato'), findsOneWidget);
      expect(find.textContaining('alice@gmail.com'), findsOneWidget);
      expect(find.textContaining('bob@gmail.com'), findsOneWidget);

      await tester.tap(find.text('Rimuovi dati locali e procedi'));
      await tester.pumpAndSettle();

      expect(await store.expenses.getExpenses(), isEmpty);
      expect((await store.userProfiles.getProfile())?.email, equals('bob@gmail.com'));
    });

    testWidgets(
      'ProfileBottomSheet Model 1 sign-out warns on offlinePending, wipes when checked, and confirms sync OFF',
      (tester) async {
        await seedSampleExpense();
        fakeConnectivity.setConnected(isConnected: false);

        final fakeAuth = FakeAuthService();
        addTearDown(fakeAuth.dispose);

        await tester.pumpAlNetto(
          store: store,
          clock: fakeClock,
          connectivityService: fakeConnectivity,
          overrides: [
            authServiceProvider.overrideWithValue(fakeAuth),
            cloudSyncServiceProvider.overrideWithValue(_OfflinePendingSyncService()),
          ],
          child: const Scaffold(body: ProfileBottomSheet()),
        );

        // Link as PRO while offline -> Cloud Sync is enabled + offlinePending
        final linkFinder = find.text('Collega account Google');
        await tester.scrollUntilVisible(linkFinder, 50, scrollable: find.byType(Scrollable).first);
        await tester.tap(linkFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mantieni e collega i dati locali'));
        await tester.pumpAndSettle();

        // Scroll up to PRO Cloud Sync switch and try turning OFF -> opens confirmation dialog
        await tester.drag(find.byType(ListView).first, const Offset(0, 400));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();

        expect(find.text('Disattivare la sincronizzazione Cloud?'), findsOneWidget);
        expect(find.textContaining('modifiche locali in attesa'), findsOneWidget);
        await tester.tap(find.text('Annulla'));
        await tester.pumpAndSettle();
        expect((await store.userProfiles.getProfile())?.cloudSyncEnabled, isTrue);

        // Clear active SnackBar so bottom tile isn't covered, then open Model 1 sign-out dialog
        ScaffoldMessenger.of(tester.element(find.byType(ProfileBottomSheet))).clearSnackBars();
        await tester.pumpAndSettle();

        final signOutFinder = find.text('Esci');
        await tester.scrollUntilVisible(
          signOutFinder,
          50,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(signOutFinder);
        await tester.pumpAndSettle();
        await tester.tap(signOutFinder);
        await tester.pumpAndSettle();

        expect(find.text("Scollegare l'account Google?"), findsOneWidget);
        expect(find.textContaining('modifiche locali non ancora sincronizzate'), findsOneWidget);

        await tester.tap(find.text('Rimuovi anche i dati locali da questo dispositivo'));
        await tester.pump();
        await tester.tap(find.text('Scollega'));
        await tester.pumpAndSettle();

        expect((await store.userProfiles.getProfile())?.isGuest, isTrue);
        expect(await store.expenses.getExpenses(), isEmpty);
      },
    );

    testWidgets('Account dialogs render cleanly without overflow at 200% text scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        child: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                TextButton(
                  onPressed: () => unawaited(
                    showLinkGoogleLocalDataDialog(
                      context,
                      email: 'mario.rossi@gmail.com',
                      summary: const LocalUserDataSummary(
                        expensesCount: 3,
                        incomeOverridesCount: 1,
                        customCategoriesCount: 1,
                        hiddenSystemCategoriesCount: 0,
                        hasBaseIncome: true,
                      ),
                    ),
                  ),
                  child: const Text('Open Link'),
                ),
                TextButton(
                  onPressed: () =>
                      unawaited(showDisableCloudSyncDialog(context, isOfflinePending: true)),
                  child: const Text('Open Sync Off'),
                ),
                TextButton(
                  onPressed: () => unawaited(
                    showSignOutConfirmationDialog(
                      context,
                      email: 'mario.rossi@gmail.com',
                      isOfflinePending: true,
                    ),
                  ),
                  child: const Text('Open SignOut'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Link'));
      await tester.pumpAndSettle();
      expect(find.text('Dati locali presenti sul dispositivo'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Sync Off'));
      await tester.pumpAndSettle();
      expect(find.text('Disattivare la sincronizzazione Cloud?'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open SignOut'));
      await tester.pumpAndSettle();
      expect(find.text("Scollegare l'account Google?"), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('GoRouter preserves /settings route during Guest -> Google transition', (
      tester,
    ) async {
      final fakeAuth = FakeAuthService();
      addTearDown(fakeAuth.dispose);

      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
      );

      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/settings');
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      final linkFinder = find.text('Collega account Google');
      await tester.scrollUntilVisible(linkFinder, 100);
      await tester.tap(linkFinder);
      await tester.pumpAndSettle();

      // Still on SettingsScreen after linking Google (router did not recreate/reset to /)
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.text('mario.rossi@gmail.com'), findsOneWidget);
    });
  });
}
