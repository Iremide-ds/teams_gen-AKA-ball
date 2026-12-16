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

class $StoredMatchesTable extends StoredMatches
    with TableInfo<$StoredMatchesTable, StoredMatche> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredMatchesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _playedAtMeta = const VerificationMeta(
    'playedAt',
  );
  @override
  late final GeneratedColumn<DateTime> playedAt = GeneratedColumn<DateTime>(
    'played_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, playedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_matches';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredMatche> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('played_at')) {
      context.handle(
        _playedAtMeta,
        playedAt.isAcceptableOrUnknown(data['played_at']!, _playedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_playedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredMatche map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredMatche(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      playedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}played_at'],
      )!,
    );
  }

  @override
  $StoredMatchesTable createAlias(String alias) {
    return $StoredMatchesTable(attachedDatabase, alias);
  }
}

class StoredMatche extends DataClass implements Insertable<StoredMatche> {
  final int id;
  final DateTime playedAt;
  const StoredMatche({required this.id, required this.playedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['played_at'] = Variable<DateTime>(playedAt);
    return map;
  }

  StoredMatchesCompanion toCompanion(bool nullToAbsent) {
    return StoredMatchesCompanion(id: Value(id), playedAt: Value(playedAt));
  }

  factory StoredMatche.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredMatche(
      id: serializer.fromJson<int>(json['id']),
      playedAt: serializer.fromJson<DateTime>(json['playedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'playedAt': serializer.toJson<DateTime>(playedAt),
    };
  }

  StoredMatche copyWith({int? id, DateTime? playedAt}) =>
      StoredMatche(id: id ?? this.id, playedAt: playedAt ?? this.playedAt);
  StoredMatche copyWithCompanion(StoredMatchesCompanion data) {
    return StoredMatche(
      id: data.id.present ? data.id.value : this.id,
      playedAt: data.playedAt.present ? data.playedAt.value : this.playedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredMatche(')
          ..write('id: $id, ')
          ..write('playedAt: $playedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, playedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredMatche &&
          other.id == this.id &&
          other.playedAt == this.playedAt);
}

class StoredMatchesCompanion extends UpdateCompanion<StoredMatche> {
  final Value<int> id;
  final Value<DateTime> playedAt;
  const StoredMatchesCompanion({
    this.id = const Value.absent(),
    this.playedAt = const Value.absent(),
  });
  StoredMatchesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime playedAt,
  }) : playedAt = Value(playedAt);
  static Insertable<StoredMatche> custom({
    Expression<int>? id,
    Expression<DateTime>? playedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playedAt != null) 'played_at': playedAt,
    });
  }

  StoredMatchesCompanion copyWith({Value<int>? id, Value<DateTime>? playedAt}) {
    return StoredMatchesCompanion(
      id: id ?? this.id,
      playedAt: playedAt ?? this.playedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (playedAt.present) {
      map['played_at'] = Variable<DateTime>(playedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredMatchesCompanion(')
          ..write('id: $id, ')
          ..write('playedAt: $playedAt')
          ..write(')'))
        .toString();
  }
}

class $StoredMatchTeamsTable extends StoredMatchTeams
    with TableInfo<$StoredMatchTeamsTable, StoredMatchTeam> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredMatchTeamsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, matchId, position, name, score];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_match_teams';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredMatchTeam> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredMatchTeam map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredMatchTeam(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
    );
  }

  @override
  $StoredMatchTeamsTable createAlias(String alias) {
    return $StoredMatchTeamsTable(attachedDatabase, alias);
  }
}

class StoredMatchTeam extends DataClass implements Insertable<StoredMatchTeam> {
  final int id;
  final int matchId;

  /// The team's place in the match, from 0, so teams load in order.
  final int position;
  final String name;
  final int score;
  const StoredMatchTeam({
    required this.id,
    required this.matchId,
    required this.position,
    required this.name,
    required this.score,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['match_id'] = Variable<int>(matchId);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    map['score'] = Variable<int>(score);
    return map;
  }

  StoredMatchTeamsCompanion toCompanion(bool nullToAbsent) {
    return StoredMatchTeamsCompanion(
      id: Value(id),
      matchId: Value(matchId),
      position: Value(position),
      name: Value(name),
      score: Value(score),
    );
  }

  factory StoredMatchTeam.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredMatchTeam(
      id: serializer.fromJson<int>(json['id']),
      matchId: serializer.fromJson<int>(json['matchId']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      score: serializer.fromJson<int>(json['score']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'matchId': serializer.toJson<int>(matchId),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'score': serializer.toJson<int>(score),
    };
  }

  StoredMatchTeam copyWith({
    int? id,
    int? matchId,
    int? position,
    String? name,
    int? score,
  }) => StoredMatchTeam(
    id: id ?? this.id,
    matchId: matchId ?? this.matchId,
    position: position ?? this.position,
    name: name ?? this.name,
    score: score ?? this.score,
  );
  StoredMatchTeam copyWithCompanion(StoredMatchTeamsCompanion data) {
    return StoredMatchTeam(
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      score: data.score.present ? data.score.value : this.score,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredMatchTeam(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('score: $score')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, matchId, position, name, score);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredMatchTeam &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.position == this.position &&
          other.name == this.name &&
          other.score == this.score);
}

class StoredMatchTeamsCompanion extends UpdateCompanion<StoredMatchTeam> {
  final Value<int> id;
  final Value<int> matchId;
  final Value<int> position;
  final Value<String> name;
  final Value<int> score;
  const StoredMatchTeamsCompanion({
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.score = const Value.absent(),
  });
  StoredMatchTeamsCompanion.insert({
    this.id = const Value.absent(),
    required int matchId,
    required int position,
    required String name,
    required int score,
  }) : matchId = Value(matchId),
       position = Value(position),
       name = Value(name),
       score = Value(score);
  static Insertable<StoredMatchTeam> custom({
    Expression<int>? id,
    Expression<int>? matchId,
    Expression<int>? position,
    Expression<String>? name,
    Expression<int>? score,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (score != null) 'score': score,
    });
  }

  StoredMatchTeamsCompanion copyWith({
    Value<int>? id,
    Value<int>? matchId,
    Value<int>? position,
    Value<String>? name,
    Value<int>? score,
  }) {
    return StoredMatchTeamsCompanion(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      position: position ?? this.position,
      name: name ?? this.name,
      score: score ?? this.score,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredMatchTeamsCompanion(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('score: $score')
          ..write(')'))
        .toString();
  }
}

class $StoredMatchPlayersTable extends StoredMatchPlayers
    with TableInfo<$StoredMatchPlayersTable, StoredMatchPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredMatchPlayersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _teamIdMeta = const VerificationMeta('teamId');
  @override
  late final GeneratedColumn<int> teamId = GeneratedColumn<int>(
    'team_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, teamId, playerId, name, rating];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_match_players';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredMatchPlayer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('team_id')) {
      context.handle(
        _teamIdMeta,
        teamId.isAcceptableOrUnknown(data['team_id']!, _teamIdMeta),
      );
    } else if (isInserting) {
      context.missing(_teamIdMeta);
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredMatchPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredMatchPlayer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      teamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}team_id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
    );
  }

  @override
  $StoredMatchPlayersTable createAlias(String alias) {
    return $StoredMatchPlayersTable(attachedDatabase, alias);
  }
}

class StoredMatchPlayer extends DataClass
    implements Insertable<StoredMatchPlayer> {
  final int id;
  final int teamId;
  final int playerId;
  final String name;
  final int rating;
  const StoredMatchPlayer({
    required this.id,
    required this.teamId,
    required this.playerId,
    required this.name,
    required this.rating,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['team_id'] = Variable<int>(teamId);
    map['player_id'] = Variable<int>(playerId);
    map['name'] = Variable<String>(name);
    map['rating'] = Variable<int>(rating);
    return map;
  }

  StoredMatchPlayersCompanion toCompanion(bool nullToAbsent) {
    return StoredMatchPlayersCompanion(
      id: Value(id),
      teamId: Value(teamId),
      playerId: Value(playerId),
      name: Value(name),
      rating: Value(rating),
    );
  }

  factory StoredMatchPlayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredMatchPlayer(
      id: serializer.fromJson<int>(json['id']),
      teamId: serializer.fromJson<int>(json['teamId']),
      playerId: serializer.fromJson<int>(json['playerId']),
      name: serializer.fromJson<String>(json['name']),
      rating: serializer.fromJson<int>(json['rating']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'teamId': serializer.toJson<int>(teamId),
      'playerId': serializer.toJson<int>(playerId),
      'name': serializer.toJson<String>(name),
      'rating': serializer.toJson<int>(rating),
    };
  }

  StoredMatchPlayer copyWith({
    int? id,
    int? teamId,
    int? playerId,
    String? name,
    int? rating,
  }) => StoredMatchPlayer(
    id: id ?? this.id,
    teamId: teamId ?? this.teamId,
    playerId: playerId ?? this.playerId,
    name: name ?? this.name,
    rating: rating ?? this.rating,
  );
  StoredMatchPlayer copyWithCompanion(StoredMatchPlayersCompanion data) {
    return StoredMatchPlayer(
      id: data.id.present ? data.id.value : this.id,
      teamId: data.teamId.present ? data.teamId.value : this.teamId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      name: data.name.present ? data.name.value : this.name,
      rating: data.rating.present ? data.rating.value : this.rating,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredMatchPlayer(')
          ..write('id: $id, ')
          ..write('teamId: $teamId, ')
          ..write('playerId: $playerId, ')
          ..write('name: $name, ')
          ..write('rating: $rating')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, teamId, playerId, name, rating);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredMatchPlayer &&
          other.id == this.id &&
          other.teamId == this.teamId &&
          other.playerId == this.playerId &&
          other.name == this.name &&
          other.rating == this.rating);
}

class StoredMatchPlayersCompanion extends UpdateCompanion<StoredMatchPlayer> {
  final Value<int> id;
  final Value<int> teamId;
  final Value<int> playerId;
  final Value<String> name;
  final Value<int> rating;
  const StoredMatchPlayersCompanion({
    this.id = const Value.absent(),
    this.teamId = const Value.absent(),
    this.playerId = const Value.absent(),
    this.name = const Value.absent(),
    this.rating = const Value.absent(),
  });
  StoredMatchPlayersCompanion.insert({
    this.id = const Value.absent(),
    required int teamId,
    required int playerId,
    required String name,
    required int rating,
  }) : teamId = Value(teamId),
       playerId = Value(playerId),
       name = Value(name),
       rating = Value(rating);
  static Insertable<StoredMatchPlayer> custom({
    Expression<int>? id,
    Expression<int>? teamId,
    Expression<int>? playerId,
    Expression<String>? name,
    Expression<int>? rating,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (teamId != null) 'team_id': teamId,
      if (playerId != null) 'player_id': playerId,
      if (name != null) 'name': name,
      if (rating != null) 'rating': rating,
    });
  }

  StoredMatchPlayersCompanion copyWith({
    Value<int>? id,
    Value<int>? teamId,
    Value<int>? playerId,
    Value<String>? name,
    Value<int>? rating,
  }) {
    return StoredMatchPlayersCompanion(
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      playerId: playerId ?? this.playerId,
      name: name ?? this.name,
      rating: rating ?? this.rating,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (teamId.present) {
      map['team_id'] = Variable<int>(teamId.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredMatchPlayersCompanion(')
          ..write('id: $id, ')
          ..write('teamId: $teamId, ')
          ..write('playerId: $playerId, ')
          ..write('name: $name, ')
          ..write('rating: $rating')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StoredPlayersTable storedPlayers = $StoredPlayersTable(this);
  late final $StoredMatchesTable storedMatches = $StoredMatchesTable(this);
  late final $StoredMatchTeamsTable storedMatchTeams = $StoredMatchTeamsTable(
    this,
  );
  late final $StoredMatchPlayersTable storedMatchPlayers =
      $StoredMatchPlayersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    storedPlayers,
    storedMatches,
    storedMatchTeams,
    storedMatchPlayers,
  ];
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
typedef $$StoredMatchesTableCreateCompanionBuilder =
    StoredMatchesCompanion Function({
      Value<int> id,
      required DateTime playedAt,
    });
typedef $$StoredMatchesTableUpdateCompanionBuilder =
    StoredMatchesCompanion Function({Value<int> id, Value<DateTime> playedAt});

class $$StoredMatchesTableFilterComposer
    extends Composer<_$AppDatabase, $StoredMatchesTable> {
  $$StoredMatchesTableFilterComposer({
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

  ColumnFilters<DateTime> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredMatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $StoredMatchesTable> {
  $$StoredMatchesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredMatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoredMatchesTable> {
  $$StoredMatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get playedAt =>
      $composableBuilder(column: $table.playedAt, builder: (column) => column);
}

class $$StoredMatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoredMatchesTable,
          StoredMatche,
          $$StoredMatchesTableFilterComposer,
          $$StoredMatchesTableOrderingComposer,
          $$StoredMatchesTableAnnotationComposer,
          $$StoredMatchesTableCreateCompanionBuilder,
          $$StoredMatchesTableUpdateCompanionBuilder,
          (
            StoredMatche,
            BaseReferences<_$AppDatabase, $StoredMatchesTable, StoredMatche>,
          ),
          StoredMatche,
          PrefetchHooks Function()
        > {
  $$StoredMatchesTableTableManager(_$AppDatabase db, $StoredMatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredMatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredMatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredMatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> playedAt = const Value.absent(),
          }) => StoredMatchesCompanion(id: id, playedAt: playedAt),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime playedAt,
          }) => StoredMatchesCompanion.insert(id: id, playedAt: playedAt),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoredMatchesTable, StoredMatche>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StoredMatchesTable,
                    StoredMatche
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredMatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoredMatchesTable,
      StoredMatche,
      $$StoredMatchesTableFilterComposer,
      $$StoredMatchesTableOrderingComposer,
      $$StoredMatchesTableAnnotationComposer,
      $$StoredMatchesTableCreateCompanionBuilder,
      $$StoredMatchesTableUpdateCompanionBuilder,
      (
        StoredMatche,
        BaseReferences<_$AppDatabase, $StoredMatchesTable, StoredMatche>,
      ),
      StoredMatche,
      PrefetchHooks Function()
    >;
typedef $$StoredMatchTeamsTableCreateCompanionBuilder =
    StoredMatchTeamsCompanion Function({
      Value<int> id,
      required int matchId,
      required int position,
      required String name,
      required int score,
    });
typedef $$StoredMatchTeamsTableUpdateCompanionBuilder =
    StoredMatchTeamsCompanion Function({
      Value<int> id,
      Value<int> matchId,
      Value<int> position,
      Value<String> name,
      Value<int> score,
    });

class $$StoredMatchTeamsTableFilterComposer
    extends Composer<_$AppDatabase, $StoredMatchTeamsTable> {
  $$StoredMatchTeamsTableFilterComposer({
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

  ColumnFilters<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredMatchTeamsTableOrderingComposer
    extends Composer<_$AppDatabase, $StoredMatchTeamsTable> {
  $$StoredMatchTeamsTableOrderingComposer({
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

  ColumnOrderings<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredMatchTeamsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoredMatchTeamsTable> {
  $$StoredMatchTeamsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get matchId =>
      $composableBuilder(column: $table.matchId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);
}

class $$StoredMatchTeamsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoredMatchTeamsTable,
          StoredMatchTeam,
          $$StoredMatchTeamsTableFilterComposer,
          $$StoredMatchTeamsTableOrderingComposer,
          $$StoredMatchTeamsTableAnnotationComposer,
          $$StoredMatchTeamsTableCreateCompanionBuilder,
          $$StoredMatchTeamsTableUpdateCompanionBuilder,
          (
            StoredMatchTeam,
            BaseReferences<
              _$AppDatabase,
              $StoredMatchTeamsTable,
              StoredMatchTeam
            >,
          ),
          StoredMatchTeam,
          PrefetchHooks Function()
        > {
  $$StoredMatchTeamsTableTableManager(
    _$AppDatabase db,
    $StoredMatchTeamsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredMatchTeamsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredMatchTeamsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredMatchTeamsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> matchId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> score = const Value.absent(),
              }) => StoredMatchTeamsCompanion(
                id: id,
                matchId: matchId,
                position: position,
                name: name,
                score: score,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int matchId,
                required int position,
                required String name,
                required int score,
              }) => StoredMatchTeamsCompanion.insert(
                id: id,
                matchId: matchId,
                position: position,
                name: name,
                score: score,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoredMatchTeamsTable, StoredMatchTeam>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StoredMatchTeamsTable,
                    StoredMatchTeam
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredMatchTeamsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoredMatchTeamsTable,
      StoredMatchTeam,
      $$StoredMatchTeamsTableFilterComposer,
      $$StoredMatchTeamsTableOrderingComposer,
      $$StoredMatchTeamsTableAnnotationComposer,
      $$StoredMatchTeamsTableCreateCompanionBuilder,
      $$StoredMatchTeamsTableUpdateCompanionBuilder,
      (
        StoredMatchTeam,
        BaseReferences<_$AppDatabase, $StoredMatchTeamsTable, StoredMatchTeam>,
      ),
      StoredMatchTeam,
      PrefetchHooks Function()
    >;
typedef $$StoredMatchPlayersTableCreateCompanionBuilder =
    StoredMatchPlayersCompanion Function({
      Value<int> id,
      required int teamId,
      required int playerId,
      required String name,
      required int rating,
    });
typedef $$StoredMatchPlayersTableUpdateCompanionBuilder =
    StoredMatchPlayersCompanion Function({
      Value<int> id,
      Value<int> teamId,
      Value<int> playerId,
      Value<String> name,
      Value<int> rating,
    });

class $$StoredMatchPlayersTableFilterComposer
    extends Composer<_$AppDatabase, $StoredMatchPlayersTable> {
  $$StoredMatchPlayersTableFilterComposer({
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

  ColumnFilters<int> get teamId => $composableBuilder(
    column: $table.teamId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playerId => $composableBuilder(
    column: $table.playerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredMatchPlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $StoredMatchPlayersTable> {
  $$StoredMatchPlayersTableOrderingComposer({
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

  ColumnOrderings<int> get teamId => $composableBuilder(
    column: $table.teamId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playerId => $composableBuilder(
    column: $table.playerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredMatchPlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoredMatchPlayersTable> {
  $$StoredMatchPlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get teamId =>
      $composableBuilder(column: $table.teamId, builder: (column) => column);

  GeneratedColumn<int> get playerId =>
      $composableBuilder(column: $table.playerId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);
}

class $$StoredMatchPlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoredMatchPlayersTable,
          StoredMatchPlayer,
          $$StoredMatchPlayersTableFilterComposer,
          $$StoredMatchPlayersTableOrderingComposer,
          $$StoredMatchPlayersTableAnnotationComposer,
          $$StoredMatchPlayersTableCreateCompanionBuilder,
          $$StoredMatchPlayersTableUpdateCompanionBuilder,
          (
            StoredMatchPlayer,
            BaseReferences<
              _$AppDatabase,
              $StoredMatchPlayersTable,
              StoredMatchPlayer
            >,
          ),
          StoredMatchPlayer,
          PrefetchHooks Function()
        > {
  $$StoredMatchPlayersTableTableManager(
    _$AppDatabase db,
    $StoredMatchPlayersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredMatchPlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredMatchPlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredMatchPlayersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> teamId = const Value.absent(),
                Value<int> playerId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rating = const Value.absent(),
              }) => StoredMatchPlayersCompanion(
                id: id,
                teamId: teamId,
                playerId: playerId,
                name: name,
                rating: rating,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int teamId,
                required int playerId,
                required String name,
                required int rating,
              }) => StoredMatchPlayersCompanion.insert(
                id: id,
                teamId: teamId,
                playerId: playerId,
                name: name,
                rating: rating,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoredMatchPlayersTable, StoredMatchPlayer>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $StoredMatchPlayersTable,
                    StoredMatchPlayer
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredMatchPlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoredMatchPlayersTable,
      StoredMatchPlayer,
      $$StoredMatchPlayersTableFilterComposer,
      $$StoredMatchPlayersTableOrderingComposer,
      $$StoredMatchPlayersTableAnnotationComposer,
      $$StoredMatchPlayersTableCreateCompanionBuilder,
      $$StoredMatchPlayersTableUpdateCompanionBuilder,
      (
        StoredMatchPlayer,
        BaseReferences<
          _$AppDatabase,
          $StoredMatchPlayersTable,
          StoredMatchPlayer
        >,
      ),
      StoredMatchPlayer,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StoredPlayersTableTableManager get storedPlayers =>
      $$StoredPlayersTableTableManager(_db, _db.storedPlayers);
  $$StoredMatchesTableTableManager get storedMatches =>
      $$StoredMatchesTableTableManager(_db, _db.storedMatches);
  $$StoredMatchTeamsTableTableManager get storedMatchTeams =>
      $$StoredMatchTeamsTableTableManager(_db, _db.storedMatchTeams);
  $$StoredMatchPlayersTableTableManager get storedMatchPlayers =>
      $$StoredMatchPlayersTableTableManager(_db, _db.storedMatchPlayers);
}
