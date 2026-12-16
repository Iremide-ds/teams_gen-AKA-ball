import 'package:ball/src/shared/models/match_record.dart';
import 'package:flutter_test/flutter_test.dart';

MatchTeamResult _team(
  String name,
  int score,
  List<int> ids, {
  int rating = 3,
}) => MatchTeamResult(
  name: name,
  score: score,
  players: [
    for (final id in ids)
      MatchParticipant(playerId: id, name: 'Player $id', rating: rating),
  ],
);

MatchRecord _match(List<MatchTeamResult> teams, {int id = 1}) =>
    MatchRecord(id: id, playedAt: DateTime(2026, 12, 1), teams: teams);

void main() {
  test('the higher score wins and the other team loses', () {
    final match = _match([
      _team('A', 1, [1]),
      _team('B', 3, [2]),
    ]);
    expect(match.outcomeFor(0), MatchOutcome.loss);
    expect(match.outcomeFor(1), MatchOutcome.win);
  });

  test('level scores are a draw', () {
    final match = _match([
      _team('A', 2, [1]),
      _team('B', 2, [2]),
    ]);
    expect(match.outcomeFor(0), MatchOutcome.draw);
    expect(match.outcomeFor(1), MatchOutcome.draw);
    expect(
      _match([
        _team('A', 0, [1]),
        _team('B', 0, [2]),
      ]).outcomeFor(1),
      MatchOutcome.draw,
    );
  });

  test('finds the team a player was on', () {
    final match = _match([
      _team('A', 1, [1, 2]),
      _team('B', 0, [3]),
    ]);
    expect(match.teamIndexOf(2), 0);
    expect(match.teamIndexOf(3), 1);
    expect(match.teamIndexOf(4), -1);
    expect(match.includesPlayer(4), isFalse);
  });

  test('average rating uses the ratings copied at the time', () {
    final team = MatchTeamResult(
      name: 'A',
      score: 0,
      players: const [
        MatchParticipant(playerId: 1, name: 'One', rating: 2),
        MatchParticipant(playerId: 2, name: 'Two', rating: 5),
      ],
    );
    expect(team.averageRating, 3.5);
  });

  test('rejects matches that cannot be recorded', () {
    expect(
      () => MatchTeamResult.ensureValidMatch([
        _team('A', 1, [1]),
      ]),
      throwsArgumentError,
    );
    // Only two teams can play each other.
    expect(
      () => MatchTeamResult.ensureValidMatch([
        _team('A', 1, [1]),
        _team('B', 1, [2]),
        _team('C', 0, [3]),
      ]),
      throwsArgumentError,
    );
    expect(
      () => MatchTeamResult.ensureValidMatch([
        _team('A', 1, [1]),
        _team('B', 1, []),
      ]),
      throwsArgumentError,
    );
    expect(
      () => MatchTeamResult.ensureValidMatch([
        _team('A', -1, [1]),
        _team('B', 1, [2]),
      ]),
      throwsArgumentError,
    );
    expect(
      () => MatchTeamResult.ensureValidMatch([
        _team('A', MatchTeamResult.maxScore + 1, [1]),
        _team('B', 1, [2]),
      ]),
      throwsArgumentError,
    );
    expect(
      () => MatchTeamResult.ensureValidMatch([
        _team('A', 1, [1, 2]),
        _team('B', 1, [2]),
      ]),
      throwsArgumentError,
    );
    MatchTeamResult.ensureValidMatch([
      _team('A', 0, [1]),
      _team('B', MatchTeamResult.maxScore, [2]),
    ]);
  });

  test('chronological orders by date, then by when it was recorded', () {
    final late = MatchRecord(
      id: 1,
      playedAt: DateTime(2026, 12, 8),
      teams: const [],
    );
    final early = MatchRecord(
      id: 3,
      playedAt: DateTime(2026, 12, 1),
      teams: const [],
    );
    final sameDay = MatchRecord(
      id: 2,
      playedAt: DateTime(2026, 12, 1),
      teams: const [],
    );
    expect([late, early, sameDay].chronological.map((match) => match.id), [
      2,
      3,
      1,
    ]);
  });
}
