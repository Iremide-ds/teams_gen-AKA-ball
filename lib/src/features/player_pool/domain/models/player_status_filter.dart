import 'package:ball/src/shared/models/player.dart';

enum PlayerStatusFilter {
  all('All'),
  playing('Playing'),
  resting('Resting');

  const PlayerStatusFilter(this.label);

  final String label;

  bool matches(Player player) => switch (this) {
    all => true,
    playing => player.playing,
    resting => !player.playing,
  };
}
