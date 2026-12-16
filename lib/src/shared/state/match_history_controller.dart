import 'package:ball/src/core/services/logger.dart';
import 'package:ball/src/core/state/loading_controller.dart';
import 'package:ball/src/shared/data/match_history_repository.dart';
import 'package:ball/src/shared/data/match_history_repository_provider.dart';
import 'package:ball/src/shared/models/match_record.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final matchHistoryControllerProvider =
    AsyncNotifierProvider<MatchHistoryController, List<MatchRecord>>(
      MatchHistoryController.new,
      dependencies: [matchHistoryRepositoryProvider],
    );

/// Recorded matches, newest first.
class MatchHistoryController extends AsyncNotifier<List<MatchRecord>> {
  MatchHistoryRepository get _repository =>
      ref.read(matchHistoryRepositoryProvider);

  @override
  Future<List<MatchRecord>> build() async {
    try {
      return await ref.watch(matchHistoryRepositoryProvider).loadMatches();
    } catch (error, stackTrace) {
      AppLogger.error(error, stackTrace);
      rethrow;
    }
  }

  /// Records [teams] with the score at the same index in [scores].
  ///
  /// Throws an [ArgumentError] if the lists differ in length or the result is
  /// not a valid match, such as one without exactly two teams; see
  /// [MatchTeamResult.ensureValidMatch].
  Future<MatchRecord> recordResult({
    required List<Team> teams,
    required List<int> scores,
    required DateTime playedAt,
  }) {
    if (teams.length != scores.length) {
      throw ArgumentError('Each team needs exactly one score');
    }
    return _track(() async {
      final match = await _repository.recordMatch(
        playedAt: playedAt,
        teams: [
          for (final (index, team) in teams.indexed)
            MatchTeamResult.fromTeam(team, score: scores[index]),
        ],
      );
      state = AsyncData([...await future, match]..sort(compareNewestFirst));
      return match;
    });
  }

  /// Throws a [StateError] if no match has [id].
  Future<void> deleteMatch(int id) => _track(() async {
    await _repository.deleteMatch(id);
    state = AsyncData([
      for (final match in await future)
        if (match.id != id) match,
    ]);
  });

  /// Runs [change] once matches have loaded, behind the loading overlay.
  Future<T> _track<T>(Future<T> Function() change) =>
      ref.read(loadingControllerProvider.notifier).track(() async {
        await future;
        return change();
      });
}
