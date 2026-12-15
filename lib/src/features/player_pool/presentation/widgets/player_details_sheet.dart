import 'package:ball/src/core/layout/window_size.dart';
import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_rating.dart';
import 'package:ball/src/shared/widgets/mentality_details.dart';
import 'package:ball/src/shared/widgets/outlined_card.dart';
import 'package:material_ui/material_ui.dart';

/// A player's details, with a button to edit them. Shown as a bottom sheet
/// on compact windows and as a centred dialog on larger ones.
class PlayerDetailsSheet extends StatelessWidget {
  const PlayerDetailsSheet({
    required this.player,
    this.asDialog = false,
    super.key,
  });

  /// Share of the screen height the sheet may take up.
  static const _maxHeightFraction = 0.78;

  final Player player;

  /// Whether this is shown in a dialog rather than a bottom sheet.
  final bool asDialog;

  /// Shows the details for [player] and completes with `true` if the user
  /// chose to edit them.
  static Future<bool> show(BuildContext context, Player player) async {
    final wantsEdit = WindowSize.of(context).isAtLeastMedium
        ? await showDialog<bool>(
            context: context,
            builder: (context) => Dialog(
              backgroundColor: context.colors.transparent,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.contentMaxWidth,
                ),
                child: PlayerDetailsSheet(player: player, asDialog: true),
              ),
            ),
          )
        : await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            backgroundColor: context.colors.transparent,
            builder: (_) => PlayerDetailsSheet(player: player),
          );
    return wantsEdit ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * _maxHeightFraction,
      ),
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: asDialog
            ? BorderRadius.circular(AppRadius.sheet)
            : const BorderRadius.vertical(
                top: Radius.circular(AppRadius.sheet),
              ),
      ),
      clipBehavior: asDialog ? Clip.antiAlias : Clip.none,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            asDialog ? AppSpacing.xxl : AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!asDialog) ...[
                const Center(child: _DragHandle()),
                const SizedBox(height: AppSpacing.lg),
              ],
              _PlayerSummary(player: player),
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(true),
                icon: const Icon(Icons.edit),
                label: const Text('Edit player'),
              ),
              const SizedBox(height: AppSpacing.lg),
              MentalityDetails(mentality: player.mentality),
            ],
          ),
        ),
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  static const _width = 40.0;
  static const _height = 4.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _width,
      height: _height,
      decoration: BoxDecoration(
        color: context.colors.outline,
        borderRadius: BorderRadius.circular(_height / 2),
      ),
    );
  }
}

class _PlayerSummary extends StatelessWidget {
  const _PlayerSummary({required this.player});

  final Player player;

  String get _positionsLabel => player.positions.isEmpty
      ? 'Position unspecified'
      : player.positions.map((position) => position.label).join(', ');

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                player.name,
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontSize: AppFontSize.headline,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                player.mentality.name,
                style: TextStyle(
                  color: context.colors.primary,
                  fontSize: AppFontSize.body,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                _positionsLabel,
                style: TextStyle(color: context.colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
        OutlinedCard(
          radius: AppRadius.md,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Text(
            PlayerRating.label(player.rating),
            style: const TextStyle(
              fontFamily: AppFonts.monospace,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
