import 'package:ball/src/shared/data/match_history_repository.dart';
import 'package:ball/src/shared/data/sample_player_pool_repository.dart';
import 'package:ball/src/shared/models/match_record.dart';

typedef _SampleTeam = ({List<int> playerIds, int score});

typedef _SampleMatch = ({int weeksAgo, _SampleTeam teamA, _SampleTeam teamB});

/// In-memory match history; changes are lost when the app restarts.
///
/// Unless [withSampleMatches] is false, it starts with a few weekly matches
/// between the sample players, so stats have something to show.
class SampleMatchHistoryRepository implements MatchHistoryRepository {
  SampleMatchHistoryRepository({bool withSampleMatches = true, DateTime? now})
    : _matches = withSampleMatches
          ? _buildSampleMatches(now ?? DateTime.now())
          : [];

  static const _daysPerWeek = 7;

  /// Ids refer to [SamplePlayerPoolRepository.initialPlayers].
  static const _sampleMatches = <_SampleMatch>[
    (
      weeksAgo: 4,
      teamA: (playerIds: [1, 2, 3, 4, 5, 6], score: 5),
      teamB: (playerIds: [7, 8, 9, 10, 11, 12], score: 3),
    ),
    (
      weeksAgo: 3,
      teamA: (playerIds: [1, 3, 5, 7, 9, 11], score: 4),
      teamB: (playerIds: [2, 4, 6, 8, 10, 12], score: 4),
    ),
    (
      weeksAgo: 2,
      teamA: (playerIds: [1, 2, 7, 8, 11, 12], score: 6),
      teamB: (playerIds: [3, 4, 5, 6, 9, 10], score: 2),
    ),
    (
      weeksAgo: 1,
      teamA: (playerIds: [1, 4, 5, 8, 9, 13], score: 2),
      teamB: (playerIds: [2, 3, 6, 7, 10, 14], score: 5),
    ),
  ];

  final List<MatchRecord> _matches;
  late int _nextId = _matches.length + 1;

  static List<MatchRecord> _buildSampleMatches(DateTime now) {
    final players = {
      for (final player in SamplePlayerPoolRepository.initialPlayers)
        player.id: player,
    };
    MatchTeamResult team(String name, _SampleTeam sample) => MatchTeamResult(
      name: name,
      score: sample.score,
      players: [for (final id in sample.playerIds) .fromPlayer(players[id]!)],
    );
    return [
      for (final (index, sample) in _sampleMatches.indexed)
        MatchRecord(
          id: index + 1,
          playedAt: now.subtract(
            Duration(days: sample.weeksAgo * _daysPerWeek),
          ),
          teams: [team('Team A', sample.teamA), team('Team B', sample.teamB)],
        ),
    ];
  }

  @override
  Future<List<MatchRecord>> loadMatches() async =>
      [..._matches]..sort(compareNewestFirst);

  @override
  Future<MatchRecord> recordMatch({
    required DateTime playedAt,
    required List<MatchTeamResult> teams,
  }) async {
    MatchTeamResult.ensureValidMatch(teams);
    final match = MatchRecord(id: _nextId++, playedAt: playedAt, teams: teams);
    _matches.add(match);
    return match;
  }

  @override
  Future<void> deleteMatch(int id) async {
    final index = _matches.indexWhere((match) => match.id == id);
    if (index < 0) throw StateError('Match $id not found');
    _matches.removeAt(index);
  }
}
