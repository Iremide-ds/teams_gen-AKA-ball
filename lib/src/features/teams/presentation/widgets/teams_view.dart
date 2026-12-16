import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/widgets/generated_teams_list.dart';
import 'package:material_ui/material_ui.dart';

class TeamsView extends StatelessWidget {
  const TeamsView({required this.teams, required this.onGenerate, super.key});

  final List<Team> teams;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    if (teams.isEmpty) return _NoTeamsYet(onGenerate: onGenerate);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSizes.scrollBottomInset,
      ),
      children: [GeneratedTeamsList(teams: teams, showRecordResult: true)],
    );
  }
}

class _NoTeamsYet extends StatelessWidget {
  const _NoTeamsYet({required this.onGenerate});

  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.shield_outlined,
                size: AppIconSize.hero,
                color: context.colors.primary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'No teams generated',
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontSize: AppFontSize.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Choose a match format and generate balanced teams.',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.colors.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: onGenerate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.primary,
                  foregroundColor: context.colors.onPrimary,
                  minimumSize: const Size(0, AppSizes.minTouchTarget),
                ),
                child: const Text('Open generator'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
