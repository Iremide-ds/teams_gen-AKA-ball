import 'dart:async';

import 'package:ball/src/features/player_pool/domain/models/player_status_filter.dart';
import 'package:ball/src/features/player_pool/presentation/view_models/player_pool_controller.dart';
import 'package:ball/src/features/team_generator/presentation/view_models/team_generator_controller.dart';
import 'package:ball/src/features/team_generator/domain/use_cases/generate_balanced_teams.dart';
import 'package:ball/src/shared/data/sample_player_pool_repository.dart';
import 'package:ball/src/shared/data/mentalities.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_position.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/state/generated_teams_controller.dart';
import 'package:ball/src/shared/state/players_controller.dart';
import 'package:ball/src/shared/data/player_pool_repository_provider.dart';
import 'package:ball/src/shared/models/player_details.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() {
  test(
    'updates wait for initial loading and reject concurrent saves',
    () async {
      final repository = _DelayedRepository();
      final player = (await SamplePlayerPoolRepository().loadPlayers()).first;
      final container = ProviderContainer(
        overrides: [playerPoolRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      final controller = container.read(playersControllerProvider.notifier);
      final update = controller.togglePlayer(player);
      await expectLater(controller.selectAllPlayers(), throwsStateError);
      expect(container.read(playersControllerProvider).isLoading, isTrue);

      repository.complete();
      await update;
      expect(
        container.read(playersControllerProvider).requireValue.first.playing,
        !player.playing,
      );
    },
  );

  test('extra playing players are included in generated teams', () async {
    final players = await SamplePlayerPoolRepository().loadPlayers();
    final teams = const GenerateBalancedTeams().execute(
      players: players,
      playersPerTeam: 5,
    );
    expect(teams, hasLength(2));
    expect(teams.map((team) => team.players.length), [6, 6]);
    expect(
      teams.expand((team) => team.players).map((player) => player.id).toSet(),
      hasLength(12),
    );
  });

  test(
    'player updates preserve pool filters and invalidate generated teams',
    () async {
      final repository = SamplePlayerPoolRepository();
      final container = ProviderContainer(
        overrides: [playerPoolRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      await container.read(playersControllerProvider.future);
      final pool = container.read(playerPoolControllerProvider.notifier);
      final generator = container.read(
        teamGeneratorControllerProvider.notifier,
      );
      container.read(playerPoolControllerProvider);
      pool.setSearchQuery('Marcus');
      pool.setStatusFilter(PlayerStatusFilter.playing);
      generator.setPlayersPerTeam(6);
      generator.generateTeams();
      expect(container.read(generatedTeamsControllerProvider), hasLength(2));

      final player = container
          .read(playersControllerProvider)
          .requireValue
          .first;
      await container
          .read(playersControllerProvider.notifier)
          .togglePlayer(player);
      final poolState = container.read(playerPoolControllerProvider);
      expect(poolState.searchQuery, 'Marcus');
      expect(poolState.statusFilter, PlayerStatusFilter.playing);
      expect(poolState.visiblePlayers, isEmpty);
      expect(container.read(generatedTeamsControllerProvider), isEmpty);
      expect(container.read(teamGeneratorControllerProvider).playersPerTeam, 6);
    },
  );

  test('changing format clears teams shared with the teams feature', () async {
    final repository = SamplePlayerPoolRepository();
    final container = ProviderContainer(
      overrides: [playerPoolRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(playersControllerProvider.future);
    final generator = container.read(teamGeneratorControllerProvider.notifier);
    generator.setPlayersPerTeam(6);
    generator.generateTeams();
    expect(container.read(generatedTeamsControllerProvider), hasLength(2));

    generator.setPlayersPerTeam(5);
    expect(container.read(generatedTeamsControllerProvider), isEmpty);
    expect(container.read(teamGeneratorControllerProvider).playersPerTeam, 5);
  });

  test('editing a player updates shared state and invalidates teams', () async {
    final repository = SamplePlayerPoolRepository();
    final container = ProviderContainer(
      overrides: [playerPoolRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final players = await container.read(playersControllerProvider.future);
    final player = players.first;
    container.read(teamGeneratorControllerProvider.notifier).generateTeams();
    expect(container.read(generatedTeamsControllerProvider), hasLength(2));

    await container
        .read(playersControllerProvider.notifier)
        .updatePlayer(
          player.id,
          PlayerDetails(
            name: 'Updated',
            mentality: mentalities.last,
            rating: 1,
            positions: {PlayerPosition.striker},
          ),
        );
    final updated = container
        .read(playersControllerProvider)
        .requireValue
        .first;
    expect(updated.name, 'Updated');
    expect(updated.playing, player.playing);
    expect(updated.positions, {PlayerPosition.striker});
    expect(container.read(generatedTeamsControllerProvider), isEmpty);
  });

  test(
    'swaps players between unequal teams without mutating earlier teams',
    () async {
      final container = ProviderContainer(
        overrides: [
          playerPoolRepositoryProvider.overrideWithValue(
            SamplePlayerPoolRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      final players = await container.read(playersControllerProvider.future);
      final teams = [
        Team(name: 'Team A', players: players.sublist(0, 3)),
        Team(name: 'Team B', players: players.sublist(3, 5)),
      ];
      final controller = container.read(
        generatedTeamsControllerProvider.notifier,
      );
      controller.setTeams(teams);
      expect(
        () => controller.swapPlayers(players[0].id, players[1].id),
        throwsArgumentError,
      );
      expect(
        () => controller.swapPlayers(players[0].id, -1),
        throwsArgumentError,
      );
      controller.swapPlayers(players[0].id, players[3].id);
      final result = container.read(generatedTeamsControllerProvider);
      expect(result[0].players.map((player) => player.id), [
        players[3].id,
        players[1].id,
        players[2].id,
      ]);
      expect(result[1].players.map((player) => player.id), [
        players[0].id,
        players[4].id,
      ]);
      expect(teams[0].players.first.id, players[0].id);
      expect(teams[1].players.first.id, players[3].id);
      expect(
        result[1].averageRating,
        (players[0].rating + players[4].rating) / 2,
      );
    },
  );

  test(
    'swap selection can be changed, cancelled, and reset on regeneration',
    () async {
      final container = ProviderContainer(
        overrides: [
          playerPoolRepositoryProvider.overrideWithValue(
            SamplePlayerPoolRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      final players = await container.read(playersControllerProvider.future);
      final teams = [
        Team(name: 'Team A', players: players.sublist(0, 2)),
        Team(name: 'Team B', players: players.sublist(2, 4)),
      ];
      final generated = container.read(
        generatedTeamsControllerProvider.notifier,
      );
      generated.setTeams(teams);
      final swap = container.read(teamSwapControllerProvider.notifier);
      swap.selectPlayer(players[0].id);
      swap.selectPlayer(players[1].id);
      expect(container.read(teamSwapControllerProvider), players[1].id);
      swap.selectPlayer(players[1].id);
      expect(container.read(teamSwapControllerProvider), isNull);
      swap.selectPlayer(players[0].id);
      generated.setTeams([...teams]);
      expect(container.read(teamSwapControllerProvider), isNull);
      expect(() => swap.selectPlayer(-1), throwsStateError);
    },
  );
}

class _DelayedRepository extends SamplePlayerPoolRepository {
  final _loaded = Completer<void>();

  void complete() => _loaded.complete();

  @override
  Future<List<Player>> loadPlayers() async {
    await _loaded.future;
    return super.loadPlayers();
  }
}
