import 'package:ball/src/core/data/enums/app_environment.dart';
import 'package:ball/src/core/state/environment_provider.dart';
import 'package:ball/src/shared/data/live_match_history_repository.dart';
import 'package:ball/src/shared/data/match_history_repository.dart';
import 'package:ball/src/shared/data/sample_match_history_repository.dart';
import 'package:ball/src/shared/state/app_database_provider.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final matchHistoryRepositoryProvider = Provider<MatchHistoryRepository>(
  (ref) => switch (ref.watch(environmentProvider)) {
    AppEnvironment.live => LiveMatchHistoryRepository(
      ref.watch(appDatabaseProvider),
    ),
    AppEnvironment.sample => SampleMatchHistoryRepository(),
  },
  dependencies: [environmentProvider, appDatabaseProvider],
);
