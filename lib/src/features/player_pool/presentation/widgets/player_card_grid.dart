import 'dart:math' as math;

import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/player_card.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:material_ui/material_ui.dart';

/// Player cards laid out in rows of [columns], as a sliver.
///
/// Each row is as tall as its tallest card rather than a fixed extent, so
/// cards never clip when the text is scaled up.
class SliverPlayerCardGrid extends StatelessWidget {
  const SliverPlayerCardGrid({
    required this.players,
    required this.columns,
    required this.onOpen,
    required this.onToggle,
    super.key,
  });

  /// Widest a card grows before another column is added.
  static const _maxCardExtent = 400.0;
  static const _gap = AppSpacing.sm;

  final List<Player> players;
  final int columns;
  final ValueChanged<Player> onOpen;
  final ValueChanged<Player> onToggle;

  /// How many columns fit in [width] without any card growing wider than
  /// the maximum card extent.
  static int columnsFor(double width) =>
      math.max(1, ((width + _gap) / (_maxCardExtent + _gap)).ceil());

  @override
  Widget build(BuildContext context) {
    final rowCount = (players.length / columns).ceil();
    return SliverList.separated(
      itemCount: rowCount,
      separatorBuilder: (_, _) => const SizedBox(height: _gap),
      itemBuilder: (context, row) => _buildRow(row),
    );
  }

  Widget _buildRow(int row) {
    if (columns == 1) return _buildCard(players[row]);
    final start = row * columns;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var column = 0; column < columns; column++) ...[
            if (column > 0) const SizedBox(width: _gap),
            Expanded(
              child: start + column < players.length
                  ? _buildCard(players[start + column])
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCard(Player player) {
    return PlayerCard(
      key: ValueKey(player.id),
      player: player,
      onTap: () => onOpen(player),
      onPlayingChanged: () => onToggle(player),
    );
  }
}
