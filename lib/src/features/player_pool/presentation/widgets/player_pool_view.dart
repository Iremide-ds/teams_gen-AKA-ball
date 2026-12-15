import 'dart:math' as math;

import 'package:ball/src/core/layout/window_size.dart';
import 'package:ball/src/core/router/navigation_extensions.dart';
import 'package:ball/src/core/router/routes.dart';
import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/features/player_pool/domain/models/player_status_filter.dart';
import 'package:ball/src/features/player_pool/presentation/view_models/player_pool_controller.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/player_card_grid.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/player_details_sheet.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/player_pool_empty_state.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/player_search_field.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/player_status_filter_chips.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/squad_card.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The player pool tab. Adapts to the width it is given:
///
/// * compact: one scrolling column of cards;
/// * medium: the same column with cards in two columns;
/// * expanded: the squad summary and filters in a side pane beside a grid of
///   cards.
///
/// `/` or Ctrl/Cmd+F focuses the search while the tab has focus.
class PlayerPoolView extends StatefulWidget {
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

  @override
  State<PlayerPoolView> createState() => _PlayerPoolViewState();
}

class _PlayerPoolViewState extends State<PlayerPoolView> {
  static const _mediumColumns = 2;
  static const _contentPadding = EdgeInsets.fromLTRB(
    AppSpacing.lg,
    AppSpacing.lg,
    AppSpacing.lg,
    AppSizes.scrollBottomInset,
  );

  late final _searchController = TextEditingController(
    text: widget.state.searchQuery,
  );
  final _searchFocusNode = FocusNode(debugLabel: 'Player search');

  PlayerPoolState get _state => widget.state;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    final isFind =
        event.logicalKey == LogicalKeyboardKey.keyF &&
        (keyboard.isControlPressed || keyboard.isMetaPressed);
    // Let `/` through as text while the search is being typed in.
    final isSlash =
        !_searchFocusNode.hasFocus &&
        (event.logicalKey == LogicalKeyboardKey.slash ||
            event.character == '/');
    if (!isFind && !isSlash) return KeyEventResult.ignored;
    _searchFocusNode.requestFocus();
    _searchController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _searchController.text.length,
    );
    return KeyEventResult.handled;
  }

  void _clearFilters() {
    _searchController.clear();
    widget.onSearchChanged('');
    widget.onStatusFilterChanged(PlayerStatusFilter.all);
  }

  Future<void> _openDetails(Player player) async {
    final wantsEdit = await PlayerDetailsSheet.show(context, player);
    if (wantsEdit && mounted) {
      await context.safelyPush(PlayerFormRoute(), player);
    }
  }

  @override
  Widget build(BuildContext context) {
    // A scope, so focus returns here (and the shortcuts keep working) when
    // the search field is unfocused.
    return FocusScope(
      autofocus: true,
      onKeyEvent: _handleKey,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return switch (WindowSize.fromWidth(width)) {
            WindowSize.compact => _buildColumn(width, columns: 1),
            WindowSize.medium => _buildColumn(width, columns: _mediumColumns),
            WindowSize.expanded => _buildTwoPane(),
          };
        },
      ),
    );
  }

  /// One scrolling column, centred and capped on wide windows.
  Widget _buildColumn(double width, {required int columns}) {
    final gutter = math.max(
      AppSpacing.lg,
      (width - AppSizes.wideContentMaxWidth) / 2,
    );
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: _contentPadding.copyWith(left: gutter, right: gutter),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSquadCard(),
                    const SizedBox(height: AppSpacing.lg),
                    ..._buildFilters(wrapChips: false),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
              _buildPlayers(columns),
            ],
          ),
        ),
      ],
    );
  }

  /// Squad summary and filters in a side pane, beside a grid of players.
  Widget _buildTwoPane() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppSizes.wideContentMaxWidth,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: AppSizes.sidePaneWidth,
              child: SingleChildScrollView(
                padding: _contentPadding.copyWith(right: 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSquadCard(),
                    const SizedBox(height: AppSpacing.lg),
                    ..._buildFilters(wrapChips: true),
                  ],
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final listWidth =
                      constraints.maxWidth - _contentPadding.horizontal;
                  return CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: _contentPadding,
                        sliver: _buildPlayers(
                          SliverPlayerCardGrid.columnsFor(listWidth),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSquadCard() {
    return SquadCard(
      playingCount: _state.playingCount,
      totalCount: _state.players.length,
      averageRating: _state.averageRating,
      onSelectAll: widget.onSelectAll,
    );
  }

  List<Widget> _buildFilters({required bool wrapChips}) {
    return [
      PlayerSearchField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        onChanged: widget.onSearchChanged,
      ),
      const SizedBox(height: AppSpacing.sm),
      PlayerStatusFilterChips(
        state: _state,
        onChanged: widget.onStatusFilterChanged,
        wrap: wrapChips,
      ),
    ];
  }

  /// The players as a sliver, or a message when there are none to show.
  Widget _buildPlayers(int columns) {
    if (_state.players.isEmpty) {
      return const SliverToBoxAdapter(child: PlayerPoolEmptyState.noPlayers());
    }
    final players = _state.visiblePlayers;
    if (players.isEmpty) {
      return SliverToBoxAdapter(
        child: PlayerPoolEmptyState.noMatches(onClearFilters: _clearFilters),
      );
    }
    return SliverPlayerCardGrid(
      players: players,
      columns: columns,
      onOpen: _openDetails,
      onToggle: widget.onTogglePlayer,
    );
  }
}
