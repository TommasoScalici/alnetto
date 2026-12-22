import 'package:alnetto/app/shell/app_shell_scaffold.dart';
import 'package:alnetto/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:alnetto/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_detail_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:alnetto/features/onboarding/presentation/screens/privacy_consent_screen.dart';
import 'package:alnetto/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/categories_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/settings_screen.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

part 'app_routes.g.dart';

/// Root navigator key used by full-screen routes that must present above the bottom navigation bar.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

@TypedStatefulShellRoute<AppShellRouteData>(
  branches: <TypedStatefulShellBranch<StatefulShellBranchData>>[
    TypedStatefulShellBranch<DashboardBranchData>(
      routes: <TypedRoute<RouteData>>[TypedGoRoute<DashboardRoute>(path: '/dashboard')],
    ),
    TypedStatefulShellBranch<ExpensesBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ExpensesRoute>(
          path: '/expenses',
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<NewExpenseRoute>(path: 'new'),
            TypedGoRoute<ExpenseDetailRoute>(
              path: ':id',
              routes: <TypedRoute<RouteData>>[TypedGoRoute<EditExpenseRoute>(path: 'edit')],
            ),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<AnalyticsBranchData>(
      routes: <TypedRoute<RouteData>>[TypedGoRoute<AnalyticsRoute>(path: '/analytics')],
    ),
    TypedStatefulShellBranch<SettingsBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<SettingsRoute>(
          path: '/settings',
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<CategoriesRoute>(path: 'categories'),
            TypedGoRoute<DesignSystemShowcaseRoute>(path: 'design-system'),
          ],
        ),
      ],
    ),
  ],
)
class AppShellRouteData extends StatefulShellRouteData {
  const AppShellRouteData();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return AppShellScaffold(navigationShell: navigationShell);
  }
}

class DashboardBranchData extends StatefulShellBranchData {
  const DashboardBranchData();
}

class ExpensesBranchData extends StatefulShellBranchData {
  const ExpensesBranchData();
}

class AnalyticsBranchData extends StatefulShellBranchData {
  const AnalyticsBranchData();
}

class SettingsBranchData extends StatefulShellBranchData {
  const SettingsBranchData();
}

class DashboardRoute extends GoRouteData with $DashboardRoute {
  const DashboardRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const DashboardScreen();
}

class ExpensesRoute extends GoRouteData with $ExpensesRoute {
  const ExpensesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const ExpensesScreen();
}

class NewExpenseRoute extends GoRouteData with $NewExpenseRoute {
  const NewExpenseRoute();

  /// Presents above the bottom navigation shell so `UnsavedChangesGuard` cannot be bypassed.
  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) => const ExpenseFormScreen();
}

class ExpenseDetailRoute extends GoRouteData with $ExpenseDetailRoute {
  const ExpenseDetailRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => ExpenseDetailScreen(expenseId: id);
}

class EditExpenseRoute extends GoRouteData with $EditExpenseRoute {
  const EditExpenseRoute({required this.id});

  /// Presents above the bottom navigation shell so `UnsavedChangesGuard` cannot be bypassed.
  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ExpenseFormScreen(key: ValueKey(id), expenseId: id);
}

class AnalyticsRoute extends GoRouteData with $AnalyticsRoute {
  const AnalyticsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const AnalyticsScreen();
}

class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const SettingsScreen();
}

class CategoriesRoute extends GoRouteData with $CategoriesRoute {
  const CategoriesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const CategoriesScreen();
}

class DesignSystemShowcaseRoute extends GoRouteData with $DesignSystemShowcaseRoute {
  const DesignSystemShowcaseRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const DesignSystemShowcaseScreen();
}

@TypedGoRoute<WelcomeRoute>(path: '/welcome')
class WelcomeRoute extends GoRouteData with $WelcomeRoute {
  const WelcomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const WelcomeScreen();
}

@TypedGoRoute<PrivacyConsentRoute>(path: '/privacy-consent')
class PrivacyConsentRoute extends GoRouteData with $PrivacyConsentRoute {
  const PrivacyConsentRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const PrivacyConsentScreen();
}
