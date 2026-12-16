import 'package:ball/src/shared/models/match_record.dart';

/// Stores the results of played matches.
abstract interface class MatchHistoryRepository {
  /// All recorded matches, newest first.
  Future<List<MatchRecord>> loadMatches();

  /// Saves a played match. Throws an [ArgumentError] if [teams] is not a valid
  /// match; see [MatchTeamResult.ensureValidMatch].
  Future<MatchRecord> recordMatch({
    required DateTime playedAt,
    required List<MatchTeamResult> teams,
  });

  /// Throws a [StateError] if no match has [id].
  Future<void> deleteMatch(int id);
}

/// Newest first, with matches on the same date newest-recorded first.
int compareNewestFirst(MatchRecord a, MatchRecord b) {
  final byDate = b.playedAt.compareTo(a.playedAt);
  return byDate != 0 ? byDate : b.id.compareTo(a.id);
}
