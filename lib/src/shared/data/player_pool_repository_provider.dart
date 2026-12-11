import 'package:ball/src/core/data/enums/app_environment.dart';
import 'package:ball/src/core/state/environment_provider.dart';
import 'package:ball/src/shared/data/live_player_pool_repository.dart';
import 'package:ball/src/shared/data/player_pool_repository.dart';
import 'package:ball/src/shared/data/sample_player_pool_repository.dart';
import 'package:ball/src/shared/state/app_database_provider.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final playerPoolRepositoryProvider = Provider<PlayerPoolRepository>(
  (ref) => switch (ref.watch(environmentProvider)) {
    AppEnvironment.live => LivePlayerPoolRepository(
      ref.watch(appDatabaseProvider),
    ),
    AppEnvironment.sample => SamplePlayerPoolRepository(),
  },
  dependencies: [environmentProvider, appDatabaseProvider],
);
