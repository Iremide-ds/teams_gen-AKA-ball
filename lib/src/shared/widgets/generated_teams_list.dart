import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/widgets/share_teams_button.dart';
import 'package:ball/src/shared/widgets/team_card.dart';
import 'package:ball/src/shared/widgets/team_swap_instructions.dart';
import 'package:material_ui/material_ui.dart';

/// Generated teams with the share action and swap instructions above them.
class GeneratedTeamsList extends StatelessWidget {
  const GeneratedTeamsList({required this.teams, super.key});

  final List<Team> teams;

  @override
  Widget build(BuildContext context) {
    if (teams.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShareTeamsButton(teams: teams),
        const SizedBox(height: AppSpacing.md),
        const TeamSwapInstructions(),
        for (final team in teams)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: TeamCard(team: team),
          ),
      ],
    );
  }
}
