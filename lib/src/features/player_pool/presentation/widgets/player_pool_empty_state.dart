import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// Shown in place of the player list when it has nothing to show.
class PlayerPoolEmptyState extends StatelessWidget {
  /// The pool has no players at all.
  const PlayerPoolEmptyState.noPlayers({super.key})
    : icon = Icons.group_add_outlined,
      title = 'No players yet',
      message = 'Tap Add to start building your squad.',
      onClearFilters = null;

  /// The search or status filter hides every player.
  const PlayerPoolEmptyState.noMatches({
    required VoidCallback this.onClearFilters,
    super.key,
  }) : icon = Icons.search_off,
       title = 'No players match',
       message = 'Try a different search or filter.';

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
      child: Column(
        children: [
          Icon(
            icon,
            size: AppIconSize.hero,
            color: context.colors.onSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.onSurface,
              fontSize: AppFontSize.titleSmall,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: AppFontSize.body,
            ),
          ),
          if (onClearFilters case final onClearFilters?) ...[
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: onClearFilters,
              icon: const Icon(Icons.filter_alt_off),
              label: const Text('Clear filters'),
            ),
          ],
        ],
      ),
    );
  }
}
