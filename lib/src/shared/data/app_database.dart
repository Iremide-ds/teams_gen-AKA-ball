import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class StoredPlayers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get mentalityId => text()();
  IntColumn get rating => integer()();
  BoolColumn get playing => boolean().withDefault(const Constant(true))();

  /// JSON list of position names; empty for players saved before positions.
  TextColumn get positions => text().withDefault(const Constant('[]'))();
}

/// A played match; its teams are in [StoredMatchTeams].
class StoredMatches extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get playedAt => dateTime()();
}

/// One team in a [StoredMatches] row; its players are in
/// [StoredMatchPlayers].
class StoredMatchTeams extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchId => integer()();

  /// The team's place in the match, from 0, so teams load in order.
  IntColumn get position => integer()();
  TextColumn get name => text()();
  IntColumn get score => integer()();
}

/// A player on a [StoredMatchTeams] row, with their name and rating copied
/// from when the match was recorded.
class StoredMatchPlayers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get teamId => integer()();
  IntColumn get playerId => integer()();
  TextColumn get name => text()();
  IntColumn get rating => integer()();
}

@DriftDatabase(
  tables: [StoredPlayers, StoredMatches, StoredMatchTeams, StoredMatchPlayers],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: _databaseName,
              // Served from web/; see README "Web" for how to update them.
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  static const _databaseName = 'ball';
  static const _positionsAddedInVersion = 2;
  static const _matchHistoryAddedInVersion = 3;

  @override
  int get schemaVersion => _matchHistoryAddedInVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < _positionsAddedInVersion) {
        await migrator.addColumn(storedPlayers, storedPlayers.positions);
      }
      if (from < _matchHistoryAddedInVersion) {
        await migrator.createTable(storedMatches);
        await migrator.createTable(storedMatchTeams);
        await migrator.createTable(storedMatchPlayers);
      }
    },
  );
}
