// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $StoredPlayersTable extends StoredPlayers
    with TableInfo<$StoredPlayersTable, StoredPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredPlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mentalityIdMeta = const VerificationMeta(
    'mentalityId',
  );
  @override
  late final GeneratedColumn<String> mentalityId = GeneratedColumn<String>(
    'mentality_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playingMeta = const VerificationMeta(
    'playing',
  );
  @override
  late final GeneratedColumn<bool> playing = GeneratedColumn<bool>(
    'playing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("playing" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _positionsMeta = const VerificationMeta(
    'positions',
  );
  @override
  late final GeneratedColumn<String> positions = GeneratedColumn<String>(
    'positions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    mentalityId,
    rating,
    playing,
    positions,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_players';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredPlayer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('mentality_id')) {
      context.handle(
        _mentalityIdMeta,
        mentalityId.isAcceptableOrUnknown(
          data['mentality_id']!,
          _mentalityIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mentalityIdMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('playing')) {
      context.handle(
        _playingMeta,
        playing.isAcceptableOrUnknown(data['playing']!, _playingMeta),
      );
    }
    if (data.containsKey('positions')) {
      context.handle(
        _positionsMeta,
        positions.isAcceptableOrUnknown(data['positions']!, _positionsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredPlayer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      mentalityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mentality_id'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      playing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}playing'],
      )!,
      positions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}positions'],
      )!,
    );
  }

  @override
  $StoredPlayersTable createAlias(String alias) {
    return $StoredPlayersTable(attachedDatabase, alias);
  }
}

class StoredPlayer extends DataClass implements Insertable<StoredPlayer> {
  final int id;
  final String name;
  final String mentalityId;
  final int rating;
  final bool playing;

  /// JSON list of position names; empty for players saved before positions.
  final String positions;
  const StoredPlayer({
    required this.id,
    required this.name,
    required this.mentalityId,
    required this.rating,
    required this.playing,
    required this.positions,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['mentality_id'] = Variable<String>(mentalityId);
    map['rating'] = Variable<int>(rating);
    map['playing'] = Variable<bool>(playing);
    map['positions'] = Variable<String>(positions);
    return map;
  }

  StoredPlayersCompanion toCompanion(bool nullToAbsent) {
    return StoredPlayersCompanion(
      id: Value(id),
      name: Value(name),
      mentalityId: Value(mentalityId),
      rating: Value(rating),
      playing: Value(playing),
      positions: Value(positions),
    );
  }

  factory StoredPlayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredPlayer(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      mentalityId: serializer.fromJson<String>(json['mentalityId']),
      rating: serializer.fromJson<int>(json['rating']),
      playing: serializer.fromJson<bool>(json['playing']),
      positions: serializer.fromJson<String>(json['positions']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'mentalityId': serializer.toJson<String>(mentalityId),
      'rating': serializer.toJson<int>(rating),
      'playing': serializer.toJson<bool>(playing),
      'positions': serializer.toJson<String>(positions),
    };
  }

  StoredPlayer copyWith({
    int? id,
    String? name,
    String? mentalityId,
    int? rating,
    bool? playing,
    String? positions,
  }) => StoredPlayer(
    id: id ?? this.id,
    name: name ?? this.name,
    mentalityId: mentalityId ?? this.mentalityId,
    rating: rating ?? this.rating,
    playing: playing ?? this.playing,
    positions: positions ?? this.positions,
  );
  StoredPlayer copyWithCompanion(StoredPlayersCompanion data) {
    return StoredPlayer(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      mentalityId: data.mentalityId.present
          ? data.mentalityId.value
          : this.mentalityId,
      rating: data.rating.present ? data.rating.value : this.rating,
      playing: data.playing.present ? data.playing.value : this.playing,
      positions: data.positions.present ? data.positions.value : this.positions,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredPlayer(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('mentalityId: $mentalityId, ')
          ..write('rating: $rating, ')
          ..write('playing: $playing, ')
          ..write('positions: $positions')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, mentalityId, rating, playing, positions);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredPlayer &&
          other.id == this.id &&
          other.name == this.name &&
          other.mentalityId == this.mentalityId &&
          other.rating == this.rating &&
          other.playing == this.playing &&
          other.positions == this.positions);
}

class StoredPlayersCompanion extends UpdateCompanion<StoredPlayer> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> mentalityId;
  final Value<int> rating;
  final Value<bool> playing;
  final Value<String> positions;
  const StoredPlayersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.mentalityId = const Value.absent(),
    this.rating = const Value.absent(),
    this.playing = const Value.absent(),
    this.positions = const Value.absent(),
  });
  StoredPlayersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String mentalityId,
    required int rating,
    this.playing = const Value.absent(),
    this.positions = const Value.absent(),
  }) : name = Value(name),
       mentalityId = Value(mentalityId),
       rating = Value(rating);
  static Insertable<StoredPlayer> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? mentalityId,
    Expression<int>? rating,
    Expression<bool>? playing,
    Expression<String>? positions,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (mentalityId != null) 'mentality_id': mentalityId,
      if (rating != null) 'rating': rating,
      if (playing != null) 'playing': playing,
      if (positions != null) 'positions': positions,
    });
  }

  StoredPlayersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? mentalityId,
    Value<int>? rating,
    Value<bool>? playing,
    Value<String>? positions,
  }) {
    return StoredPlayersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      mentalityId: mentalityId ?? this.mentalityId,
      rating: rating ?? this.rating,
      playing: playing ?? this.playing,
      positions: positions ?? this.positions,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (mentalityId.present) {
      map['mentality_id'] = Variable<String>(mentalityId.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (playing.present) {
      map['playing'] = Variable<bool>(playing.value);
    }
    if (positions.present) {
      map['positions'] = Variable<String>(positions.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredPlayersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('mentalityId: $mentalityId, ')
          ..write('rating: $rating, ')
          ..write('playing: $playing, ')
          ..write('positions: $positions')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StoredPlayersTable storedPlayers = $StoredPlayersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [storedPlayers];
}

typedef $$StoredPlayersTableCreateCompanionBuilder =
    StoredPlayersCompanion Function({
      Value<int> id,
      required String name,
      required String mentalityId,
      required int rating,
      Value<bool> playing,
      Value<String> positions,
    });
typedef $$StoredPlayersTableUpdateCompanionBuilder =
    StoredPlayersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> mentalityId,
      Value<int> rating,
      Value<bool> playing,
      Value<String> positions,
    });

class $$StoredPlayersTableFilterComposer
    extends Composer<_$AppDatabase, $StoredPlayersTable> {
  $$StoredPlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mentalityId => $composableBuilder(
    column: $table.mentalityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get playing => $composableBuilder(
    column: $table.playing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get positions => $composableBuilder(
    column: $table.positions,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredPlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $StoredPlayersTable> {
  $$StoredPlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mentalityId => $composableBuilder(
    column: $table.mentalityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get playing => $composableBuilder(
    column: $table.playing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get positions => $composableBuilder(
    column: $table.positions,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredPlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoredPlayersTable> {
  $$StoredPlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get mentalityId => $composableBuilder(
    column: $table.mentalityId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<bool> get playing =>
      $composableBuilder(column: $table.playing, builder: (column) => column);

  GeneratedColumn<String> get positions =>
      $composableBuilder(column: $table.positions, builder: (column) => column);
}

class $$StoredPlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoredPlayersTable,
          StoredPlayer,
          $$StoredPlayersTableFilterComposer,
          $$StoredPlayersTableOrderingComposer,
          $$StoredPlayersTableAnnotationComposer,
          $$StoredPlayersTableCreateCompanionBuilder,
          $$StoredPlayersTableUpdateCompanionBuilder,
          (
            StoredPlayer,
            BaseReferences<_$AppDatabase, $StoredPlayersTable, StoredPlayer>,
          ),
          StoredPlayer,
          PrefetchHooks Function()
        > {
  $$StoredPlayersTableTableManager(_$AppDatabase db, $StoredPlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredPlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredPlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredPlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> mentalityId = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<bool> playing = const Value.absent(),
                Value<String> positions = const Value.absent(),
              }) => StoredPlayersCompanion(
                id: id,
                name: name,
                mentalityId: mentalityId,
                rating: rating,
                playing: playing,
                positions: positions,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String mentalityId,
                required int rating,
                Value<bool> playing = const Value.absent(),
                Value<String> positions = const Value.absent(),
              }) => StoredPlayersCompanion.insert(
                id: id,
                name: name,
                mentalityId: mentalityId,
                rating: rating,
                playing: playing,
                positions: positions,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoredPlayersTable, StoredPlayer>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StoredPlayersTable,
                    StoredPlayer
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredPlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoredPlayersTable,
      StoredPlayer,
      $$StoredPlayersTableFilterComposer,
      $$StoredPlayersTableOrderingComposer,
      $$StoredPlayersTableAnnotationComposer,
      $$StoredPlayersTableCreateCompanionBuilder,
      $$StoredPlayersTableUpdateCompanionBuilder,
      (
        StoredPlayer,
        BaseReferences<_$AppDatabase, $StoredPlayersTable, StoredPlayer>,
      ),
      StoredPlayer,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StoredPlayersTableTableManager get storedPlayers =>
      $$StoredPlayersTableTableManager(_db, _db.storedPlayers);
}
