import 'package:ball/src/features/match_history/domain/use_cases/suggest_player_ratings.dart';
import 'package:ball/src/shared/data/mentalities.dart';
import 'package:ball/src/shared/models/match_record.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_position.dart';
import 'package:flutter_test/flutter_test.dart';

Player _player(int id, int rating) => Player(
  id: id,
  name: 'Player $id',
  mentality: mentalities.first,
  rating: rating,
  playing: true,
  positions: {PlayerPosition.midfielder},
);

/// Player 1 (rated [heroRating] at the time) and a teammate against two
/// opponents, all rated [rating] at the time unless overridden.
MatchRecord _match(
  int id, {
  required int heroScore,
  required int opponentScore,
  int rating = 3,
  int? heroRating,
  int opponentRating = 3,
}) {
  MatchParticipant participant(int playerId, int rating) =>
      MatchParticipant(playerId: playerId, name: 'P$playerId', rating: rating);
  return MatchRecord(
    id: id,
    playedAt: DateTime(2026, 12, id),
    teams: [
      MatchTeamResult(
        name: 'A',
        score: heroScore,
        players: [participant(1, heroRating ?? rating), participant(2, rating)],
      ),
      MatchTeamResult(
        name: 'B',
        score: opponentScore,
        players: [
          participant(3, opponentRating),
          participant(4, opponentRating),
        ],
      ),
    ],
  );
}

void main() {
  const suggest = SuggestPlayerRatings();
  final players = [_player(1, 3), _player(2, 3), _player(3, 3), _player(4, 3)];

  List<MatchRecord> repeated(int count, {required bool heroWins}) => [
    for (var id = 1; id <= count; id++)
      _match(id, heroScore: heroWins ? 2 : 0, opponentScore: heroWins ? 0 : 2),
  ];

  test('five wins between even teams suggest a one-point rise', () {
    final suggestions = suggest.execute(
      matches: repeated(5, heroWins: true),
      players: players,
    );
    expect(suggestions[1]!.form, closeTo(0.5, 1e-9));
    expect(suggestions[1]!.suggestedRating, 4);
    expect(suggestions[1]!.suggestsChange, isTrue);
    expect(suggestions[1]!.matchesConsidered, 5);
    // Their opponents lost all five, and fall just as far.
    expect(suggestions[3]!.suggestedRating, 2);
  });

  test('four wins are not yet enough to change a rating', () {
    final suggestions = suggest.execute(
      matches: repeated(4, heroWins: true),
      players: players,
    );
    expect(suggestions[1]!.suggestsChange, isFalse);
  });

  test('draws between even teams change nothing', () {
    final suggestions = suggest.execute(
      matches: [
        for (var id = 1; id <= 6; id++)
          _match(id, heroScore: 1, opponentScore: 1),
      ],
      players: players,
    );
    expect(suggestions[1]!.form, closeTo(0, 1e-9));
    expect(suggestions[1]!.suggestsChange, isFalse);
  });

  test('beating a stronger team earns more than beating a weaker one', () {
    final upset = suggest.execute(
      matches: [
        for (var id = 1; id <= 3; id++)
          _match(id, heroScore: 1, opponentScore: 0, opponentRating: 5),
      ],
      players: [...players.take(2), _player(3, 5), _player(4, 5)],
    );
    final expected = suggest.execute(
      matches: [
        for (var id = 1; id <= 3; id++)
          _match(id, heroScore: 1, opponentScore: 0, opponentRating: 1),
      ],
      players: [...players.take(2), _player(3, 1), _player(4, 1)],
    );
    expect(upset[1]!.form, greaterThan(expected[1]!.form));
    expect(expected[1]!.form, greaterThan(0));
  });

  test('needs a minimum number of matches', () {
    final suggestions = suggest.execute(
      matches: repeated(
        SuggestPlayerRatings.defaultMinMatches - 1,
        heroWins: true,
      ),
      players: players,
    );
    expect(suggestions, isEmpty);
  });

  test('only counts matches played at the current rating', () {
    // Five wins at rating 3, after which the player was raised to 4.
    final suggestions = suggest.execute(
      matches: [
        ...repeated(5, heroWins: true),
        for (var id = 6; id <= 8; id++)
          _match(id, heroScore: 1, opponentScore: 1, heroRating: 4),
      ],
      players: [_player(1, 4), ...players.skip(1)],
    );
    expect(suggestions[1]!.matchesConsidered, 3);
    expect(suggestions[1]!.suggestedRating, 4);
  });

  test('stays within the rating scale', () {
    final suggestions = suggest.execute(
      matches: [
        for (var id = 1; id <= 20; id++)
          _match(id, heroScore: 5, opponentScore: 0, rating: 5),
      ],
      players: [_player(1, 5), _player(2, 5), _player(3, 3), _player(4, 3)],
    );
    expect(suggestions[1]!.suggestedRating, 5);
    expect(suggestions[1]!.suggestsChange, isFalse);
  });

  test('ignores players who are not in the pool', () {
    final suggestions = suggest.execute(
      matches: repeated(5, heroWins: true),
      players: [players.first],
    );
    expect(suggestions.keys, [1]);
  });
}
