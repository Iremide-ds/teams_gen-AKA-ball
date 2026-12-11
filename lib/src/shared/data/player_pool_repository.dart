import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_details.dart';

abstract interface class PlayerPoolRepository {
  Future<List<Player>> loadPlayers();

  /// Saves a new playing player. Throws an [ArgumentError] if [details] is
  /// invalid.
  Future<Player> addPlayer(PlayerDetails details);

  /// Throws an [ArgumentError] if [details] is invalid, or a [StateError] if
  /// no player has [id].
  Future<void> updatePlayer(int id, PlayerDetails details);

  /// Throws a [StateError] if no player has [id].
  Future<void> setPlaying(int id, bool playing);

  Future<void> selectAll();
}
