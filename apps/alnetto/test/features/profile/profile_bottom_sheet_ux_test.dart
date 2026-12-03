import 'package:alnetto/features/auth/data/auth_storage.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_bottom_sheet.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_bottom_sheet.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('ProfileBottomSheet UX symmetry', () {
    testWidgets('exposes both Export and Import actions and opens DataImportBottomSheet', (
      tester,
    ) async {
      await tester.pumpAlNetto(
        child: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => ProfileBottomSheet.show(context),
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Esporta dati e spese'), findsOneWidget);
      expect(find.text('Importa dati e spese'), findsOneWidget);

      await tester.tap(find.text('Importa dati e spese'));
      await tester.pumpAndSettle();
      expect(find.byType(DataImportBottomSheet), findsOneWidget);
    });

    testWidgets('pops ProfileBottomSheet after confirmed sign-out', (tester) async {
      const authState = AuthenticatedAuthState(
        user: GoogleAuthUser(id: 'u-1', email: 'test@example.com', displayName: 'Test User'),
      );
      final clock = FakeClock(DateTime(2026, 6, 10));
      final store = AlNettoDataStore.inMemory(clock: clock);
      addTearDown(store.close);
      await store.userProfiles.saveProfile(
        UserProfile(
          id: UserProfileId.fromTrusted('u-1'),
          isGuest: false,
          tier: SubscriptionTier.free,
          themeMode: ProfileThemeMode.system,
          cloudSyncEnabled: false,
          email: 'test@example.com',
          displayName: 'Test User',
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
      );
      await tester.pumpAlNetto(
        store: store,
        clock: clock,
        initialAuthState: authState,
        authStorage: InMemoryAuthStorage(initial: authState),
        child: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => ProfileBottomSheet.show(context),
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileBottomSheet), findsOneWidget);

      final signOutTile = find.text('Esci');
      await tester.scrollUntilVisible(
        signOutTile,
        120,
        scrollable: find.descendant(
          of: find.byType(ProfileBottomSheet),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(signOutTile);
      await tester.pumpAndSettle();
      await tester.tap(signOutTile);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Scollega'));
      await tester.pumpAndSettle();

      expect(find.byType(ProfileBottomSheet), findsNothing);
    });
  });
}
