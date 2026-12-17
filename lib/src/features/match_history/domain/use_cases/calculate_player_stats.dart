import 'package:ball/src/shared/models/match_record.dart';
import 'package:ball/src/shared/models/player.dart';

/// A run of the same result in a player's most recent matches.
class Streak {
  const Streak({required this.outcome, required this.length});

  final MatchOutcome outcome;
  final int length;

  /// For example `W3` for three wins in a row.
  String get label => '${outcome.letter}$length';
}

/// A player's record across every recorded match.
class PlayerStats {
  const PlayerStats({
    required this.playerId,
    required this.name,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.matchdaysAttended,
    required this.eligibleMatchdays,
    required this.currentStreak,
    required this.lastPlayed,
  });

  final int playerId;
  final String name;
  final int wins;
  final int draws;
  final int losses;

  /// Matchdays on which the player played at least one match.
  final int matchdaysAttended;

  /// Matchdays recorded since the player's first one, including it: the
  /// matchdays they could have attended. Attendance counts matchdays, not
  /// matches, because teams can play several matches on one matchday.
  final int eligibleMatchdays;

  /// Null when the player has no matches.
  final Streak? currentStreak;

  /// Null when the player has no matches.
  final DateTime? lastPlayed;

  int get played => wins + draws + losses;

  bool get hasPlayed => played > 0;

  /// Share of matches won, from 0 to 1; 0 with no matches.
  double get winRate => hasPlayed ? wins / played : 0;

  /// Share of eligible matchdays attended, from 0 to 1; 0 with no matches.
  double get attendanceRate =>
      eligibleMatchdays == 0 ? 0 : matchdaysAttended / eligibleMatchdays;
}

/// Works out each player's wins, draws, losses, streak and attendance.
class CalculatePlayerStats {
  const CalculatePlayerStats();

  /// Stats for everyone in [players], plus anyone who appears only in
  /// [matches]. Players who have played come first, by win rate, then
  /// matches played, then name; the rest follow by name.
  List<PlayerStats> execute({
    required List<MatchRecord> matches,
    required List<Player> players,
  }) {
    final ordered = matches.chronological;
    final names = <int, String>{
      for (final match in ordered)
        for (final team in match.teams)
          for (final player in team.players) player.playerId: player.name,
      // The pool's current names win over names copied into old matches.
      for (final player in players) player.id: player.name,
    };
    final matchdays = [
      for (final day in {for (final match in ordered) match.matchday}) day,
    ];
    final stats = [
      for (final MapEntry(key: id, value: name) in names.entries)
        _statsFor(id, name, ordered, matchdays),
    ];
    return stats..sort(_compare);
  }

  static PlayerStats _statsFor(
    int playerId,
    String name,
    List<MatchRecord> chronological,
    List<DateTime> matchdays,
  ) {
    var wins = 0;
    var draws = 0;
    var losses = 0;
    final attended = <DateTime>{};
    final outcomes = <MatchOutcome>[];
    DateTime? lastPlayed;
    for (final match in chronological) {
      final teamIndex = match.teamIndexOf(playerId);
      if (teamIndex < 0) continue;
      attended.add(match.matchday);
      lastPlayed = match.playedAt;
      final outcome = match.outcomeFor(teamIndex);
      outcomes.add(outcome);
      switch (outcome) {
        case MatchOutcome.win:
          wins++;
        case MatchOutcome.draw:
          draws++;
        case MatchOutcome.loss:
          losses++;
      }
    }
    return PlayerStats(
      playerId: playerId,
      name: name,
      wins: wins,
      draws: draws,
      losses: losses,
      matchdaysAttended: attended.length,
      eligibleMatchdays: attended.isEmpty
          ? 0
          : matchdays.length - matchdays.indexOf(attended.first),
      currentStreak: _currentStreak(outcomes),
      lastPlayed: lastPlayed,
    );
  }

  static Streak? _currentStreak(List<MatchOutcome> outcomes) {
    if (outcomes.isEmpty) return null;
    final latest = outcomes.last;
    var length = 0;
    for (final outcome in outcomes.reversed) {
      if (outcome != latest) break;
      length++;
    }
    return Streak(outcome: latest, length: length);
  }

  static int _compare(PlayerStats a, PlayerStats b) {
    if (a.hasPlayed != b.hasPlayed) return a.hasPlayed ? -1 : 1;
    final byWinRate = b.winRate.compareTo(a.winRate);
    if (byWinRate != 0) return byWinRate;
    final byPlayed = b.played.compareTo(a.played);
    if (byPlayed != 0) return byPlayed;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }
}
