import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/router/app_router.dart';
import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/app/router/deep_link_uri.dart';
import 'package:alnetto/app/router/not_found_screen.dart';
import 'package:alnetto/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:alnetto/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_detail_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:alnetto/features/onboarding/presentation/screens/privacy_consent_screen.dart';
import 'package:alnetto/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/categories_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/settings_screen.dart';
import 'package:alnetto/main.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../helpers/pump_alnetto.dart';

void main() {
  group('App Router & Shell Navigation Tests', () {
    late AlNettoDataStore inMemoryStore;

    setUp(() {
      inMemoryStore = AlNettoDataStore.inMemory();
    });

    tearDown(() async {
      await inMemoryStore.close();
    });

    Future<void> pumpTestApp(WidgetTester tester, {List<Override> overrides = const []}) async {
      await tester.pumpAlNetto(store: inMemoryStore, overrides: overrides);
    }

    testWidgets('initial location defaults to /dashboard and renders DashboardScreen', (
      tester,
    ) async {
      await pumpTestApp(tester);

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.text('Dashboard'), findsWidgets);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('unauthenticated session redirects to /welcome and renders WelcomeScreen', (
      tester,
    ) async {
      await tester.pumpAlNetto(
        store: inMemoryStore,
        initialAuthState: const UnauthenticatedAuthState(),
      );

      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.text('Al Netto per te'), findsWidgets);
      expect(find.text('Accedi come Ospite'), findsOneWidget);
    });

    testWidgets('guest login on WelcomeScreen transitions to /dashboard', (tester) async {
      await tester.pumpAlNetto(
        store: inMemoryStore,
        initialAuthState: const UnauthenticatedAuthState(),
      );

      expect(find.byType(WelcomeScreen), findsOneWidget);

      final guestButton = find.text('Accedi come Ospite');
      await tester.ensureVisible(guestButton);
      await tester.tap(guestButton);
      await tester.pumpAndSettle();

      expect(find.byType(DashboardScreen), findsOneWidget);
    });

    testWidgets('switches branches via bottom NavigationBar', (tester) async {
      await pumpTestApp(tester);

      // Tap 'Spese'
      await tester.tap(find.text('Spese'));
      await tester.pumpAndSettle();
      expect(find.byType(ExpensesScreen), findsOneWidget);

      // Tap 'Analisi'
      await tester.tap(find.text('Analisi'));
      await tester.pumpAndSettle();
      expect(find.byType(AnalyticsScreen), findsOneWidget);

      // Tap 'Impostazioni'
      await tester.tap(find.text('Impostazioni'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      // Tap 'Dashboard' to return
      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();
      expect(find.byType(DashboardScreen), findsOneWidget);
    });

    testWidgets('navigates to Settings sub-routes: Categories and Design System Showcase', (
      tester,
    ) async {
      await pumpTestApp(tester);

      // Go to Settings tab
      await tester.tap(find.text('Impostazioni'));
      await tester.pumpAndSettle();

      // Tap Categories management
      await tester.ensureVisible(find.text('Gestione categorie'));
      await tester.tap(find.text('Gestione categorie'));
      await tester.pumpAndSettle();

      expect(find.byType(CategoriesScreen), findsOneWidget);
      expect(find.text('Gestione categorie'), findsOneWidget);

      // Verify internal Design System Showcase route works
      final context = tester.element(find.byType(CategoriesScreen));
      const DesignSystemShowcaseRoute().go(context);
      await tester.pumpAndSettle();

      expect(find.byType(DesignSystemShowcaseScreen), findsOneWidget);
      expect(find.text('Design System Showcase'), findsOneWidget);
    });

    testWidgets('redirects /settings/design-system to /settings when showcase is disabled', (
      tester,
    ) async {
      await pumpTestApp(
        tester,
        overrides: [designSystemShowcaseEnabledProvider.overrideWithValue(false)],
      );

      final context = tester.element(find.byType(DashboardScreen));
      const DesignSystemShowcaseRoute().go(context);
      await tester.pumpAndSettle();

      expect(find.byType(DesignSystemShowcaseScreen), findsNothing);
      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('navigates to Expense sub-routes: new, detail and edit', (tester) async {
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

      // Navigate to new expense
      container.read(appRouterProvider).go('/expenses/new');
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsOneWidget);

      // Navigate to expense detail
      container.read(appRouterProvider).go('/expenses/exp-test-123');
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseDetailScreen), findsOneWidget);
      expect(find.text('Spesa non trovata'), findsOneWidget);

      // Navigate to expense edit
      container.read(appRouterProvider).go('/expenses/exp-test-123/edit');
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
      expect(find.text('Modifica spesa'), findsOneWidget);

      // Navigate to categories management
      container.read(appRouterProvider).go('/settings/categories');
      await tester.pumpAndSettle();
      expect(find.byType(CategoriesScreen), findsOneWidget);
    });

    testWidgets('renders NotFoundScreen on invalid route and returns to Dashboard', (tester) async {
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

      // Trigger unrecognized route
      container.read(appRouterProvider).go('/unknown-route-404');
      await tester.pumpAndSettle();

      expect(find.byType(NotFoundScreen), findsOneWidget);
      expect(find.text('Pagina non trovata'), findsWidgets);
      expect(find.text('Torna alla Dashboard'), findsOneWidget);

      // Tap action button to recover back to dashboard
      await tester.tap(find.text('Torna alla Dashboard'));
      await tester.pumpAndSettle();

      expect(find.byType(DashboardScreen), findsOneWidget);
    });

    test('DeepLinkUri canonicalizes custom-scheme URIs structurally and ignores other schemes', () {
      expect(DeepLinkUri.normalizeAppPath(Uri.parse('alnetto://dashboard')), '/dashboard');
      expect(DeepLinkUri.normalizeAppPath(Uri.parse('alnetto://dashboard/')), '/dashboard');
      expect(DeepLinkUri.normalizeAppPath(Uri.parse('alnetto:///dashboard')), '/dashboard');
      expect(DeepLinkUri.normalizeAppPath(Uri.parse('alnetto://')), '/dashboard');
      expect(DeepLinkUri.normalizeAppPath(Uri.parse('alnetto:///')), '/dashboard');
      expect(DeepLinkUri.normalizeAppPath(Uri.parse('alnetto://expenses/new')), '/expenses/new');
      expect(DeepLinkUri.normalizeAppPath(Uri.parse('alnetto:///expenses/new')), '/expenses/new');
      expect(
        DeepLinkUri.normalizeAppPath(Uri.parse('alnetto://expenses/exp-123')),
        '/expenses/exp-123',
      );
      expect(
        DeepLinkUri.normalizeAppPath(Uri.parse('alnetto://expenses/exp-123/edit')),
        '/expenses/exp-123/edit',
      );
      expect(
        DeepLinkUri.normalizeAppPath(Uri.parse('alnetto://expenses/exp%20123')),
        '/expenses/exp%20123',
      );
      expect(
        DeepLinkUri.normalizeAppPath(Uri.parse('alnetto://expenses/new?source=widget')),
        '/expenses/new?source=widget',
      );
      expect(
        DeepLinkUri.normalizeAppPath(Uri.parse('alnetto://settings/design-system')),
        '/settings/design-system',
      );
      expect(
        DeepLinkUri.normalizeCustomSchemePath(Uri.parse('myapp://items/42'), scheme: 'myapp'),
        '/items/42',
      );
      expect(DeepLinkUri.normalizeCustomSchemePath(Uri.parse('myapp://'), scheme: 'myapp'), '/');
      expect(DeepLinkUri.normalizeAppPath(Uri.parse('https://example.com/dashboard')), isNull);
      expect(DeepLinkUri.normalizeAppPath(Uri.parse('/dashboard')), isNull);
    });

    testWidgets(
      'ACTION_VIEW custom-scheme deep links resolve without 404 when authenticated with consent',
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

        final router = container.read(appRouterProvider);

        await router.routeInformationProvider.didPushRouteInformation(
          RouteInformation(uri: Uri.parse('alnetto://expenses/new')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(NotFoundScreen), findsNothing);
        expect(find.byType(ExpenseFormScreen), findsOneWidget);

        await router.routeInformationProvider.didPushRouteInformation(
          RouteInformation(uri: Uri.parse('alnetto://expenses/exp-test-123')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(NotFoundScreen), findsNothing);
        expect(find.byType(ExpenseDetailScreen), findsOneWidget);

        await router.routeInformationProvider.didPushRouteInformation(
          RouteInformation(uri: Uri.parse('alnetto://dashboard')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(NotFoundScreen), findsNothing);
        expect(find.byType(DashboardScreen), findsOneWidget);
      },
    );

    testWidgets('ACTION_VIEW deep link respects auth, telemetry consent, and showcase guards', (
      tester,
    ) async {
      final unauthContainer = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(inMemoryStore),
          initialAuthStateProvider.overrideWithValue(const UnauthenticatedAuthState()),
        ],
      );
      addTearDown(unauthContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: unauthContainer,
          child: const AlNettoApp(locale: Locale('it')),
        ),
      );
      await tester.pumpAndSettle();

      await unauthContainer
          .read(appRouterProvider)
          .routeInformationProvider
          .didPushRouteInformation(RouteInformation(uri: Uri.parse('alnetto://expenses/new')));
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundScreen), findsNothing);
      expect(find.byType(WelcomeScreen), findsOneWidget);

      // Pending telemetry consent redirects alnetto:// deep link to PrivacyConsentScreen.
      final consentStore = AlNettoDataStore.inMemory();
      addTearDown(consentStore.close);
      await ensureDefaultProfileSeeded(consentStore.userProfiles);

      final consentContainer = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(consentStore),
          initialAuthStateProvider.overrideWithValue(
            const AuthenticatedAuthState(user: GuestAuthUser()),
          ),
        ],
      );
      addTearDown(consentContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: consentContainer,
          child: const AlNettoApp(locale: Locale('it')),
        ),
      );
      await tester.pumpAndSettle();

      await consentContainer
          .read(appRouterProvider)
          .routeInformationProvider
          .didPushRouteInformation(RouteInformation(uri: Uri.parse('alnetto://expenses/new')));
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundScreen), findsNothing);
      expect(find.byType(PrivacyConsentScreen), findsOneWidget);

      // Showcase disabled redirects alnetto://settings/design-system to SettingsScreen.
      final releaseContainer = ProviderContainer(
        overrides: [
          dataStoreProvider.overrideWithValue(inMemoryStore),
          designSystemShowcaseEnabledProvider.overrideWithValue(false),
          initialAuthStateProvider.overrideWithValue(
            const AuthenticatedAuthState(user: GuestAuthUser()),
          ),
        ],
      );
      addTearDown(releaseContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: releaseContainer,
          child: const AlNettoApp(locale: Locale('it')),
        ),
      );
      await tester.pumpAndSettle();

      await releaseContainer
          .read(appRouterProvider)
          .routeInformationProvider
          .didPushRouteInformation(
            RouteInformation(uri: Uri.parse('alnetto://settings/design-system')),
          );
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundScreen), findsNothing);
      expect(find.byType(SettingsScreen), findsOneWidget);
    });
  });
}
