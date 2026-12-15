import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_rating.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/state/generated_teams_controller.dart';
import 'package:ball/src/shared/widgets/outlined_card.dart';
import 'package:flutter/gestures.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A generated team. Players can be swapped with a player on another team by
/// tapping one then the other, or by dragging one onto the other.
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  team.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.colors.onSurface,
                    fontSize: AppFontSize.titleSmall,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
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
              key: ValueKey(player.id),
              player: player,
              selected: selectedPlayerId == player.id,
              onTap: () => ref
                  .read(teamSwapControllerProvider.notifier)
                  .selectPlayer(player.id),
              canSwapWith: (other) => !team.containsPlayer(other.id),
              onSwap: (other) => ref
                  .read(generatedTeamsControllerProvider.notifier)
                  .swapPlayers(other.id, player.id),
            ),
        ],
      ),
    );
  }
}

/// A player in a team, which can be tapped, dragged and dropped onto.
class _TeamPlayerRow extends StatelessWidget {
  const _TeamPlayerRow({
    required this.player,
    required this.selected,
    required this.onTap,
    required this.canSwapWith,
    required this.onSwap,
    super.key,
  });

  static const _draggingOpacity = 0.4;
  static const _feedbackElevation = 6.0;
  static const _feedbackMaxWidth = 280.0;

  final Player player;
  final bool selected;
  final VoidCallback onTap;

  /// Whether a player dragged here belongs to a different team.
  final bool Function(Player other) canSwapWith;

  /// Swaps the dragged player with this one.
  final ValueChanged<Player> onSwap;

  @override
  Widget build(BuildContext context) {
    return DragTarget<Player>(
      onWillAcceptWithDetails: (details) => canSwapWith(details.data),
      onAcceptWithDetails: (details) => onSwap(details.data),
      builder: (context, candidates, rejected) {
        final row = _PlayerRowContent(
          player: player,
          selected: selected,
          dropTarget: candidates.isNotEmpty,
          onTap: onTap,
        );
        final dragging = Opacity(opacity: _draggingOpacity, child: row);
        final feedback = _DragFeedback(player: player);
        // A mouse drags straight away; touch needs a long press so the list
        // can still scroll.
        return _MouseDraggable<Player>(
          data: player,
          feedback: feedback,
          childWhenDragging: dragging,
          child: LongPressDraggable<Player>(
            data: player,
            feedback: feedback,
            childWhenDragging: dragging,
            child: row,
          ),
        );
      },
    );
  }
}

class _PlayerRowContent extends StatelessWidget {
  const _PlayerRowContent({
    required this.player,
    required this.selected,
    required this.dropTarget,
    required this.onTap,
  });

  static const _animationDuration = Duration(milliseconds: 150);
  static const _borderWidth = 1.5;

  final Player player;
  final bool selected;

  /// Whether a player from another team is being dragged over this row.
  final bool dropTarget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.sm);
    final highlighted = selected || dropTarget;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          mouseCursor: SystemMouseCursors.click,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: _animationDuration,
            curve: Curves.easeOut,
            constraints: const BoxConstraints(
              minHeight: AppSizes.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: highlighted ? colors.surfaceVariant : colors.transparent,
              borderRadius: radius,
              border: Border.all(
                color: dropTarget ? colors.primary : colors.transparent,
                width: _borderWidth,
              ),
            ),
            child: Row(
              children: [
                AnimatedSize(
                  duration: _animationDuration,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: AppSpacing.xs,
                          ),
                          child: Icon(
                            Icons.check_circle,
                            size: AppIconSize.md,
                            color: colors.primary,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                Expanded(
                  child: Text(
                    player.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    player.mentality.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: AppFontSize.label,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                _RatingBadge(rating: player.rating),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs / 2,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: context.colors.outline),
      ),
      child: Text(
        PlayerRating.label(rating),
        semanticsLabel: 'Rating ${PlayerRating.label(rating)}',
        style: TextStyle(
          color: context.colors.accent,
          fontFamily: AppFonts.monospace,
          fontSize: AppFontSize.label,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// What follows the pointer while a player is dragged.
class _DragFeedback extends StatelessWidget {
  const _DragFeedback({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: _TeamPlayerRow._feedbackMaxWidth,
        minHeight: AppSizes.minTouchTarget,
      ),
      child: Material(
        elevation: _TeamPlayerRow._feedbackElevation,
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.swap_horiz,
                size: AppIconSize.md,
                color: colors.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  player.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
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

/// A [Draggable] that starts as soon as a mouse moves, and ignores touch.
class _MouseDraggable<T extends Object> extends Draggable<T> {
  const _MouseDraggable({
    required super.child,
    required super.feedback,
    super.data,
    super.childWhenDragging,
  });

  static const _devices = {PointerDeviceKind.mouse};

  @override
  MultiDragGestureRecognizer createRecognizer(
    GestureMultiDragStartCallback onStart,
  ) => ImmediateMultiDragGestureRecognizer(
    supportedDevices: _devices,
    allowedButtonsFilter: allowedButtonsFilter,
  )..onStart = onStart;
}
