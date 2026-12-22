import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/router/app_router.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto/main.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Expense Form Route Guard Tests', () {
    late AlNettoDataStore inMemoryStore;

    setUp(() {
      inMemoryStore = AlNettoDataStore.inMemory();
    });

    tearDown(() async {
      await inMemoryStore.close();
    });

    testWidgets(
      'hides bottom NavigationBar on /expenses/new so UnsavedChangesGuard cannot be bypassed',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            dataStoreProvider.overrideWithValue(inMemoryStore),
            initialAuthStateProvider.overrideWithValue(
              const AuthenticatedAuthState(user: GuestAuthUser()),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const AlNettoApp(locale: Locale('it')),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(NavigationBar), findsOneWidget);

        await container
            .read(appRouterProvider)
            .routeInformationProvider
            .didPushRouteInformation(RouteInformation(uri: Uri.parse('alnetto://expenses/new')));
        await tester.pumpAndSettle();

        expect(find.byType(ExpenseFormScreen), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
      },
    );
  });
}
