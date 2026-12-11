import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/shared/state/generated_teams_controller.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class TeamSwapInstructions extends ConsumerWidget {
  const TeamSwapInstructions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasSelection = ref.watch(teamSwapControllerProvider) != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(
        hasSelection
            ? 'Select a player on another team, or tap again to cancel.'
            : 'Tap players on different teams to swap them.',
        style: TextStyle(
          color: context.colors.onSurfaceVariant,
          fontSize: AppFontSize.bodySmall,
        ),
      ),
    );
  }
}
