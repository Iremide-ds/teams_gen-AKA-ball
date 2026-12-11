import 'package:ball/src/shared/models/player.dart';

class Team {
  const Team({required this.name, required this.players});

  final String name;
  final List<Player> players;

  double get averageRating => players.averageRating;

  bool containsPlayer(int playerId) =>
      players.any((player) => player.id == playerId);

  Team withPlayers(List<Player> players) => Team(name: name, players: players);
}

extension TeamListX on List<Team> {
  /// Index of the team that [playerId] belongs to, or -1 if none.
  int indexOfPlayer(int playerId) =>
      indexWhere((team) => team.containsPlayer(playerId));

  /// Plain-text roster: each team name followed by its players as a list.
  String toShareText() => map(_teamShareText).join('\n\n');

  static String _teamShareText(Team team) => [
    team.name,
    for (final player in team.players) '- ${player.name}',
  ].join('\n');
}
