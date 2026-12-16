import 'package:ball/src/shared/data/app_database.dart';
import 'package:ball/src/shared/data/match_history_repository.dart';
import 'package:ball/src/shared/models/match_record.dart';
import 'package:drift/drift.dart';

/// Stores match results in the on-device Drift database.
class LiveMatchHistoryRepository implements MatchHistoryRepository {
  const LiveMatchHistoryRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<MatchRecord>> loadMatches() async {
    final matches = await _database.select(_database.storedMatches).get();
    final teams = await (_database.select(
      _database.storedMatchTeams,
    )..orderBy([(team) => OrderingTerm.asc(team.position)])).get();
    final players = await (_database.select(
      _database.storedMatchPlayers,
    )..orderBy([(player) => OrderingTerm.asc(player.id)])).get();

    final playersByTeam = <int, List<MatchParticipant>>{};
    for (final row in players) {
      playersByTeam
          .putIfAbsent(row.teamId, () => [])
          .add(
            MatchParticipant(
              playerId: row.playerId,
              name: row.name,
              rating: row.rating,
            ),
          );
    }
    final teamsByMatch = <int, List<MatchTeamResult>>{};
    for (final row in teams) {
      teamsByMatch
          .putIfAbsent(row.matchId, () => [])
          .add(
            MatchTeamResult(
              name: row.name,
              score: row.score,
              players: playersByTeam[row.id] ?? const [],
            ),
          );
    }
    return [
      for (final row in matches)
        MatchRecord(
          id: row.id,
          playedAt: row.playedAt,
          teams: teamsByMatch[row.id] ?? const [],
        ),
    ]..sort(compareNewestFirst);
  }

  @override
  Future<MatchRecord> recordMatch({
    required DateTime playedAt,
    required List<MatchTeamResult> teams,
  }) async {
    MatchTeamResult.ensureValidMatch(teams);
    final matchId = await _database.transaction(() async {
      final matchId = await _database
          .into(_database.storedMatches)
          .insert(StoredMatchesCompanion.insert(playedAt: playedAt));
      for (final (position, team) in teams.indexed) {
        final teamId = await _database
            .into(_database.storedMatchTeams)
            .insert(
              StoredMatchTeamsCompanion.insert(
                matchId: matchId,
                position: position,
                name: team.name,
                score: team.score,
              ),
            );
        await _database.batch(
          (batch) => batch.insertAll(_database.storedMatchPlayers, [
            for (final player in team.players)
              StoredMatchPlayersCompanion.insert(
                teamId: teamId,
                playerId: player.playerId,
                name: player.name,
                rating: player.rating,
              ),
          ]),
        );
      }
      return matchId;
    });
    return MatchRecord(id: matchId, playedAt: playedAt, teams: teams);
  }

  @override
  Future<void> deleteMatch(int id) => _database.transaction(() async {
    final teamIds =
        await (_database.selectOnly(_database.storedMatchTeams)
              ..addColumns([_database.storedMatchTeams.id])
              ..where(_database.storedMatchTeams.matchId.equals(id)))
            .map((row) => row.read(_database.storedMatchTeams.id)!)
            .get();
    final deleted = await (_database.delete(
      _database.storedMatches,
    )..where((match) => match.id.equals(id))).go();
    if (deleted != 1) throw StateError('Match $id not found');
    await (_database.delete(
      _database.storedMatchPlayers,
    )..where((player) => player.teamId.isIn(teamIds))).go();
    await (_database.delete(
      _database.storedMatchTeams,
    )..where((team) => team.matchId.equals(id))).go();
  });
}
