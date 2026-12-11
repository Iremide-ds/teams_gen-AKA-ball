import 'package:ball/src/core/router/navigation_extensions.dart';
import 'package:ball/src/core/router/routes.dart';
import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/features/player_pool/domain/models/player_status_filter.dart';
import 'package:ball/src/features/player_pool/presentation/view_models/player_pool_controller.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/player_card.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/player_details_sheet.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/squad_card.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:material_ui/material_ui.dart';

class PlayerPoolView extends StatelessWidget {
  const PlayerPoolView({
    required this.state,
    required this.onSearchChanged,
    required this.onStatusFilterChanged,
    required this.onTogglePlayer,
    required this.onSelectAll,
    super.key,
  });

  final PlayerPoolState state;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<PlayerStatusFilter> onStatusFilterChanged;
  final Future<void> Function(Player) onTogglePlayer;
  final Future<void> Function() onSelectAll;

  Future<void> _openDetails(BuildContext context, Player player) async {
    final wantsEdit = await PlayerDetailsSheet.show(context, player);
    if (wantsEdit && context.mounted) {
      await context.safelyPush(PlayerFormRoute(), player);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSizes.scrollBottomInset,
      ),
      children: [
        SquadCard(
          playingCount: state.playingCount,
          totalCount: state.players.length,
          averageRating: state.averageRating,
          onSelectAll: onSelectAll,
        ),
        const SizedBox(height: AppSpacing.lg),
        _SearchField(onChanged: onSearchChanged),
        const SizedBox(height: AppSpacing.md),
        _StatusFilterChips(state: state, onChanged: onStatusFilterChanged),
        const SizedBox(height: AppSpacing.md),
        for (final player in state.visiblePlayers)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: PlayerCard(
              player: player,
              onTap: () => _openDetails(context, player),
              onPlayingChanged: () => onTogglePlayer(player),
            ),
          ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onChanged});

  static const _height = 40.0;

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: context.colors.outline),
    );
    return SizedBox(
      height: _height,
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          filled: true,
          fillColor: context.colors.surface,
          isDense: true,
          prefixIcon: Icon(
            Icons.search,
            size: AppIconSize.lg,
            color: context.colors.onSurfaceVariant,
          ),
          hintText: 'Search by name or mentality...',
          hintStyle: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: AppFontSize.body,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          border: border,
          enabledBorder: border,
        ),
      ),
    );
  }
}

class _StatusFilterChips extends StatelessWidget {
  const _StatusFilterChips({required this.state, required this.onChanged});

  final PlayerPoolState state;
  final ValueChanged<PlayerStatusFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in PlayerStatusFilter.values)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: _FilterChip(
                label: '${filter.label} (${state.countFor(filter)})',
                selected: state.statusFilter == filter,
                onTap: () => onChanged(filter),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const _height = 28.0;

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        height: _height,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? context.colors.primary
              : context.colors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? context.colors.primary : context.colors.outline,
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
    );
  }
}
