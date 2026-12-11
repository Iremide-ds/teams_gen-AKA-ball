import 'package:ball/src/core/services/notification_service.dart';
import 'package:ball/src/features/player_pool/domain/models/player_status_filter.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/state/players_controller.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final playerPoolControllerProvider =
    NotifierProvider<PlayerPoolController, PlayerPoolState>(
      PlayerPoolController.new,
      dependencies: [playersControllerProvider],
    );

/// Search and filter state for the player pool tab.
class PlayerPoolController extends Notifier<PlayerPoolState> {
  static const _updateFailedMessage =
      'Unable to update players. Please try again.';

  PlayersController get _players =>
      ref.read(playersControllerProvider.notifier);

  @override
  PlayerPoolState build() {
    ref.listen(playersControllerProvider, (previous, players) {
      if (players.hasValue) {
        state = state.copyWith(players: players.requireValue);
      }
    });
    return PlayerPoolState(
      players: ref.read(playersControllerProvider).requireValue,
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setStatusFilter(PlayerStatusFilter filter) {
    state = state.copyWith(statusFilter: filter);
  }

  Future<void> togglePlayer(Player player) =>
      _runReportingErrors(() => _players.togglePlayer(player));

  Future<void> selectAllPlayers() =>
      _runReportingErrors(_players.selectAllPlayers);

  Future<void> _runReportingErrors(Future<void> Function() change) async {
    try {
      await change();
    } catch (error, stackTrace) {
      ref
          .read(notificationServiceProvider)
          .reportError(error, stackTrace, _updateFailedMessage);
    }
  }
}

class PlayerPoolState {
  const PlayerPoolState({
    required this.players,
    this.statusFilter = PlayerStatusFilter.all,
    this.searchQuery = '',
  });

  final List<Player> players;
  final PlayerStatusFilter statusFilter;
  final String searchQuery;

  List<Player> get visiblePlayers => players
      .where((player) => statusFilter.matches(player) && _matchesSearch(player))
      .toList();

  int get playingCount => players.playingCount;

  double get averageRating => players.averageRating;

  int countFor(PlayerStatusFilter filter) =>
      players.where(filter.matches).length;

  bool _matchesSearch(Player player) {
    final query = searchQuery.toLowerCase();
    return player.name.toLowerCase().contains(query) ||
        player.mentality.name.toLowerCase().contains(query);
  }

  PlayerPoolState copyWith({
    List<Player>? players,
    PlayerStatusFilter? statusFilter,
    String? searchQuery,
  }) {
    return PlayerPoolState(
      players: players ?? this.players,
      statusFilter: statusFilter ?? this.statusFilter,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
