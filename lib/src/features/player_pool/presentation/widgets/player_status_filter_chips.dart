import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/features/player_pool/domain/models/player_status_filter.dart';
import 'package:ball/src/features/player_pool/presentation/view_models/player_pool_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Chips filtering the pool by whether players are playing.
class PlayerStatusFilterChips extends StatelessWidget {
  const PlayerStatusFilterChips({
    required this.state,
    required this.onChanged,
    this.wrap = false,
    super.key,
  });

  final PlayerPoolState state;
  final ValueChanged<PlayerStatusFilter> onChanged;

  /// Wraps the chips onto more lines instead of scrolling them sideways.
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final chips = [
      for (final filter in PlayerStatusFilter.values)
        _FilterChip(
          label: '${filter.label} (${state.countFor(filter)})',
          selected: state.statusFilter == filter,
          onTap: () => onChanged(filter),
        ),
    ];
    if (wrap) {
      return Wrap(spacing: AppSpacing.sm, children: chips);
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(spacing: AppSpacing.sm, children: chips),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  /// Height of the visible pill; vertical padding grows the tap area to
  /// [_minTapHeight].
  static const _minChipHeight = 32.0;
  static const _minTapHeight = 40.0;
  static const _tapPadding = (_minTapHeight - _minChipHeight) / 2;

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        mouseCursor: SystemMouseCursors.click,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: _tapPadding),
          child: AnimatedContainer(
            duration: kThemeAnimationDuration,
            constraints: const BoxConstraints(minHeight: _minChipHeight),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xxs,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? context.colors.primary
                  : context.colors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(
                color: selected
                    ? context.colors.primary
                    : context.colors.outline,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: selected
                    ? context.colors.onPrimary
                    : context.colors.onSurfaceVariant,
                fontSize: AppFontSize.label,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
