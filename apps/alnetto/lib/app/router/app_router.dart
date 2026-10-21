import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/app/router/not_found_screen.dart';
import 'package:alnetto/features/auth/application/auth_controller.dart';
import 'package:alnetto/features/auth/domain/auth_state.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Provider exposing the declarative application [GoRouter].
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final authNotifier = ValueNotifier<AuthState>(ref.watch(authControllerProvider));
  ref
    ..listen(authControllerProvider, (_, next) {
      authNotifier.value = next;
    })
    ..onDispose(authNotifier.dispose);

  return GoRouter(
    initialLocation: '/welcome',
    refreshListenable: authNotifier,
    routes: $appRoutes,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final isWelcomeRoute = state.uri.path == '/welcome';

      if (!authState.isAuthenticated) {
        return isWelcomeRoute ? null : '/welcome';
      }

      if (isWelcomeRoute || state.uri.path == '/') {
        return '/dashboard';
      }

      return null;
    },
    errorBuilder: (context, state) => NotFoundScreen(error: state.error),
  );
}
