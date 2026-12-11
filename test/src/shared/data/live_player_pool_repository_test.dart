import 'dart:io';

import 'package:ball/src/core/data/enums/app_environment.dart';
import 'package:ball/src/core/state/environment_provider.dart';
import 'package:ball/src/shared/data/app_database.dart';
import 'package:ball/src/shared/data/live_player_pool_repository.dart';
import 'package:ball/src/shared/data/mentalities.dart';
import 'package:ball/src/shared/data/sample_player_pool_repository.dart';
import 'package:ball/src/shared/models/player_position.dart';
import 'package:ball/src/shared/state/players_controller.dart';
import 'package:ball/src/shared/state/app_database_provider.dart';
import 'package:ball/src/shared/data/player_pool_repository_provider.dart';
import 'package:ball/src/shared/models/player_details.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:path/path.dart' as path;

void main() {
  test('live players persist across database reopen and stay separate from fixtures', () async {
    final directory = await Directory.systemTemp.createTemp(
      'ball_database_test_',
    );
    final file = File(path.join(directory.path, 'players.sqlite'));
    addTearDown(() => directory.delete(recursive: true));

    final database = AppDatabase(NativeDatabase(file));
    final firstContainer = ProviderContainer(
      overrides: [
        environmentProvider.overrideWithValue(AppEnvironment.live),
        appDatabaseProvider.overrideWithValue(database),
      ],
    );
    final live = firstContainer.read(playerPoolRepositoryProvider);
    expect(live, isA<LivePlayerPoolRepository>());
    expect(await live.loadPlayers(), isEmpty);
    expect(await SamplePlayerPoolRepository().loadPlayers(), hasLength(16));
    final player = await live.addPlayer(
      PlayerDetails(
        name: 'Live Player',
        mentality: mentalities.first,
        rating: 4,
        positions: {PlayerPosition.defender, PlayerPosition.midfielder},
      ),
    );
    await live.setPlaying(player.id, false);
    await live.updatePlayer(
      player.id,
      PlayerDetails(
        name: 'Updated Player',
        mentality: mentalities.last,
        rating: 2,
        positions: {PlayerPosition.striker},
      ),
    );
    firstContainer.dispose();
    await database.close();

    final reopened = AppDatabase(NativeDatabase(file));
    addTearDown(reopened.close);
    final container = ProviderContainer(
      overrides: [
        environmentProvider.overrideWithValue(AppEnvironment.live),
        appDatabaseProvider.overrideWithValue(reopened),
      ],
    );
    addTearDown(container.dispose);
    final repository = container.read(playerPoolRepositoryProvider);
    final loaded = await repository.loadPlayers();
    expect(loaded, hasLength(1));
    expect(loaded.single.name, 'Updated Player');
    expect(loaded.single.mentality.id, mentalities.last.id);
    expect(loaded.single.rating, 2);
    expect(loaded.single.positions, {PlayerPosition.striker});
    expect(loaded.single.playing, isFalse);
    final duplicate = await repository.addPlayer(
      PlayerDetails(
        name: 'Live Player',
        mentality: mentalities.last,
        rating: 2,
        positions: {PlayerPosition.striker},
      ),
    );
    expect(duplicate.id, isNot(loaded.single.id));
    expect(duplicate.positions, {PlayerPosition.striker});
    await container.read(playersControllerProvider.future);
    await container
        .read(playersControllerProvider.notifier)
        .togglePlayer(duplicate);
    expect(
      container
          .read(playersControllerProvider)
          .requireValue
          .every((player) => !player.playing),
      isTrue,
    );
    expect(
      container.read(playersControllerProvider).requireValue.last.positions,
      {PlayerPosition.striker},
    );
    await repository.selectAll();
    expect(
      (await repository.loadPlayers()).every((player) => player.playing),
      isTrue,
    );
  });

  test('version 1 players migrate without inventing a position', () async {
    final directory = await Directory.systemTemp.createTemp(
      'ball_migration_test_',
    );
    final file = File(path.join(directory.path, 'players.sqlite'));
    addTearDown(() => directory.delete(recursive: true));

    final oldDatabase = AppDatabase(NativeDatabase(file));
    await oldDatabase.customStatement('DROP TABLE IF EXISTS stored_players');
    await oldDatabase.customStatement('''
      CREATE TABLE stored_players (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        mentality_id TEXT NOT NULL,
        rating INTEGER NOT NULL,
        playing INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await oldDatabase.customStatement(
      'INSERT INTO stored_players (name, mentality_id, rating) VALUES (?, ?, ?)',
      ['Existing Player', mentalities.first.id.value, 3],
    );
    await oldDatabase.customStatement('PRAGMA user_version = 1');
    await oldDatabase.close();

    final database = AppDatabase(NativeDatabase(file));
    addTearDown(database.close);
    final container = ProviderContainer(
      overrides: [
        environmentProvider.overrideWithValue(AppEnvironment.live),
        appDatabaseProvider.overrideWithValue(database),
      ],
    );
    addTearDown(container.dispose);
    final repository = container.read(playerPoolRepositoryProvider);
    final player = (await repository.loadPlayers()).single;
    expect(player.name, 'Existing Player');
    expect(player.positions, isEmpty);
    await repository.setPlaying(player.id, false);
    expect((await repository.loadPlayers()).single.positions, isEmpty);
  });

  test(
    'repositories reject invalid updates and preserve playing status',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final container = ProviderContainer(
        overrides: [
          environmentProvider.overrideWithValue(AppEnvironment.live),
          appDatabaseProvider.overrideWithValue(database),
        ],
      );
      addTearDown(container.dispose);
      for (final repository in [
        container.read(playerPoolRepositoryProvider),
        SamplePlayerPoolRepository(),
      ]) {
        await expectLater(
          repository.addPlayer(
            PlayerDetails(
              name: 'Player',
              mentality: mentalities.first,
              rating: 3,
              positions: {},
            ),
          ),
          throwsArgumentError,
        );
        final player = await repository.addPlayer(
          PlayerDetails(
            name: 'Player',
            mentality: mentalities.first,
            rating: 3,
            positions: {PlayerPosition.defender},
          ),
        );
        await repository.setPlaying(player.id, false);
        await expectLater(
          repository.updatePlayer(
            player.id,
            PlayerDetails(
              name: 'Invalid',
              mentality: mentalities.last,
              rating: 1,
              positions: {},
            ),
          ),
          throwsArgumentError,
        );
        await expectLater(
          repository.updatePlayer(
            -1,
            PlayerDetails(
              name: 'Missing',
              mentality: mentalities.last,
              rating: 1,
              positions: {PlayerPosition.striker},
            ),
          ),
          throwsStateError,
        );
        await repository.updatePlayer(
          player.id,
          PlayerDetails(
            name: 'Updated',
            mentality: mentalities.last,
            rating: 1,
            positions: {PlayerPosition.striker},
          ),
        );
        final updated = (await repository.loadPlayers()).singleWhere(
          (item) => item.id == player.id,
        );
        expect(updated.name, 'Updated');
        expect(updated.mentality.id, mentalities.last.id);
        expect(updated.rating, 1);
        expect(updated.positions, {PlayerPosition.striker});
        expect(updated.playing, isFalse);
      }
    },
  );
}
