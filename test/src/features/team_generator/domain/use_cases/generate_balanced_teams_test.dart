import 'dart:math';

import 'package:ball/src/features/team_generator/domain/use_cases/generate_balanced_teams.dart';
import 'package:ball/src/shared/data/mentalities.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_mentality.dart';
import 'package:flutter_test/flutter_test.dart';

Player _player(int id, int rating, {bool playing = true}) => Player(
  id: id,
  name: 'P$id',
  mentality: mentalityById(PlayerMentalityId.workhorse),
  rating: rating,
  playing: playing,
  positions: const {},
);

double _total(List<Player> players) =>
    players.fold(0, (sum, player) => sum + player.rating);

void main() {
  const generator = GenerateBalancedTeams();

  test('neutral mentality neither raises nor lowers strength', () {
    final neutral = Player(
      id: 1,
      name: 'N',
      mentality: mentalityById(PlayerMentalityId.neutral),
      rating: 3,
      playing: true,
      positions: const {},
    );
    expect(generator.calculateWeightedStrength(neutral), 3);
  });

  test('rejects invalid team configuration and too few players', () {
    final players = [for (var i = 1; i <= 10; i++) _player(i, 3)];
    expect(
      () => generator.execute(players: players, playersPerTeam: 0),
      throwsArgumentError,
    );
    expect(
      () => generator.execute(
        players: players,
        playersPerTeam: 5,
        numberOfTeams: 0,
      ),
      throwsArgumentError,
    );
    expect(
      () => generator.execute(players: players, playersPerTeam: 6),
      throwsArgumentError,
    );
  });

  test('balances strength across several teams without duplicates', () {
    final players = [for (var i = 1; i <= 12; i++) _player(i, 1 + i % 5)];
    final teams = generator.execute(
      players: players,
      playersPerTeam: 4,
      numberOfTeams: 3,
      random: Random(1),
    );

    expect(teams.map((team) => team.name), ['Team A', 'Team B', 'Team C']);
    expect(teams.map((team) => team.players.length), [4, 4, 4]);
    expect(
      teams.expand((team) => team.players).map((player) => player.id).toSet(),
      hasLength(12),
    );
    final totals = teams.map((team) => _total(team.players)).toList();
    expect(totals.reduce(max) - totals.reduce(min), lessThanOrEqualTo(1));
  });

  test('assigns every playing player with evenly distributed team sizes', () {
    for (final (playerCount, teamCount, minimum, expectedSizes) in [
      (11, 2, 5, [5, 6]),
      (14, 3, 4, [4, 5, 5]),
      (18, 2, 5, [9, 9]),
    ]) {
      final players = [
        for (var i = 1; i <= playerCount; i++) _player(i, 1 + i % 5),
        _player(99, 5, playing: false),
      ];
      final teams = generator.execute(
        players: players,
        playersPerTeam: minimum,
        numberOfTeams: teamCount,
        random: Random(1),
      );
      final assigned = teams.expand((team) => team.players).toList();
      expect(
        teams.map((team) => team.players.length).toList()..sort(),
        expectedSizes,
      );
      expect(
        assigned.map((player) => player.id),
        unorderedEquals(
          players.where((player) => player.playing).map((player) => player.id),
        ),
      );
    }
  });

  test('evens out a skewed pool and skips players who are not playing', () {
    final ratings = [5, 5, 4, 4, 2, 2, 1, 1];
    final players = [
      for (var i = 0; i < ratings.length; i++) _player(i + 1, ratings[i]),
      _player(99, 5, playing: false),
    ];
    final teams = generator.execute(
      players: players,
      playersPerTeam: 4,
      random: Random(7),
    );

    expect(_total(teams[0].players), _total(teams[1].players));
    expect(
      teams.expand((team) => team.players).any((player) => player.id == 99),
      isFalse,
    );
  });
}
