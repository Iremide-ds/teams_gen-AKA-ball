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

  static const _height = 66.0;
  static const _borderWidth = 1.0;
  static const _playingBorderWidth = 1.5;

  final Player player;
  final VoidCallback onTap;
  final VoidCallback onPlayingChanged;

  @override
  Widget build(BuildContext context) {
    final playing = player.playing;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        height: _height,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: playing ? context.colors.surface : context.colors.background,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: playing ? context.colors.primary : context.colors.outline,
            width: playing ? _playingBorderWidth : _borderWidth,
          ),
        ),
        child: Row(
          children: [
            _PlayingToggle(playing: playing, onTap: onPlayingChanged),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _NameAndMentality(player: player)),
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
    );
  }
}

/// A round checkbox marking whether the player is playing.
class _PlayingToggle extends StatelessWidget {
  const _PlayingToggle({required this.playing, required this.onTap});

  static const _size = 20.0;

  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(_size),
      child: Container(
        width: _size,
        height: _size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: playing ? context.colors.primary : context.colors.surface,
          border: Border.all(
            color: playing
                ? context.colors.primary
                : context.colors.outlineStrong,
          ),
        ),
        child: playing
            ? Icon(
                Icons.check,
                size: AppIconSize.xs,
                color: context.colors.onPrimary,
              )
            : null,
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

  static const _width = 48.0;
  static const _height = 24.0;

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _width,
      height: _height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        PlayerRating.label(rating),
        style: TextStyle(
          color: context.colors.onSurface,
          fontSize: AppFontSize.label,
          fontFamily: AppFonts.monospace,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
