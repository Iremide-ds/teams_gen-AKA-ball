import 'dart:async';

import 'package:ball/src/app/app.dart';
import 'package:ball/src/core/data/enums/app_environment.dart';
import 'package:ball/src/core/services/logger.dart';
import 'package:ball/src/core/state/environment_provider.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Runs the app for [environment] and logs any uncaught error.
void runBallApp(AppEnvironment environment) {
  runZonedGuarded(() => bootstrap(environment), AppLogger.error);
}

Future<void> bootstrap(AppEnvironment environment) async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    runApp(
      ProviderScope(
        overrides: [environmentProvider.overrideWithValue(environment)],
        child: const BallApp(),
      ),
    );
  } catch (error, stackTrace) {
    AppLogger.error(error, stackTrace);
    runApp(const _StartupErrorApp());
  }
}

class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('Unable to load player data. Restart the app to retry.'),
        ),
      ),
    );
  }
}
