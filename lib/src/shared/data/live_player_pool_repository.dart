import 'dart:convert';

import 'package:ball/src/shared/data/app_database.dart';
import 'package:ball/src/shared/data/mentalities.dart';
import 'package:ball/src/shared/data/player_pool_repository.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_details.dart';
import 'package:ball/src/shared/models/player_mentality.dart';
import 'package:ball/src/shared/models/player_position.dart';
import 'package:drift/drift.dart';

/// Stores players in the on-device Drift database.
class LivePlayerPoolRepository implements PlayerPoolRepository {
  const LivePlayerPoolRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<Player>> loadPlayers() async {
    final rows = await _database.select(_database.storedPlayers).get();
    return rows.map(_toPlayer).toList();
  }

  @override
  Future<Player> addPlayer(PlayerDetails details) async {
    details.ensureValid();
    final id = await _database
        .into(_database.storedPlayers)
        .insert(
          StoredPlayersCompanion.insert(
            name: details.name,
            mentalityId: details.mentality.id.value,
            rating: details.rating,
            positions: Value(_encodePositions(details.positions)),
          ),
        );
    return Player.fromDetails(id: id, details: details, playing: true);
  }

  @override
  Future<void> updatePlayer(int id, PlayerDetails details) async {
    details.ensureValid();
    await _updateById(
      id,
      StoredPlayersCompanion(
        name: Value(details.name),
        mentalityId: Value(details.mentality.id.value),
        rating: Value(details.rating),
        positions: Value(_encodePositions(details.positions)),
      ),
    );
  }

  @override
  Future<void> setPlaying(int id, bool playing) =>
      _updateById(id, StoredPlayersCompanion(playing: Value(playing)));

  @override
  Future<void> selectAll() async {
    await _database
        .update(_database.storedPlayers)
        .write(const StoredPlayersCompanion(playing: Value(true)));
  }

  Future<void> _updateById(int id, StoredPlayersCompanion changes) async {
    final updatedRows = await (_database.update(
      _database.storedPlayers,
    )..where((player) => player.id.equals(id))).write(changes);
    if (updatedRows != 1) throw StateError('Player $id not found');
  }

  static Player _toPlayer(StoredPlayer row) => Player(
    id: row.id,
    name: row.name,
    mentality: mentalityById(PlayerMentalityId.fromValue(row.mentalityId)),
    rating: row.rating,
    playing: row.playing,
    positions: _decodePositions(row.positions),
  );

  static String _encodePositions(Set<PlayerPosition> positions) =>
      jsonEncode([for (final position in positions) position.name]);

  static Set<PlayerPosition> _decodePositions(String json) => {
    for (final name in jsonDecode(json) as List<dynamic>)
      PlayerPosition.values.byName(name as String),
  };
}
