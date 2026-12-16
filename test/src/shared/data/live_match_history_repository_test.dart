import 'dart:io';

import 'package:ball/src/core/data/enums/app_environment.dart';
import 'package:ball/src/core/state/environment_provider.dart';
import 'package:ball/src/shared/data/app_database.dart';
import 'package:ball/src/shared/data/live_match_history_repository.dart';
import 'package:ball/src/shared/data/match_history_repository.dart';
import 'package:ball/src/shared/data/match_history_repository_provider.dart';
import 'package:ball/src/shared/data/mentalities.dart';
import 'package:ball/src/shared/data/player_pool_repository_provider.dart';
import 'package:ball/src/shared/data/sample_match_history_repository.dart';
import 'package:ball/src/shared/models/match_record.dart';
import 'package:ball/src/shared/state/app_database_provider.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:path/path.dart' as path;

MatchTeamResult _team(
  String name,
  int score,
  List<(int, String, int)> players,
) => MatchTeamResult(
  name: name,
  score: score,
  players: [
    for (final (id, playerName, rating) in players)
      MatchParticipant(playerId: id, name: playerName, rating: rating),
  ],
);

ProviderContainer _liveContainer(AppDatabase database) => ProviderContainer(
  overrides: [
    environmentProvider.overrideWithValue(AppEnvironment.live),
    appDatabaseProvider.overrideWithValue(database),
  ],
);

void main() {
  test('live matches persist across database reopen', () async {
    final directory = await Directory.systemTemp.createTemp(
      'ball_match_history_test_',
    );
    final file = File(path.join(directory.path, 'matches.sqlite'));
    addTearDown(() => directory.delete(recursive: true));

    final database = AppDatabase(NativeDatabase(file));
    final firstContainer = _liveContainer(database);
    final live = firstContainer.read(matchHistoryRepositoryProvider);
    expect(live, isA<LiveMatchHistoryRepository>());
    expect(await live.loadMatches(), isEmpty);
    final older = await live.recordMatch(
      playedAt: DateTime(2026, 12, 1, 18),
      teams: [
        _team('Team A', 3, [(1, 'Ade', 4), (2, 'Bola', 3)]),
        _team('Team B', 2, [(3, 'Chidi', 5)]),
      ],
    );
    final newer = await live.recordMatch(
      playedAt: DateTime(2026, 12, 8, 18),
      teams: [
        _team('Team A', 1, [(3, 'Chidi', 5)]),
        _team('Team B', 1, [(1, 'Ade', 4)]),
        _team('Team C', 0, [(2, 'Bola', 3)]),
      ],
    );
    firstContainer.dispose();
    await database.close();

    final reopened = AppDatabase(NativeDatabase(file));
    addTearDown(reopened.close);
    final container = _liveContainer(reopened);
    addTearDown(container.dispose);
    final repository = container.read(matchHistoryRepositoryProvider);
    final loaded = await repository.loadMatches();
    expect(loaded.map((match) => match.id), [newer.id, older.id]);
    final first = loaded.last;
    expect(first.playedAt, DateTime(2026, 12, 1, 18));
    expect(first.teams.map((team) => (team.name, team.score)), [
      ('Team A', 3),
      ('Team B', 2),
    ]);
    expect(
      first.teams.first.players.map(
        (player) => (player.playerId, player.name, player.rating),
      ),
      [(1, 'Ade', 4), (2, 'Bola', 3)],
    );
    expect(loaded.first.teams.map((team) => team.name), [
      'Team A',
      'Team B',
      'Team C',
    ]);

    await repository.deleteMatch(older.id);
    final remaining = await repository.loadMatches();
    expect(remaining.single.id, newer.id);
    expect(remaining.single.teams, hasLength(3));
    // The deleted match's teams and players are gone too.
    expect(
      await reopened.select(reopened.storedMatchTeams).get(),
      hasLength(3),
    );
    expect(
      await reopened.select(reopened.storedMatchPlayers).get(),
      hasLength(3),
    );
  });

  test('repositories reject invalid matches and unknown ids', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = _liveContainer(database);
    addTearDown(container.dispose);
    for (final MatchHistoryRepository repository in [
      container.read(matchHistoryRepositoryProvider),
      SampleMatchHistoryRepository(withSampleMatches: false),
    ]) {
      await expectLater(
        repository.recordMatch(
          playedAt: DateTime(2026, 12, 1),
          teams: [
            _team('Team A', 1, [(1, 'Ade', 3)]),
          ],
        ),
        throwsArgumentError,
      );
      await expectLater(
        repository.recordMatch(
          playedAt: DateTime(2026, 12, 1),
          teams: [
            _team('Team A', 1, [(1, 'Ade', 3)]),
            _team('Team B', 1, [(1, 'Ade', 3)]),
          ],
        ),
        throwsArgumentError,
      );
      expect(await repository.loadMatches(), isEmpty);
      await expectLater(repository.deleteMatch(-1), throwsStateError);
    }
  });

  test(
    'sample history starts with weekly matches between sample players',
    () async {
      final now = DateTime(2026, 12, 16, 12);
      final repository = SampleMatchHistoryRepository(now: now);
      final matches = await repository.loadMatches();
      expect(matches, hasLength(4));
      expect(matches.first.playedAt, DateTime(2026, 12, 9, 12));
      expect(matches.first.teams.first.players.first.name, 'Marcus Bell');

      final added = await repository.recordMatch(
        playedAt: now,
        teams: [
          _team('Team A', 2, [(1, 'Marcus Bell', 5)]),
          _team('Team B', 0, [(2, 'Tariq Mensah', 4)]),
        ],
      );
      expect((await repository.loadMatches()).first.id, added.id);
      await repository.deleteMatch(added.id);
      expect(await repository.loadMatches(), hasLength(4));
      expect(
        await SampleMatchHistoryRepository(withSampleMatches: false)
            .loadMatches(),
        isEmpty,
      );
    },
  );

  test(
    'version 2 databases gain match history and keep their players',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'ball_match_migration_test_',
      );
      final file = File(path.join(directory.path, 'players.sqlite'));
      addTearDown(() => directory.delete(recursive: true));

      final oldDatabase = AppDatabase(NativeDatabase(file));
      for (final table in [
        'stored_players',
        'stored_matches',
        'stored_match_teams',
        'stored_match_players',
      ]) {
        await oldDatabase.customStatement('DROP TABLE IF EXISTS $table');
      }
      await oldDatabase.customStatement('''
      CREATE TABLE stored_players (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        mentality_id TEXT NOT NULL,
        rating INTEGER NOT NULL,
        playing INTEGER NOT NULL DEFAULT 1,
        positions TEXT NOT NULL DEFAULT '[]'
      )
    ''');
      await oldDatabase.customStatement(
        'INSERT INTO stored_players (name, mentality_id, rating, positions) '
        'VALUES (?, ?, ?, ?)',
        ['Existing Player', mentalities.first.id.value, 4, '["striker"]'],
      );
      await oldDatabase.customStatement('PRAGMA user_version = 2');
      await oldDatabase.close();

      final database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      final container = _liveContainer(database);
      addTearDown(container.dispose);
      final player =
          (await container.read(playerPoolRepositoryProvider).loadPlayers())
              .single;
      expect(player.name, 'Existing Player');
      expect(player.rating, 4);

      final history = container.read(matchHistoryRepositoryProvider);
      expect(await history.loadMatches(), isEmpty);
      await history.recordMatch(
        playedAt: DateTime(2026, 12, 1),
        teams: [
          _team('Team A', 1, [(player.id, player.name, player.rating)]),
          _team('Team B', 0, [(99, 'Guest', 3)]),
        ],
      );
      expect(await history.loadMatches(), hasLength(1));
    },
  );
}
