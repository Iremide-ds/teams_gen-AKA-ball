import 'dart:math' as math;

import 'package:ball/src/core/data/constants/app_assets.dart';
import 'package:ball/src/core/layout/window_size.dart';
import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/features/player_pool/domain/squad_readiness.dart';
import 'package:ball/src/shared/models/player_rating.dart';
import 'package:ball/src/shared/widgets/outlined_card.dart';
import 'package:material_ui/material_ui.dart';

/// Summary of who is playing, shown above the player pool.
class SquadCard extends StatelessWidget {
  const SquadCard({
    required this.playingCount,
    required this.totalCount,
    required this.averageRating,
    required this.onSelectAll,
    super.key,
  });

  /// The image keeps this shape on narrow cards and stops growing at
  /// [_maxImageHeight] on wide ones.
  static const _imageAspectRatio = 2.5;
  static const _maxImageHeight = 144.0;

  final int playingCount;
  final int totalCount;
  final double averageRating;
  final VoidCallback onSelectAll;

  @override
  Widget build(BuildContext context) {
    return OutlinedCard(
      color: context.colors.surfaceVariant,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Decorative, so it gives way to the content on short windows.
          if (!WindowSize.isShort(context))
            LayoutBuilder(
              builder: (context, constraints) => SizedBox(
                width: double.infinity,
                height: math.min(
                  constraints.maxWidth / _imageAspectRatio,
                  _maxImageHeight,
                ),
                child: Image.asset(
                  AppAssets.footballPlayers,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Expanded(child: _buildSummary(context)),
                TextButton(
                  onPressed: onSelectAll,
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.primary,
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text(
                    'Select all',
                    style: TextStyle(
                      fontSize: AppFontSize.label,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            Text(
              '$playingCount of $totalCount playing',
              style: TextStyle(
                color: context.colors.onSurface,
                fontSize: AppFontSize.title,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Avg ${PlayerRating.average(averageRating)}/${PlayerRating.max}',
              style: TextStyle(
                color: context.colors.accent,
                fontSize: AppFontSize.label,
                fontWeight: FontWeight.w700,
                fontFamily: AppFonts.monospace,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          squadReadinessMessage(playingCount),
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: AppFontSize.body,
          ),
        ),
      ],
    );
  }
}
