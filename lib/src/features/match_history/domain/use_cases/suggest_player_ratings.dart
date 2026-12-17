import 'dart:math';

import 'package:ball/src/shared/models/match_record.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_rating.dart';

/// What a player's results say their rating should be.
class RatingSuggestion {
  const RatingSuggestion({
    required this.playerId,
    required this.currentRating,
    required this.form,
    required this.matchesConsidered,
    required this.suggestedRating,
  });

  final int playerId;
  final int currentRating;

  /// How far results ran ahead of (positive) or behind (negative) what the
  /// line-ups predicted, in rating points.
  final double form;

  /// Matches played at [currentRating] that the suggestion is based on.
  final int matchesConsidered;

  /// The rating results point to, from [PlayerRating.min] to
  /// [PlayerRating.max].
  final int suggestedRating;

  bool get suggestsChange => suggestedRating != currentRating;
}

/// Suggests rating changes from match results, in the style of Elo.
///
/// Before each match, a team's chance against each opponent is predicted
/// from the gap between their average ratings. A player then gains
/// [kFactor] × (actual − predicted) rating points: winning a match the team
/// was expected to lose earns the most. The points from every match played
/// at the player's current rating add up to their form, and the suggestion is
/// the current rating plus form, rounded.
///
/// Only matches at the current rating count, so once a suggestion is applied
/// the player starts afresh at the new rating instead of being moved again by
/// the same results.
class SuggestPlayerRatings {
  const SuggestPlayerRatings({
    this.kFactor = defaultKFactor,
    this.minMatches = defaultMinMatches,
  });

  /// Rating points gained for a win the line-ups rated as a coin toss is
  /// half of this. At 0.2, five such wins in a row suggest a one-point rise.
  static const defaultKFactor = 0.2;

  /// Fewer matches than this are not enough to judge a player by.
  static const defaultMinMatches = 3;

  /// A team whose average rating is this many points higher is predicted to
  /// win ten times out of eleven, as 400 Elo points are in chess.
  static const _ratingGapForTenToOne = 4.0;

  static const _tenToOneBase = 10.0;

  final double kFactor;
  final int minMatches;

  /// Suggestions keyed by player id, for each player in [players] who has
  /// played at least [minMatches] matches at their current rating.
  Map<int, RatingSuggestion> execute({
    required List<MatchRecord> matches,
    required List<Player> players,
  }) {
    final form = <int, double>{};
    final counted = <int, int>{};
    final currentRatings = {
      for (final player in players) player.id: player.rating,
    };
    for (final match in matches) {
      for (final (teamIndex, team) in match.teams.indexed) {
        final gain = kFactor * _surprise(match, teamIndex);
        for (final participant in team.players) {
          final current = currentRatings[participant.playerId];
          if (current == null || participant.rating != current) continue;
          form.update(
            participant.playerId,
            (total) => total + gain,
            ifAbsent: () => gain,
          );
          counted.update(
            participant.playerId,
            (count) => count + 1,
            ifAbsent: () => 1,
          );
        }
      }
    }
    return {
      for (final player in players)
        if ((counted[player.id] ?? 0) >= minMatches)
          player.id: RatingSuggestion(
            playerId: player.id,
            currentRating: player.rating,
            form: form[player.id]!,
            matchesConsidered: counted[player.id]!,
            // Rounding form rather than the total treats rises and falls
            // alike, since round() takes halves away from zero.
            suggestedRating: (player.rating + _roundForm(form[player.id]!))
                .clamp(PlayerRating.min, PlayerRating.max),
          ),
    };
  }

  /// Absorbs floating-point error, so five gains of 0.1 count as 0.5.
  static const _roundingTolerance = 1e-9;

  static int _roundForm(double form) =>
      (form + (form.isNegative ? -_roundingTolerance : _roundingTolerance))
          .round();

  /// Actual minus predicted result for [teamIndex], averaged over each
  /// opponent: from −1 to 1, positive when the team beat expectations.
  static double _surprise(MatchRecord match, int teamIndex) {
    final team = match.teams[teamIndex];
    var total = 0.0;
    var opponents = 0;
    for (final (otherIndex, other) in match.teams.indexed) {
      if (otherIndex == teamIndex) continue;
      final actual = switch (team.score.compareTo(other.score)) {
        > 0 => 1.0,
        0 => 0.5,
        _ => 0.0,
      };
      total += actual - _expected(team.averageRating, other.averageRating);
      opponents++;
    }
    return opponents == 0 ? 0 : total / opponents;
  }

  /// Predicted result, from 0 to 1, for a team rated [rating] against one
  /// rated [opponentRating].
  static double _expected(double rating, double opponentRating) =>
      1 /
      (1 +
          pow(
            _tenToOneBase,
            (opponentRating - rating) / _ratingGapForTenToOne,
          ));
}
