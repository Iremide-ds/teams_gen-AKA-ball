import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/team.dart';

/// How a match ended for one team.
enum MatchOutcome {
  win('W'),
  draw('D'),
  loss('L');

  const MatchOutcome(this.letter);

  /// One-letter form used in records and streaks, e.g. `W`.
  final String letter;
}

/// A player as they were when a match was recorded.
///
/// The name and rating are copied, so history still reads correctly after the
/// player is renamed or re-rated.
class MatchParticipant {
  const MatchParticipant({
    required this.playerId,
    required this.name,
    required this.rating,
  });

  MatchParticipant.fromPlayer(Player player)
    : this(playerId: player.id, name: player.name, rating: player.rating);

  final int playerId;
  final String name;

  /// The player's 1–5 rating at the time of the match.
  final int rating;
}

/// One team's line-up and score in a recorded match.
class MatchTeamResult {
  MatchTeamResult({
    required this.name,
    required this.score,
    required List<MatchParticipant> players,
  }) : players = List.unmodifiable(players);

  MatchTeamResult.fromTeam(Team team, {required int score})
    : this(
        name: team.name,
        score: score,
        players: [for (final player in team.players) .fromPlayer(player)],
      );

  /// Highest score that can be recorded for a team.
  static const maxScore = 99;

  final String name;
  final int score;
  final List<MatchParticipant> players;

  /// Average rating of the line-up when the match was played.
  double get averageRating => players.isEmpty
      ? 0
      : players.fold<int>(0, (sum, player) => sum + player.rating) /
            players.length;

  /// Throws an [ArgumentError] unless [teams] is a match that can be
  /// recorded: exactly two teams, each with players, scores from 0 to
  /// [maxScore], and nobody on both teams.
  ///
  /// With more teams generated, they take turns playing each other in
  /// separate matches on the same matchday.
  static void ensureValidMatch(List<MatchTeamResult> teams) {
    if (teams.length != 2) {
      throw ArgumentError.value(
        teams,
        'teams',
        'A match is played between exactly two teams',
      );
    }
    final seen = <int>{};
    for (final team in teams) {
      if (team.players.isEmpty) {
        throw ArgumentError.value(
          teams,
          'teams',
          '${team.name} has no players',
        );
      }
      if (team.score < 0 || team.score > maxScore) {
        throw ArgumentError.value(
          team.score,
          'score',
          'Scores must be from 0 to $maxScore',
        );
      }
      for (final player in team.players) {
        if (!seen.add(player.playerId)) {
          throw ArgumentError.value(
            teams,
            'teams',
            '${player.name} is on both teams',
          );
        }
      }
    }
  }
}

/// A match that has been played and recorded.
class MatchRecord {
  MatchRecord({
    required this.id,
    required this.playedAt,
    required List<MatchTeamResult> teams,
  }) : teams = List.unmodifiable(teams);

  final int id;
  final DateTime playedAt;
  final List<MatchTeamResult> teams;

  /// The day the match was played, at midnight. Teams can play several
  /// matches on one matchday.
  DateTime get matchday =>
      DateTime(playedAt.year, playedAt.month, playedAt.day);

  int get _topScore =>
      teams.fold(0, (top, team) => team.score > top ? team.score : top);

  /// The team with the higher score wins and the other loses; level scores
  /// are a draw.
  MatchOutcome outcomeFor(int teamIndex) {
    final top = _topScore;
    final score = teams[teamIndex].score;
    if (score < top) return MatchOutcome.loss;
    final leaders = teams.where((team) => team.score == top).length;
    return leaders == 1 ? MatchOutcome.win : MatchOutcome.draw;
  }

  /// Index of the team [playerId] played for, or -1 if they did not play.
  int teamIndexOf(int playerId) => teams.indexWhere(
    (team) => team.players.any((player) => player.playerId == playerId),
  );

  bool includesPlayer(int playerId) => teamIndexOf(playerId) >= 0;
}

extension MatchRecordListX on Iterable<MatchRecord> {
  /// Oldest first, with ties in the order they were recorded.
  List<MatchRecord> get chronological => [...this]
    ..sort((a, b) {
      final byDate = a.playedAt.compareTo(b.playedAt);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
}
