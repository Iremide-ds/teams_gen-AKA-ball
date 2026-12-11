import 'package:ball/src/core/router/app_keys.dart';
import 'package:ball/src/core/router/routes.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: ref.watch(rootNavigatorKeyProvider),
    routes: [for (final route in appRoutes) route.toGoRoute()],
  );
  ref.onDispose(router.dispose);
  return router;
});
