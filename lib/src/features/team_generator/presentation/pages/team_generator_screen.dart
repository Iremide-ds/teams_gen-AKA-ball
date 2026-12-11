import 'package:ball/src/features/team_generator/presentation/view_models/team_generator_controller.dart';
import 'package:ball/src/features/team_generator/presentation/widgets/generator_view.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/state/generated_teams_controller.dart';
import 'package:ball/src/shared/state/players_controller.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class TeamGeneratorScreen extends ConsumerWidget {
  const TeamGeneratorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(teamGeneratorControllerProvider);
    final playingCount = ref.watch(
      playersControllerProvider.select(
        (players) => players.requireValue.playingCount,
      ),
    );
    final teams = ref.watch(generatedTeamsControllerProvider);
    final controller = ref.read(teamGeneratorControllerProvider.notifier);
    return GeneratorView(
      state: state,
      validation: state.validate(playingCount),
      playingCount: playingCount,
      teams: teams,
      onPlayersPerTeamChanged: controller.setPlayersPerTeam,
      onNumberOfTeamsChanged: controller.setNumberOfTeams,
      onGenerate: controller.generateTeams,
    );
  }
}
