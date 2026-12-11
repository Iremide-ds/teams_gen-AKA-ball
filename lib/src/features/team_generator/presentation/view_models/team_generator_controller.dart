import 'package:ball/src/features/team_generator/domain/use_cases/generate_balanced_teams.dart';
import 'package:ball/src/shared/models/match_format.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/state/generated_teams_controller.dart';
import 'package:ball/src/shared/state/players_controller.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final generateBalancedTeamsProvider = Provider<GenerateBalancedTeams>(
  (ref) => const GenerateBalancedTeams(),
);

final teamGeneratorControllerProvider =
    NotifierProvider<TeamGeneratorController, TeamGeneratorState>(
      TeamGeneratorController.new,
      dependencies: [
        playersControllerProvider,
        generatedTeamsControllerProvider,
      ],
    );

class TeamGeneratorController extends Notifier<TeamGeneratorState> {
  GeneratedTeamsController get _generatedTeams =>
      ref.read(generatedTeamsControllerProvider.notifier);

  @override
  TeamGeneratorState build() => const TeamGeneratorState();

  void setPlayersPerTeam(int? value) => _changeSettings(
    TeamGeneratorState(
      playersPerTeam: value,
      numberOfTeams: state.numberOfTeams,
    ),
  );

  void setNumberOfTeams(int? value) => _changeSettings(
    TeamGeneratorState(
      playersPerTeam: state.playersPerTeam,
      numberOfTeams: value,
    ),
  );

  void generateTeams() {
    final players = ref.read(playersControllerProvider).requireValue;
    if (!state.validate(players.playingCount).isValid) {
      _generatedTeams.clear();
      return;
    }
    _generatedTeams.setTeams(
      ref
          .read(generateBalancedTeamsProvider)
          .execute(
            players: players,
            playersPerTeam: state.playersPerTeam!,
            numberOfTeams: state.numberOfTeams!,
          ),
    );
  }

  /// Teams made with the old settings no longer match, so they are cleared.
  void _changeSettings(TeamGeneratorState settings) {
    _generatedTeams.clear();
    state = settings;
  }
}

/// User-entered team settings; a null value means the input is not a number.
class TeamGeneratorState {
  const TeamGeneratorState({
    this.playersPerTeam = MatchFormat.defaultPlayersPerTeam,
    this.numberOfTeams = MatchFormat.defaultNumberOfTeams,
  });

  static const minPlayersPerTeam = 1;
  static const minTeams = 2;
  static const maxValue = 99;

  /// Longest input, in digits, that can hold [maxValue].
  static final maxInputLength = maxValue.toString().length;

  final int? playersPerTeam;
  final int? numberOfTeams;

  int? get requiredPlayers => playersPerTeam == null || numberOfTeams == null
      ? null
      : playersPerTeam! * numberOfTeams!;

  TeamGeneratorValidation validate(int playingCount) {
    final perTeamError = _rangeError(playersPerTeam, minPlayersPerTeam);
    final teamsError = _rangeError(numberOfTeams, minTeams);
    final required = requiredPlayers;
    final notEnoughPlayers =
        perTeamError == null && teamsError == null && required! > playingCount;
    return TeamGeneratorValidation(
      playersPerTeamError: perTeamError,
      numberOfTeamsError: teamsError,
      playersError: notEnoughPlayers
          ? 'Needs $required players but only $playingCount are playing'
          : null,
    );
  }

  static String? _rangeError(int? value, int min) => switch (value) {
    null => 'Enter a whole number',
    final number when number < min => 'Must be at least $min',
    final number when number > maxValue => 'Must be at most $maxValue',
    _ => null,
  };
}

class TeamGeneratorValidation {
  const TeamGeneratorValidation({
    this.playersPerTeamError,
    this.numberOfTeamsError,
    this.playersError,
  });

  final String? playersPerTeamError;
  final String? numberOfTeamsError;
  final String? playersError;

  /// Whether both inputs are in range, regardless of how many are playing.
  bool get hasValidFormat =>
      playersPerTeamError == null && numberOfTeamsError == null;

  bool get isValid => hasValidFormat && playersError == null;
}
