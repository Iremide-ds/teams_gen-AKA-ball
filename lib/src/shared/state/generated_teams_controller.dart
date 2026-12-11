import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/state/players_controller.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final generatedTeamsControllerProvider =
    NotifierProvider<GeneratedTeamsController, List<Team>>(
      GeneratedTeamsController.new,
      dependencies: [playersControllerProvider],
    );

/// The latest generated teams; cleared whenever the player pool changes.
class GeneratedTeamsController extends Notifier<List<Team>> {
  @override
  List<Team> build() {
    ref.listen(playersControllerProvider, (previous, next) => clear());
    return const [];
  }

  void setTeams(List<Team> teams) {
    state = teams;
  }

  void clear() {
    state = const [];
  }

  /// Swaps two players who are on different teams.
  void swapPlayers(int firstId, int secondId) {
    final firstTeam = state.indexOfPlayer(firstId);
    final secondTeam = state.indexOfPlayer(secondId);
    if (firstTeam < 0 || secondTeam < 0 || firstTeam == secondTeam) {
      throw ArgumentError('Players must belong to different generated teams');
    }

    final firstPlayers = [...state[firstTeam].players];
    final secondPlayers = [...state[secondTeam].players];
    final firstIndex = firstPlayers.indexWhere((p) => p.id == firstId);
    final secondIndex = secondPlayers.indexWhere((p) => p.id == secondId);
    final firstPlayer = firstPlayers[firstIndex];
    firstPlayers[firstIndex] = secondPlayers[secondIndex];
    secondPlayers[secondIndex] = firstPlayer;

    state = [
      for (final (index, team) in state.indexed)
        if (index == firstTeam)
          team.withPlayers(firstPlayers)
        else if (index == secondTeam)
          team.withPlayers(secondPlayers)
        else
          team,
    ];
  }
}

final teamSwapControllerProvider = NotifierProvider<TeamSwapController, int?>(
  TeamSwapController.new,
  dependencies: [generatedTeamsControllerProvider],
);

/// The id of the player selected for a manual swap, if any.
class TeamSwapController extends Notifier<int?> {
  @override
  int? build() {
    ref.listen(generatedTeamsControllerProvider, (previous, next) {
      state = null;
    });
    return null;
  }

  /// Tapping the selected player cancels the selection; tapping a teammate
  /// moves the selection; tapping a player on another team swaps them.
  void selectPlayer(int playerId) {
    final teams = ref.read(generatedTeamsControllerProvider);
    final teamIndex = teams.indexOfPlayer(playerId);
    if (teamIndex < 0) throw StateError('Player $playerId is not in a team');

    final selected = state;
    if (selected == playerId) {
      state = null;
    } else if (selected == null || teams[teamIndex].containsPlayer(selected)) {
      state = playerId;
    } else {
      ref
          .read(generatedTeamsControllerProvider.notifier)
          .swapPlayers(selected, playerId);
      state = null;
    }
  }
}
