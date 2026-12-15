import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/shared/state/generated_teams_controller.dart';
import 'package:flutter/rendering.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// How to swap players, which changes once a player is selected.
class TeamSwapInstructions extends ConsumerWidget {
  const TeamSwapInstructions({super.key});

  static const _mouseDragHint =
      'Or drag a player onto someone on another team.';
  static const _touchDragHint =
      'Or press and hold a player, then drag them onto another team.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasSelection = ref.watch(teamSwapControllerProvider) != null;
    final style = TextStyle(
      color: context.colors.onSurfaceVariant,
      fontSize: AppFontSize.bodySmall,
    );
    final mouseTracker = RendererBinding.instance.mouseTracker;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hasSelection
              ? 'Select a player on another team, or tap again to cancel.'
              : 'Tap players on different teams to swap them.',
          style: style,
        ),
        if (!hasSelection)
          ListenableBuilder(
            listenable: mouseTracker,
            builder: (context, _) => Text(
              mouseTracker.mouseIsConnected ? _mouseDragHint : _touchDragHint,
              style: style,
            ),
          ),
      ],
    );
  }
}
