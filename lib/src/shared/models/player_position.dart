enum PlayerPosition {
  goalkeeper('Goalkeeper'),
  defender('Defender'),
  midfielder('Midfielder'),
  winger('Winger'),
  striker('Striker');

  const PlayerPosition(this.label);

  final String label;
}
