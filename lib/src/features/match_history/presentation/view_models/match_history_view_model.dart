import 'package:ball/src/features/match_history/domain/use_cases/calculate_player_stats.dart';
import 'package:ball/src/features/match_history/domain/use_cases/suggest_player_ratings.dart';
import 'package:ball/src/shared/models/match_record.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_details.dart';
import 'package:ball/src/shared/state/match_history_controller.dart';
import 'package:ball/src/shared/state/players_controller.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final calculatePlayerStatsProvider = Provider<CalculatePlayerStats>(
  (ref) => const CalculatePlayerStats(),
);

final suggestPlayerRatingsProvider = Provider<SuggestPlayerRatings>(
  (ref) => const SuggestPlayerRatings(),
);

/// Everything the history tab shows, worked out from the recorded matches
/// and the player pool.
class MatchHistorySummary {
  const MatchHistorySummary({
    required this.matches,
    required this.stats,
    required this.suggestions,
    required this.players,
  });

  /// Newest first.
  final List<MatchRecord> matches;
  final List<PlayerStats> stats;

  /// Keyed by player id; only players with enough matches have one.
  final Map<int, RatingSuggestion> suggestions;

  /// The current pool, keyed by player id.
  final Map<int, Player> players;
}

final matchHistorySummaryProvider = Provider<AsyncValue<MatchHistorySummary>>((
  ref,
) {
  final matches = ref.watch(matchHistoryControllerProvider);
  final players = ref.watch(playersControllerProvider);
  if (matches.hasError) {
    return AsyncError(matches.error!, matches.stackTrace!);
  }
  if (players.hasError) {
    return AsyncError(players.error!, players.stackTrace!);
  }
  if (!matches.hasValue || !players.hasValue) return const AsyncLoading();
  final matchList = matches.requireValue;
  final playerList = players.requireValue;
  return AsyncData(
    MatchHistorySummary(
      matches: matchList,
      stats: ref
          .watch(calculatePlayerStatsProvider)
          .execute(matches: matchList, players: playerList),
      suggestions: ref
          .watch(suggestPlayerRatingsProvider)
          .execute(matches: matchList, players: playerList),
      players: {for (final player in playerList) player.id: player},
    ),
  );
}, dependencies: [matchHistoryControllerProvider, playersControllerProvider]);

extension ApplyRatingX on PlayersController {
  /// Changes only [player]'s rating, keeping their other details.
  ///
  /// Throws an [ArgumentError] if the player has no position, as every saved
  /// player must; see [PlayerDetails.ensureValid].
  Future<void> applyRating(Player player, int rating) => updatePlayer(
    player.id,
    PlayerDetails(
      name: player.name,
      mentality: player.mentality,
      rating: rating,
      positions: player.positions,
    ),
  );
}
