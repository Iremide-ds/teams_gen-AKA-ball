import 'package:ball/src/core/services/logger.dart';
import 'package:ball/src/core/state/loading_controller.dart';
import 'package:ball/src/shared/data/player_pool_repository.dart';
import 'package:ball/src/shared/data/player_pool_repository_provider.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_details.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final playersControllerProvider =
    AsyncNotifierProvider<PlayersController, List<Player>>(
      PlayersController.new,
      dependencies: [playerPoolRepositoryProvider],
    );

/// The player pool shared by every feature.
class PlayersController extends AsyncNotifier<List<Player>> {
  bool _saving = false;

  PlayerPoolRepository get _repository =>
      ref.read(playerPoolRepositoryProvider);

  List<Player> get _players => state.requireValue;

  @override
  Future<List<Player>> build() async {
    try {
      return await ref.watch(playerPoolRepositoryProvider).loadPlayers();
    } catch (error, stackTrace) {
      AppLogger.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> togglePlayer(Player player) => _save(() async {
    final playing = !player.playing;
    await _repository.setPlaying(player.id, playing);
    _replacePlayer(player.id, (current) => current.withPlaying(playing));
  });

  Future<void> selectAllPlayers() => _save(() async {
    await _repository.selectAll();
    _setPlayers([for (final player in _players) player.withPlaying(true)]);
  });

  Future<void> addPlayer(PlayerDetails details) => _save(() async {
    final player = await _repository.addPlayer(details);
    _setPlayers([..._players, player]);
  });

  Future<void> updatePlayer(int id, PlayerDetails details) => _save(() async {
    await _repository.updatePlayer(id, details);
    _replacePlayer(id, (current) => current.withDetails(details));
  });

  void _setPlayers(List<Player> players) => state = AsyncData(players);

  void _replacePlayer(int id, Player Function(Player) update) => _setPlayers([
    for (final player in _players) player.id == id ? update(player) : player,
  ]);

  /// Runs [change] once players have loaded, behind the loading overlay.
  /// Only one change may run at a time.
  Future<void> _save(Future<void> Function() change) async {
    if (_saving) throw StateError('Another player update is in progress');
    _saving = true;
    try {
      await ref.read(loadingControllerProvider.notifier).track(() async {
        await future;
        await change();
      });
    } finally {
      _saving = false;
    }
  }
}
