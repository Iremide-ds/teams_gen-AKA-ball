import 'package:ball/src/core/router/app_keys.dart';
import 'package:ball/src/core/services/logger.dart';
import 'package:ball/src/core/theme/app_colors.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(
    navigatorKey: ref.watch(rootNavigatorKeyProvider),
    messengerKey: ref.watch(scaffoldMessengerKeyProvider),
  ),
);

/// Shows in-app messages without requiring a [BuildContext] at the call site.
class NotificationService {
  const NotificationService({
    required this.navigatorKey,
    required this.messengerKey,
  });

  static const errorDisplayDuration = Duration(seconds: 4);

  final GlobalKey<NavigatorState> navigatorKey;
  final GlobalKey<ScaffoldMessengerState> messengerKey;

  /// Shows [message] as a short-lived informational toast.
  void showInfo(String message) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: errorDisplayDuration,
        ),
      );
  }

  /// Shows [message] as a short-lived error toast.
  void showError(String message) {
    final messenger = messengerKey.currentState;
    final context = navigatorKey.currentContext;
    if (messenger == null || context == null) return;
    final colors = AppColors.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: TextStyle(color: colors.onPrimary)),
          backgroundColor: colors.error,
          behavior: SnackBarBehavior.floating,
          duration: errorDisplayDuration,
        ),
      );
  }

  /// Logs [error] and shows [message] to the user.
  void reportError(Object error, StackTrace stackTrace, String message) {
    AppLogger.error(error, stackTrace);
    showError(message);
  }
}
