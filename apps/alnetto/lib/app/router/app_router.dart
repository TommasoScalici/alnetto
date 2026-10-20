import 'package:alnetto/app/router/app_routes.dart';
import 'package:alnetto/app/router/not_found_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Provider exposing the declarative application [GoRouter].
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: '/dashboard',
    routes: $appRoutes,
    redirect: (context, state) {
      if (state.uri.path == '/') {
        return '/dashboard';
      }
      return null;
    },
    errorBuilder: (context, state) => NotFoundScreen(error: state.error),
  );
}
