import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_rating.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/state/generated_teams_controller.dart';
import 'package:ball/src/shared/widgets/outlined_card.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class TeamCard extends ConsumerWidget {
  const TeamCard({required this.team, super.key});

  static const _padding = 14.0;
  static const _headerGap = 10.0;

  final Team team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPlayerId = ref.watch(teamSwapControllerProvider);
    return OutlinedCard(
      padding: const EdgeInsets.all(_padding),
      radius: AppRadius.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                team.name,
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontSize: AppFontSize.titleSmall,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Avg ${PlayerRating.average(team.averageRating)}',
                style: TextStyle(
                  color: context.colors.accent,
                  fontFamily: AppFonts.monospace,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: _headerGap),
          for (final player in team.players)
            _TeamPlayerRow(
              player: player,
              selected: selectedPlayerId == player.id,
              onTap: () => ref
                  .read(teamSwapControllerProvider.notifier)
                  .selectPlayer(player.id),
            ),
        ],
      ),
    );
  }
}

class _TeamPlayerRow extends StatelessWidget {
  const _TeamPlayerRow({
    required this.player,
    required this.selected,
    required this.onTap,
  });

  static const _minHeight = 40.0;

  final Player player;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: _minHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: selected
                ? context.colors.surfaceVariant
                : context.colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            children: [
              if (selected) ...[
                Icon(
                  Icons.check_circle,
                  size: AppIconSize.md,
                  color: context.colors.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Expanded(
                child: Text(
                  player.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  player.mentality.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.colors.onSurfaceVariant,
                    fontSize: AppFontSize.label,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
