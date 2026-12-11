import 'package:ball/src/features/teams/presentation/widgets/teams_view.dart';
import 'package:ball/src/shared/state/generated_teams_controller.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class TeamsScreen extends ConsumerWidget {
  const TeamsScreen({required this.onGenerate, super.key});

  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teams = ref.watch(generatedTeamsControllerProvider);
    return TeamsView(teams: teams, onGenerate: onGenerate);
  }
}
