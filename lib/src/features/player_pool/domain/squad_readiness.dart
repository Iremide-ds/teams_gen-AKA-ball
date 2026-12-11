import 'package:ball/src/shared/models/match_format.dart';

/// Tells the user whether enough players are playing for the default match
/// format, how many would be substitutes, and whether one more player per
/// team would also fit.
String squadReadinessMessage(int playingCount) {
  const teams = MatchFormat.defaultNumberOfTeams;
  const perTeam = MatchFormat.defaultPlayersPerTeam;
  const largerPerTeam = perTeam + 1;
  const minimumPlayers = teams * perTeam;
  const largerFormatPlayers = teams * largerPerTeam;

  if (playingCount < minimumPlayers) {
    return 'Select at least $minimumPlayers players to generate teams.';
  }
  final substitutes = playingCount - minimumPlayers;
  final ready = 'Ready for $teams×$perTeam ($substitutes sub)';
  return playingCount >= largerFormatPlayers
      ? '$ready or $teams×$largerPerTeam.'
      : '$ready.';
}
