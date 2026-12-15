import 'package:ball/src/core/data/constants/app_strings.dart';
import 'package:ball/src/core/router/app_keys.dart';
import 'package:ball/src/core/router/router.dart';
import 'package:ball/src/core/theme/app_theme.dart';
import 'package:ball/src/shared/widgets/loading_overlay.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class BallApp extends ConsumerWidget {
  const BallApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: AppStrings.appName,
      theme: ref.watch(appThemeProvider),
      darkTheme: ref.watch(appDarkThemeProvider),
      themeMode: ThemeMode.system,
      scaffoldMessengerKey: ref.watch(scaffoldMessengerKeyProvider),
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) =>
          LoadingOverlay(child: child ?? const SizedBox.shrink()),
    );
  }
}
