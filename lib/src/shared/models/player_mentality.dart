enum PlayerMentalityId {
  winner('winner'),
  showman('showman'),
  tacticalThinker('tactical_thinker'),
  ballHog('ball_hog'),
  silentAssassin('silent_assassin'),
  workhorse('workhorse'),
  blamer('blamer'),
  opportunist('opportunist'),
  fearfulPlayer('fearful_player'),
  leader('leader'),
  neutral('neutral');

  const PlayerMentalityId(this.value);

  /// Stable identifier stored in the database.
  final String value;

  static PlayerMentalityId fromValue(String value) =>
      values.firstWhere((id) => id.value == value);
}

class PlayerMentality {
  const PlayerMentality({
    required this.id,
    required this.name,
    required this.description,
    required this.behaviours,
    required this.strengths,
    required this.weaknesses,
  });

  final PlayerMentalityId id;
  final String name;
  final String description;
  final List<String> behaviours;
  final List<String> strengths;
  final List<String> weaknesses;
}
