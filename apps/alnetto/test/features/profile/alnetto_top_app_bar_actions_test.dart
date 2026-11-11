import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/presentation/widgets/alnetto_top_app_bar_actions.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_bottom_sheet.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

class _MockProfileController extends ProfileController {
  _MockProfileController(this._state);
  final ProfileState _state;
  bool toggleThemeCalled = false;

  @override
  Stream<ProfileState> build() => Stream.value(_state);

  @override
  Future<void> toggleTheme(Brightness currentPlatformBrightness) async {
    toggleThemeCalled = true;
  }
}

void main() {
  final guestProfile = UserProfile(
    id: const UserProfileId('usr_1'),
    isGuest: true,
    tier: SubscriptionTier.free,
    themeMode: ProfileThemeMode.system,
    cloudSyncEnabled: false,
    createdAt: kFixtureReferenceDate,
    updatedAt: kFixtureReferenceDate,
  );

  group('AlNettoTopAppBarActions Widget Tests', () {
    testWidgets('renders all three actions and verifies 48x48dp touch targets', (tester) async {
      final mockController = _MockProfileController(
        ProfileState(profile: guestProfile, totalExpensesCount: 0),
      );

      await tester.pumpAlNetto(
        overrides: [profileControllerProvider.overrideWith(() => mockController)],
        child: Scaffold(appBar: AppBar(actions: const [AlNettoTopAppBarActions()])),
      );

      // Verify all 3 icons rendered
      expect(find.byIcon(Icons.cloud_off_rounded), findsOneWidget);
      expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
      expect(find.byType(CircleAvatar), findsOneWidget);

      // Verify 48x48dp touch targets
      final iconButtons = tester.widgetList<IconButton>(find.byType(IconButton)).toList();
      expect(iconButtons.length, greaterThanOrEqualTo(3));
      for (final btn in iconButtons) {
        expect(btn.constraints?.minWidth, greaterThanOrEqualTo(48.0));
        expect(btn.constraints?.minHeight, greaterThanOrEqualTo(48.0));
      }
    });

    testWidgets('tapping theme button toggles theme', (tester) async {
      final mockController = _MockProfileController(
        ProfileState(profile: guestProfile, totalExpensesCount: 0),
      );

      await tester.pumpAlNetto(
        overrides: [profileControllerProvider.overrideWith(() => mockController)],
        child: Scaffold(appBar: AppBar(actions: const [AlNettoTopAppBarActions()])),
      );

      final themeButton = find.byTooltip('Cambia tema (Chiaro/Scuro)');
      expect(themeButton, findsOneWidget);
      await tester.tap(themeButton);
      await tester.pump();

      expect(mockController.toggleThemeCalled, isTrue);
    });

    testWidgets('tapping profile avatar opens ProfileBottomSheet', (tester) async {
      final mockController = _MockProfileController(
        ProfileState(profile: guestProfile, totalExpensesCount: 0),
      );

      await tester.pumpAlNetto(
        overrides: [profileControllerProvider.overrideWith(() => mockController)],
        child: Scaffold(appBar: AppBar(actions: const [AlNettoTopAppBarActions()])),
      );

      final avatarButton = find.byTooltip('Apri profilo e impostazioni');
      expect(avatarButton, findsOneWidget);
      await tester.tap(avatarButton);
      await tester.pumpAndSettle();

      expect(find.byType(ProfileBottomSheet), findsOneWidget);
    });

    testWidgets('renders cloud sync icon and tooltip corresponding to CloudSyncStatus', (
      tester,
    ) async {
      final store = AlNettoDataStore.inMemory();
      addTearDown(store.close);

      final googleProfile = guestProfile.copyWith(
        id: const UserProfileId('usr_google'),
        isGuest: false,
        cloudSyncEnabled: true,
      );

      // 1. Synced
      final syncedController = _MockProfileController(
        ProfileState(profile: googleProfile, totalExpensesCount: 10),
      );
      await tester.pumpAlNetto(
        store: store,
        overrides: [profileControllerProvider.overrideWith(() => syncedController)],
        child: Scaffold(appBar: AppBar(actions: const [AlNettoTopAppBarActions()])),
      );
      expect(find.byIcon(Icons.cloud_done_rounded), findsOneWidget);
      expect(find.byTooltip('Stato sincronizzazione Cloud'), findsOneWidget);

      // 2. Syncing
      final syncingController = _MockProfileController(
        ProfileState(profile: googleProfile, totalExpensesCount: 10, isSyncing: true),
      );
      await tester.pumpAlNetto(
        store: store,
        overrides: [profileControllerProvider.overrideWith(() => syncingController)],
        child: Scaffold(appBar: AppBar(actions: const [AlNettoTopAppBarActions()])),
      );
      expect(find.byIcon(Icons.sync_rounded), findsOneWidget);
      expect(find.byTooltip('Sincronizzazione in corso...'), findsOneWidget);

      // 3. Offline Pending
      final offlineController = _MockProfileController(
        ProfileState(profile: googleProfile, totalExpensesCount: 10, isOfflinePending: true),
      );
      await tester.pumpAlNetto(
        store: store,
        overrides: [profileControllerProvider.overrideWith(() => offlineController)],
        child: Scaffold(appBar: AppBar(actions: const [AlNettoTopAppBarActions()])),
      );
      expect(find.byIcon(Icons.cloud_queue_rounded), findsOneWidget);
      expect(find.byTooltip('Dispositivo offline: modifiche salvate in locale'), findsOneWidget);

      // 4. Error
      final errorController = _MockProfileController(
        ProfileState(profile: googleProfile, totalExpensesCount: 10, syncError: 'Sync error'),
      );
      await tester.pumpAlNetto(
        store: store,
        overrides: [profileControllerProvider.overrideWith(() => errorController)],
        child: Scaffold(appBar: AppBar(actions: const [AlNettoTopAppBarActions()])),
      );
      expect(find.byIcon(Icons.cloud_sync_rounded), findsOneWidget);
      expect(find.byTooltip('Errore durante la sincronizzazione cloud'), findsOneWidget);
    });
  });
}
