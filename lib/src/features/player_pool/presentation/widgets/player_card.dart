import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_rating.dart';
import 'package:material_ui/material_ui.dart';

class PlayerCard extends StatelessWidget {
  const PlayerCard({
    required this.player,
    required this.onTap,
    required this.onPlayingChanged,
    super.key,
  });

  /// Grows with the text scale rather than clipping it.
  static const _minHeight = 66.0;
  static const _borderWidth = 1.0;
  static const _playingBorderWidth = 1.5;

  final Player player;
  final VoidCallback onTap;
  final VoidCallback onPlayingChanged;

  @override
  Widget build(BuildContext context) {
    final playing = player.playing;
    final radius = BorderRadius.circular(AppRadius.lg);
    return AnimatedContainer(
      duration: kThemeAnimationDuration,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: playing ? context.colors.surface : context.colors.background,
        borderRadius: radius,
        border: Border.all(
          color: playing ? context.colors.primary : context.colors.outline,
          width: playing ? _playingBorderWidth : _borderWidth,
        ),
      ),
      // Transparent material so the ink shows above the card's colour.
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          mouseCursor: SystemMouseCursors.click,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Padding(
              // The toggle's touch target supplies the leading inset.
              padding: const EdgeInsets.only(
                right: AppSpacing.md,
                top: AppSpacing.xxs,
                bottom: AppSpacing.xxs,
              ),
              child: Row(
                children: [
                  _PlayingToggle(playing: playing, onTap: onPlayingChanged),
                  const SizedBox(width: AppSpacing.xxs),
                  Expanded(child: _NameAndMentality(player: player)),
                  const SizedBox(width: AppSpacing.sm),
                  _RatingPill(rating: player.rating),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(
                    Icons.chevron_right,
                    size: AppIconSize.lg,
                    color: context.colors.onSurface,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A round checkbox marking whether the player is playing. The circle is
/// small, but the whole touch target around it toggles, so taps near it do
/// not open the player.
class _PlayingToggle extends StatelessWidget {
  const _PlayingToggle({required this.playing, required this.onTap});

  static const _size = 20.0;

  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      checked: playing,
      label: 'Playing',
      child: InkWell(
        onTap: onTap,
        mouseCursor: SystemMouseCursors.click,
        customBorder: const CircleBorder(),
        child: SizedBox.square(
          dimension: AppSizes.minTouchTarget,
          child: Center(
            child: AnimatedContainer(
              duration: kThemeAnimationDuration,
              width: _size,
              height: _size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: playing
                    ? context.colors.primary
                    : context.colors.surface,
                border: Border.all(
                  color: playing
                      ? context.colors.primary
                      : context.colors.outlineStrong,
                ),
              ),
              child: AnimatedSwitcher(
                duration: kThemeAnimationDuration,
                child: playing
                    ? Icon(
                        Icons.check,
                        size: AppIconSize.xs,
                        color: context.colors.onPrimary,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NameAndMentality extends StatelessWidget {
  const _NameAndMentality({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          player.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: AppFontSize.body,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          player.mentality.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: AppFontSize.label,
          ),
        ),
      ],
    );
  }
}

class _RatingPill extends StatelessWidget {
  const _RatingPill({required this.rating});

  static const _minWidth = 48.0;
  static const _minHeight = 24.0;

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: _minWidth,
        minHeight: _minHeight,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: context.colors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      // Centres the label without stretching the pill to the card's height.
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          PlayerRating.label(rating),
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: AppFontSize.label,
            fontFamily: AppFonts.monospace,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
