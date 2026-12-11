import 'package:ball/src/shared/models/player_mentality.dart';
import 'package:ball/src/shared/models/player_position.dart';

/// The user-editable fields of a player.
class PlayerDetails {
  PlayerDetails({
    required this.name,
    required this.mentality,
    required this.rating,
    required Set<PlayerPosition> positions,
  }) : positions = Set.unmodifiable(positions);

  final String name;
  final PlayerMentality mentality;
  final int rating;
  final Set<PlayerPosition> positions;

  /// Throws an [ArgumentError] unless at least one position is selected.
  void ensureValid() {
    if (positions.isEmpty) {
      throw ArgumentError.value(
        positions,
        'positions',
        'Select at least one position',
      );
    }
  }
}
