import 'dart:convert';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/data/fake_auth_service.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:alnetto/features/profile/infrastructure/pro_waitlist_service.dart';
import 'package:alnetto/features/profile/presentation/widgets/pro_paywall_bottom_sheet.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_bottom_sheet.dart';
import 'package:alnetto/features/settings/application/data_export_import_service.dart';
import 'package:alnetto/features/settings/infrastructure/file_transfer_service.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_pro_banner.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_pro_gate_dialog.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('AlNetto PRO Paywall Entry Points & Sync Escape Hatch', () {
    late AlNettoDataStore store;
    late FakeClock clock;
    late FakeProWaitlistService waitlistService;
    late FakeNetworkConnectivityService connectivity;
    late FakeAuthService fakeAuth;

    setUp(() async {
      clock = FakeClock(kFixtureReferenceDate);
      store = AlNettoDataStore.inMemory(clock: clock);
      waitlistService = FakeProWaitlistService(clock: clock);
      connectivity = FakeNetworkConnectivityService();
      fakeAuth = FakeAuthService();
      await ensureDefaultCategoriesSeeded(store.categories);
      await ensureDefaultProfileSeeded(store.userProfiles, clock: clock);

      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.platformDispatcher.views.first.physicalSize = const Size(1080, 2400);
      binding.platformDispatcher.views.first.devicePixelRatio = 2.0;
    });

    tearDown(() async {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.platformDispatcher.views.first.resetPhysicalSize();
      binding.platformDispatcher.views.first.resetDevicePixelRatio();
      fakeAuth.dispose();
      await connectivity.dispose();
      await store.close();
    });

    testWidgets(
      'ProfileBottomSheet AlNetto PRO item opens ProPaywallBottomSheet with profileMenu source',
      (tester) async {
        await tester.pumpAlNetto(
          store: store,
          clock: clock,
          connectivityService: connectivity,
          overrides: [proWaitlistServiceProvider.overrideWithValue(waitlistService)],
          child: const Scaffold(body: ProfileBottomSheet()),
        );

        await tester.tap(find.text('AlNetto PRO'));
        await tester.pumpAndSettle();

        expect(find.byType(ProPaywallBottomSheet), findsOneWidget);
        expect(waitlistService.viewedSources, equals([ProPaywallSource.profileMenu]));
      },
    );

    testWidgets(
      'ProfileBottomSheet sync switch opens ProPaywallBottomSheet for Guest and clears legacy Free sync',
      (tester) async {
        await tester.pumpAlNetto(
          store: store,
          clock: clock,
          connectivityService: connectivity,
          overrides: [proWaitlistServiceProvider.overrideWithValue(waitlistService)],
          child: const Scaffold(body: ProfileBottomSheet()),
        );

        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();

        expect(find.byType(ProPaywallBottomSheet), findsOneWidget);
        expect(waitlistService.viewedSources, equals([ProPaywallSource.cloudSyncGate]));

        // Close sheet, seed a legacy Free profile stuck with cloudSyncEnabled: true, and toggle OFF.
        await tester.tap(
          find.descendant(
            of: find.byType(ProPaywallBottomSheet),
            matching: find.byIcon(Icons.close_rounded),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ProfileBottomSheet)),
        );
        await container
            .read(authControllerProvider.notifier)
            .syncSessionState(
              const AuthenticatedAuthState(
                user: GoogleAuthUser(id: 'uid-legacy-free', email: 'legacy@gmail.com'),
              ),
            );
        final current = await store.userProfiles.getProfile();
        await store.userProfiles.saveProfile(
          current!.copyWith(
            id: const UserProfileId('uid-legacy-free'),
            email: 'legacy@gmail.com',
            isGuest: false,
            tier: SubscriptionTier.free,
            cloudSyncEnabled: true,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();

        expect((await store.userProfiles.getProfile())?.cloudSyncEnabled, isFalse);
        expect(find.byType(ProPaywallBottomSheet), findsNothing);
        expect(
          find.text('Sincronizzazione Cloud disattivata. I dati locali sono al sicuro.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'DataImportProBanner and DataImportProGateDialog open ProPaywallBottomSheet with aiImportGate',
      (tester) async {
        final fileTransfer = FakeFileTransferService()
          ..queuedPickFiles.add(
            PickedTransferFile(
              name: 'unrecognized_bank.csv',
              bytes: utf8.encode('Data,Descrizione,Addebito\n2026-11-01,Palestra,49.90\n'),
            ),
          );

        await tester.pumpAlNetto(
          store: store,
          clock: clock,
          connectivityService: connectivity,
          overrides: [
            proWaitlistServiceProvider.overrideWithValue(waitlistService),
            fileTransferServiceProvider.overrideWithValue(fileTransfer),
          ],
          child: const Scaffold(body: DataImportBottomSheet()),
        );

        expect(find.textContaining('Gemini 3.5 Flash-Lite'), findsNothing);
        expect(find.textContaining('In arrivo con PRO'), findsOneWidget);

        await tester.tap(find.byType(DataImportProBanner));
        await tester.pumpAndSettle();

        expect(find.byType(ProPaywallBottomSheet), findsOneWidget);
        expect(waitlistService.viewedSources, equals([ProPaywallSource.aiImportGate]));

        await tester.tap(
          find.descendant(
            of: find.byType(ProPaywallBottomSheet),
            matching: find.byIcon(Icons.close_rounded),
          ),
        );
        await tester.pumpAndSettle();

        // Trigger PRO gate dialog on unrecognized tabular import for a Free user.
        await tester.tap(find.text('Seleziona file (.xlsx, .csv, .json)'));
        await tester.pumpAndSettle();

        expect(find.byType(DataImportProGateDialog), findsOneWidget);
        expect(find.textContaining('Gemini 3.5 Flash-Lite'), findsNothing);
        expect(find.text('In arrivo con AlNetto PRO'), findsOneWidget);
        await tester.tap(find.text('Accesso anticipato PRO'));
        await tester.pumpAndSettle();

        expect(find.byType(DataImportProGateDialog), findsNothing);
        expect(find.byType(ProPaywallBottomSheet), findsOneWidget);
        expect(
          waitlistService.viewedSources,
          equals([ProPaywallSource.aiImportGate, ProPaywallSource.aiImportGate]),
        );
      },
    );
  });
}
