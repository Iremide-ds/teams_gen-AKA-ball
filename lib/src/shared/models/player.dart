import 'package:ball/src/shared/models/player_details.dart';
import 'package:ball/src/shared/models/player_mentality.dart';
import 'package:ball/src/shared/models/player_position.dart';

class Player {
  Player({
    required this.id,
    required this.name,
    required this.mentality,
    required this.rating,
    required this.playing,
    required Set<PlayerPosition> positions,
  }) : positions = Set.unmodifiable(positions);

  Player.fromDetails({
    required int id,
    required PlayerDetails details,
    required bool playing,
  }) : this(
         id: id,
         name: details.name,
         mentality: details.mentality,
         rating: details.rating,
         playing: playing,
         positions: details.positions,
       );

  final int id;
  final String name;
  final PlayerMentality mentality;
  final int rating;
  final bool playing;
  final Set<PlayerPosition> positions;

  Player withDetails(PlayerDetails details) =>
      Player.fromDetails(id: id, details: details, playing: playing);

  Player withPlaying(bool playing) => Player(
    id: id,
    name: name,
    mentality: mentality,
    rating: rating,
    playing: playing,
    positions: positions,
  );
}

extension PlayerIterableX on Iterable<Player> {
  Iterable<Player> get playing => where((player) => player.playing);

  int get playingCount => playing.length;

  double get averageRating {
    if (isEmpty) return 0;
    final total = fold<int>(0, (sum, player) => sum + player.rating);
    return total / length;
  }
}
