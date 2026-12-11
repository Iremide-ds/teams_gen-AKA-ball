import 'package:ball/src/app/app.dart';
import 'package:ball/src/app/bootstrap.dart';
import 'package:ball/src/core/data/enums/app_environment.dart';
import 'package:ball/src/core/state/environment_provider.dart';
import 'package:ball/src/shared/data/app_database.dart';
import 'package:ball/src/shared/data/live_player_pool_repository.dart';
import 'package:ball/src/shared/data/sample_player_pool_repository.dart';
import 'package:ball/src/shared/state/app_database_provider.dart';
import 'package:ball/src/shared/state/players_controller.dart';
import 'package:ball/src/shared/data/player_pool_repository_provider.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('live environment selects the persistent repository', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer(
      overrides: [
        environmentProvider.overrideWithValue(AppEnvironment.live),
        appDatabaseProvider.overrideWithValue(database),
      ],
    );
    addTearDown(container.dispose);
    final repository = container.read(playerPoolRepositoryProvider);
    expect(repository, isA<LivePlayerPoolRepository>());
    expect(await repository.loadPlayers(), isEmpty);
  });

  testWidgets('test environment is exposed and uses sample players', (
    tester,
  ) async {
    await bootstrap(AppEnvironment.sample);
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(BallApp)),
    );
    expect(container.read(environmentProvider), AppEnvironment.sample);
    expect(
      container.read(playerPoolRepositoryProvider),
      isA<SamplePlayerPoolRepository>(),
    );
    expect(
      container.read(playersControllerProvider).requireValue,
      hasLength(16),
    );
  });
}
