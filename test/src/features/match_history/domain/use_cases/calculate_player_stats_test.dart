import 'package:ball/src/features/match_history/domain/use_cases/calculate_player_stats.dart';
import 'package:ball/src/shared/data/mentalities.dart';
import 'package:ball/src/shared/models/match_record.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_position.dart';
import 'package:flutter_test/flutter_test.dart';

Player _player(int id, String name) => Player(
  id: id,
  name: name,
  mentality: mentalities.first,
  rating: 3,
  playing: true,
  positions: {PlayerPosition.midfielder},
);

/// A two-team match on day [day] of December 2026, at [hour].
MatchRecord _match(
  int id,
  int day, {
  int hour = 0,
  required List<int> teamA,
  required int scoreA,
  required List<int> teamB,
  required int scoreB,
}) {
  MatchTeamResult team(String name, int score, List<int> ids) =>
      MatchTeamResult(
        name: name,
        score: score,
        players: [
          for (final id in ids)
            MatchParticipant(playerId: id, name: 'Old $id', rating: 3),
        ],
      );
  return MatchRecord(
    id: id,
    playedAt: DateTime(2026, 12, day, hour),
    teams: [team('A', scoreA, teamA), team('B', scoreB, teamB)],
  );
}

void main() {
  const calculate = CalculatePlayerStats();

  // Newest first, as the repository returns them.
  final matches = [
    _match(4, 22, teamA: [1, 3], scoreA: 2, teamB: [2], scoreB: 1),
    _match(3, 15, teamA: [1], scoreA: 3, teamB: [2, 3], scoreB: 0),
    _match(2, 8, teamA: [1], scoreA: 1, teamB: [2], scoreB: 1),
    _match(1, 1, teamA: [2], scoreA: 4, teamB: [1], scoreB: 0),
  ];
  final players = [
    _player(1, 'Ade'),
    _player(2, 'Bola'),
    _player(3, 'Chidi'),
    _player(4, 'Dayo'),
  ];

  PlayerStats statsFor(List<PlayerStats> all, int id) =>
      all.singleWhere((stats) => stats.playerId == id);

  test('counts wins, draws and losses', () {
    final stats = calculate.execute(matches: matches, players: players);
    final ade = statsFor(stats, 1);
    expect((ade.wins, ade.draws, ade.losses, ade.played), (2, 1, 1, 4));
    expect(ade.winRate, 0.5);
    final bola = statsFor(stats, 2);
    expect((bola.wins, bola.draws, bola.losses), (1, 1, 2));
  });

  test('the current streak runs back from the latest match', () {
    final stats = calculate.execute(matches: matches, players: players);
    expect(statsFor(stats, 1).currentStreak?.label, 'W2');
    expect(statsFor(stats, 2).currentStreak?.label, 'L2');
    expect(statsFor(stats, 3).currentStreak?.label, 'W1');
    expect(statsFor(stats, 4).currentStreak, isNull);
  });

  test('attendance counts matchdays since the player first played', () {
    final stats = calculate.execute(matches: matches, players: players);
    final ade = statsFor(stats, 1);
    expect(
      (ade.matchdaysAttended, ade.eligibleMatchdays, ade.attendanceRate),
      (4, 4, 1.0),
    );
    // Chidi first played on the 15th, so the 1st and 8th do not count
    // against them.
    final chidi = statsFor(stats, 3);
    expect((chidi.matchdaysAttended, chidi.eligibleMatchdays), (2, 2));
    expect(chidi.lastPlayed, DateTime(2026, 12, 22));
    final dayo = statsFor(stats, 4);
    expect((dayo.eligibleMatchdays, dayo.attendanceRate), (0, 0.0));
    expect(dayo.lastPlayed, isNull);
  });

  test('several matches on one matchday count as one day attended', () {
    // A three-team rotation on the 1st: Ade's team sits out the second
    // match. Ade misses the 8th entirely.
    final rotation = [
      _match(4, 8, teamA: [2], scoreA: 1, teamB: [3], scoreB: 0),
      _match(3, 1, hour: 20, teamA: [1], scoreA: 2, teamB: [3], scoreB: 2),
      _match(2, 1, hour: 19, teamA: [2], scoreA: 0, teamB: [3], scoreB: 1),
      _match(1, 1, hour: 18, teamA: [1], scoreA: 3, teamB: [2], scoreB: 1),
    ];
    final stats = calculate.execute(matches: rotation, players: players);
    final ade = statsFor(stats, 1);
    expect((ade.played, ade.wins, ade.draws), (2, 1, 1));
    expect((ade.matchdaysAttended, ade.eligibleMatchdays), (1, 2));
    expect(ade.attendanceRate, 0.5);
    expect(ade.currentStreak?.label, 'D1');
    final chidi = statsFor(stats, 3);
    expect((chidi.played, chidi.matchdaysAttended), (3, 2));
    expect(chidi.attendanceRate, 1.0);
  });

  test('uses current names and includes players no longer in the pool', () {
    final stats = calculate.execute(
      matches: matches,
      players: players.where((player) => player.id != 3).toList(),
    );
    expect(statsFor(stats, 1).name, 'Ade');
    expect(statsFor(stats, 3).name, 'Old 3');
  });

  test('sorts by win rate, then matches played, with no-shows last', () {
    final stats = calculate.execute(matches: matches, players: players);
    expect(stats.map((stats) => stats.playerId), [1, 3, 2, 4]);
  });

  test('with no matches everyone has empty stats', () {
    final stats = calculate.execute(matches: const [], players: players);
    expect(stats, hasLength(4));
    expect(stats.every((stats) => !stats.hasPlayed), isTrue);
    expect(stats.map((stats) => stats.name), ['Ade', 'Bola', 'Chidi', 'Dayo']);
  });
}
