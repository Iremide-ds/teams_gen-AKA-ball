import 'dart:math';

import 'package:ball/src/shared/models/match_format.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_mentality.dart';
import 'package:ball/src/shared/models/team.dart';

/// Strength of each player, keyed by player id.
typedef _Strengths = Map<int, double>;

/// Builds balanced teams using greedy assignment and pairwise player swaps.
///
/// Only players marked as playing are considered. All playing players are
/// assigned, and team sizes differ by at most one.
class GenerateBalancedTeams {
  const GenerateBalancedTeams({
    this.attempts = defaultAttempts,
    this.maxSwapPasses = defaultMaxSwapPasses,
  });

  static const defaultAttempts = 30;
  static const defaultMaxSwapPasses = 50;

  static const _lettersInAlphabet = 26;
  static final _firstTeamLetter = 'A'.codeUnitAt(0);

  /// Random restarts; the most balanced result wins.
  final int attempts;

  /// Upper bound on swap-improvement passes per attempt.
  final int maxSwapPasses;

  /// Generates teams with at least [playersPerTeam] players each.
  ///
  /// Throws an [ArgumentError] if the settings are invalid or too few players
  /// are playing.
  List<Team> execute({
    required List<Player> players,
    required int playersPerTeam,
    int numberOfTeams = MatchFormat.defaultNumberOfTeams,
    Random? random,
  }) {
    _validateFormat(
      numberOfTeams: numberOfTeams,
      playersPerTeam: playersPerTeam,
    );
    final available = players.playing.toList();
    _ensureEnoughPlayers(available.length, numberOfTeams * playersPerTeam);

    final balancer = _TeamBalancer(
      strengths: {
        for (final player in available)
          player.id: calculateWeightedStrength(player),
      },
      random: random ?? Random(),
      maxSwapPasses: maxSwapPasses,
    );
    final teams = balancer.bestOf(attempts, available, numberOfTeams);
    return [
      for (final (index, teamPlayers) in teams.indexed)
        Team(name: _teamName(index), players: teamPlayers),
    ];
  }

  /// A player's rating adjusted by how their mentality tends to affect a team.
  double calculateWeightedStrength(Player player) {
    return player.rating + _mentalityModifier(player.mentality.id);
  }

  static double _mentalityModifier(PlayerMentalityId id) => switch (id) {
    PlayerMentalityId.winner => 0.3,
    PlayerMentalityId.workhorse => 0.3,
    PlayerMentalityId.silentAssassin => 0.3,
    PlayerMentalityId.tacticalThinker => 0.3,
    PlayerMentalityId.leader => 0.2,
    PlayerMentalityId.showman => 0.1,
    PlayerMentalityId.opportunist => 0.1,
    PlayerMentalityId.ballHog => -0.2,
    PlayerMentalityId.blamer => -0.3,
    PlayerMentalityId.fearfulPlayer => -0.3,
    PlayerMentalityId.neutral => 0,
  };

  static void _validateFormat({
    required int numberOfTeams,
    required int playersPerTeam,
  }) {
    if (numberOfTeams <= 0 || playersPerTeam <= 0) {
      throw ArgumentError(
        'numberOfTeams and playersPerTeam must be greater than zero',
      );
    }
  }

  static void _ensureEnoughPlayers(int playingCount, int requiredPlayers) {
    if (playingCount < requiredPlayers) {
      throw ArgumentError(
        'Need $requiredPlayers playing players but only $playingCount are '
        'playing',
      );
    }
  }

  /// "Team A" to "Team Z", then numbered teams.
  static String _teamName(int index) => index < _lettersInAlphabet
      ? 'Team ${String.fromCharCode(_firstTeamLetter + index)}'
      : 'Team ${index + 1}';
}

class _TeamBalancer {
  _TeamBalancer({
    required this.strengths,
    required this.random,
    required this.maxSwapPasses,
  });

  /// Random noise added to strengths before sorting, so players with similar
  /// strengths end up in a different order on each attempt.
  static const _similarityJitter = 0.5;

  /// Midpoint of [Random.nextDouble], subtracted so the noise is centred on 0.
  static const _randomMidpoint = 0.5;

  /// Smallest cost reduction that counts as an improvement, so floating-point
  /// noise cannot cause endless swapping.
  static const _improvementTolerance = 1e-9;

  final _Strengths strengths;
  final Random random;
  final int maxSwapPasses;

  List<List<Player>> bestOf(
    int attempts,
    List<Player> players,
    int numberOfTeams,
  ) {
    List<List<Player>>? bestTeams;
    var bestCost = double.infinity;
    for (var attempt = 0; attempt < attempts; attempt++) {
      final teams = _assignGreedily(_shuffleSimilar(players), numberOfTeams);
      _optimizeUsingSwaps(teams);
      final cost = _totalImbalance(teams);
      if (cost < bestCost) {
        bestCost = cost;
        bestTeams = teams;
      }
    }
    return bestTeams!;
  }

  /// Sorts strongest first, with jitter so near-equal players vary in order.
  List<Player> _shuffleSimilar(List<Player> players) {
    final sortKeys = {
      for (final player in players)
        player.id:
            strengths[player.id]! +
            (random.nextDouble() - _randomMidpoint) * _similarityJitter,
    };
    return [...players]
      ..sort((a, b) => sortKeys[b.id]!.compareTo(sortKeys[a.id]!));
  }

  /// Gives each player, in order, to whichever team with room leaves the
  /// teams most balanced.
  List<List<Player>> _assignGreedily(List<Player> ordered, int numberOfTeams) {
    final teams = [for (var i = 0; i < numberOfTeams; i++) <Player>[]];
    final baseSize = ordered.length ~/ numberOfTeams;
    final playersInFullRounds = baseSize * numberOfTeams;
    for (final (index, player) in ordered.indexed) {
      final capacity = index < playersInFullRounds ? baseSize : baseSize + 1;
      _cheapestTeamFor(player, teams, capacity).add(player);
    }
    return teams;
  }

  List<Player> _cheapestTeamFor(
    Player player,
    List<List<Player>> teams,
    int capacity,
  ) {
    List<Player>? cheapest;
    var lowestCost = double.infinity;
    for (final team in teams) {
      if (team.length >= capacity) continue;
      team.add(player);
      final cost = _totalImbalance(teams);
      team.removeLast();
      if (cost < lowestCost) {
        lowestCost = cost;
        cheapest = team;
      }
    }
    return cheapest!;
  }

  void _optimizeUsingSwaps(List<List<Player>> teams) {
    for (var pass = 0; pass < maxSwapPasses; pass++) {
      if (!_runSwapPass(teams)) return;
    }
  }

  /// Tries every cross-team swap once; returns whether any was kept.
  bool _runSwapPass(List<List<Player>> teams) {
    final startCost = _totalImbalance(teams);
    var cost = startCost;
    for (var first = 0; first < teams.length; first++) {
      for (var second = first + 1; second < teams.length; second++) {
        cost = _improveBetween(teams, teams[first], teams[second], cost);
      }
    }
    return cost < startCost;
  }

  /// Keeps each swap between [teamA] and [teamB] that lowers the cost;
  /// returns the resulting cost.
  double _improveBetween(
    List<List<Player>> teams,
    List<Player> teamA,
    List<Player> teamB,
    double currentCost,
  ) {
    var cost = currentCost;
    for (var indexA = 0; indexA < teamA.length; indexA++) {
      for (var indexB = 0; indexB < teamB.length; indexB++) {
        _swap(teamA, indexA, teamB, indexB);
        final swappedCost = _totalImbalance(teams);
        if (swappedCost < cost - _improvementTolerance) {
          cost = swappedCost;
        } else {
          _swap(teamA, indexA, teamB, indexB);
        }
      }
    }
    return cost;
  }

  static void _swap(
    List<Player> teamA,
    int indexA,
    List<Player> teamB,
    int indexB,
  ) {
    final player = teamA[indexA];
    teamA[indexA] = teamB[indexB];
    teamB[indexB] = player;
  }

  /// Sum of squared distances between each team's total strength and the
  /// average team strength; zero means perfectly even teams.
  double _totalImbalance(List<List<Player>> teams) {
    final totals = [
      for (final team in teams)
        team.fold<double>(0, (sum, player) => sum + strengths[player.id]!),
    ];
    final mean =
        totals.fold<double>(0, (sum, total) => sum + total) / totals.length;
    return totals.fold<double>(
      0,
      (sum, total) => sum + (total - mean) * (total - mean),
    );
  }
}
