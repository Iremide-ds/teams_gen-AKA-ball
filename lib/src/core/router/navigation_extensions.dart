import 'package:ball/src/core/router/routes.dart';
import 'package:ball/src/core/services/logger.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

extension NavigationContextX on BuildContext {
  /// Pushes [route] with [data], logging instead of throwing on failure.
  Future<R?> safelyPush<T extends Object?, R>(
    AppRoute<T> route, [
    T? data,
  ]) async {
    try {
      return await pushNamed<R>(route.name, extra: data);
    } catch (error, stackTrace) {
      AppLogger.error(error, stackTrace);
      return null;
    }
  }

  /// Leaves the current page, falling back to home when nothing is below it.
  void popOrGoHome() {
    if (canPop()) {
      pop();
    } else {
      go(RootRoute().path);
    }
  }
}
