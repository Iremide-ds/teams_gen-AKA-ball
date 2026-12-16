import 'package:ball/src/shared/data/mentalities.dart';
import 'package:ball/src/shared/data/player_pool_repository.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_details.dart';
import 'package:ball/src/shared/models/player_mentality.dart';
import 'package:ball/src/shared/models/player_position.dart';

typedef _SamplePlayer = ({
  String name,
  PlayerMentalityId mentality,
  int rating,
  bool playing,
});

/// In-memory sample players; changes are lost when the app restarts.
class SamplePlayerPoolRepository implements PlayerPoolRepository {
  SamplePlayerPoolRepository() : _players = initialPlayers;

  /// The sample players as they are before any changes, with ids from 1.
  static List<Player> get initialPlayers => [
    for (final (index, sample) in _samplePlayers.indexed)
      _toPlayer(index + 1, sample),
  ];

  static const _samplePlayers = <_SamplePlayer>[
    (name: 'Marcus Bell', mentality: .winner, rating: 5, playing: true),
    (name: 'Tariq Mensah', mentality: .workhorse, rating: 4, playing: true),
    (name: 'Lucas Almeida', mentality: .showman, rating: 4, playing: true),
    (
      name: 'Owen Gallagher',
      mentality: .tacticalThinker,
      rating: 4,
      playing: true,
    ),
    (name: 'Kenji Sato', mentality: .silentAssassin, rating: 5, playing: true),
    (name: 'Samir Patel', mentality: .leader, rating: 3, playing: true),
    (name: 'Devon Brooks', mentality: .opportunist, rating: 4, playing: true),
    (name: 'Nico Rossi', mentality: .ballHog, rating: 5, playing: true),
    (
      name: 'Callum Kerr',
      mentality: .tacticalThinker,
      rating: 4,
      playing: true,
    ),
    (name: 'Theo Laurent', mentality: .showman, rating: 3, playing: true),
    (name: 'Arjun Nair', mentality: .silentAssassin, rating: 3, playing: true),
    (name: 'Danilo Costa', mentality: .winner, rating: 3, playing: true),
    (name: 'Taiji Maeda', mentality: .blamer, rating: 4, playing: false),
    (name: 'Kieran Walsh', mentality: .opportunist, rating: 3, playing: false),
    (name: 'Bilal Iqbal', mentality: .fearfulPlayer, rating: 2, playing: false),
    (name: 'Tommy Lee', mentality: .ballHog, rating: 2, playing: false),
  ];

  final List<Player> _players;
  late int _nextId = _players.length + 1;

  /// Gives each sample player one position, cycling through all positions.
  static Player _toPlayer(int id, _SamplePlayer sample) => Player(
    id: id,
    name: sample.name,
    mentality: mentalityById(sample.mentality),
    rating: sample.rating,
    playing: sample.playing,
    positions: {PlayerPosition.values[(id - 1) % PlayerPosition.values.length]},
  );

  @override
  Future<List<Player>> loadPlayers() async => List.of(_players);

  @override
  Future<Player> addPlayer(PlayerDetails details) async {
    details.ensureValid();
    final player = Player.fromDetails(
      id: _nextId++,
      details: details,
      playing: true,
    );
    _players.add(player);
    return player;
  }

  @override
  Future<void> updatePlayer(int id, PlayerDetails details) async {
    details.ensureValid();
    final index = _indexOf(id);
    _players[index] = _players[index].withDetails(details);
  }

  @override
  Future<void> setPlaying(int id, bool playing) async {
    final index = _indexOf(id);
    _players[index] = _players[index].withPlaying(playing);
  }

  @override
  Future<void> selectAll() async {
    for (var index = 0; index < _players.length; index++) {
      _players[index] = _players[index].withPlaying(true);
    }
  }

  int _indexOf(int id) {
    final index = _players.indexWhere((player) => player.id == id);
    if (index < 0) throw StateError('Player $id not found');
    return index;
  }
}
