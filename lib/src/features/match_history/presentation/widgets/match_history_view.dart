import 'package:ball/src/core/layout/window_size.dart';
import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/core/utils/date_label.dart';
import 'package:ball/src/features/match_history/domain/use_cases/calculate_player_stats.dart';
import 'package:ball/src/features/match_history/domain/use_cases/suggest_player_ratings.dart';
import 'package:ball/src/features/match_history/presentation/view_models/match_history_view_model.dart';
import 'package:ball/src/shared/models/match_record.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_rating.dart';
import 'package:ball/src/shared/widgets/outlined_card.dart';
import 'package:material_ui/material_ui.dart';

enum _HistorySection { players, matches }

/// Player records and recorded matches. Expanded windows show both side by
/// side; narrower ones switch between them.
class MatchHistoryView extends StatefulWidget {
  const MatchHistoryView({
    required this.summary,
    required this.onApplyRating,
    required this.onDeleteMatch,
    required this.onOpenTeams,
    super.key,
  });

  final MatchHistorySummary summary;

  /// Sets the player's rating to the suggested one.
  final void Function(Player player, int rating) onApplyRating;
  final ValueChanged<MatchRecord> onDeleteMatch;
  final VoidCallback onOpenTeams;

  @override
  State<MatchHistoryView> createState() => _MatchHistoryViewState();
}

class _MatchHistoryViewState extends State<MatchHistoryView> {
  static const _padding = EdgeInsets.fromLTRB(
    AppSpacing.lg,
    AppSpacing.lg,
    AppSpacing.lg,
    AppSizes.scrollBottomInset,
  );

  var _section = _HistorySection.players;

  @override
  Widget build(BuildContext context) {
    if (widget.summary.matches.isEmpty) {
      return _NoMatchesYet(onOpenTeams: widget.onOpenTeams);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final players = _PlayerStatsList(
          summary: widget.summary,
          onApplyRating: widget.onApplyRating,
        );
        final matches = _MatchList(
          matches: widget.summary.matches,
          onDelete: widget.onDeleteMatch,
        );
        if (WindowSize.fromWidth(constraints.maxWidth).isExpanded) {
          return _sideBySide(players, matches);
        }
        return _switchable(players, matches);
      },
    );
  }

  Widget _sideBySide(Widget players, Widget matches) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppSizes.wideContentMaxWidth,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: _padding.copyWith(right: AppSpacing.md),
                child: _Section(title: 'Players', child: players),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: _padding.copyWith(left: AppSpacing.md),
                child: _Section(title: 'Matches', child: matches),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _switchable(Widget players, Widget matches) {
    return SingleChildScrollView(
      padding: _padding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<_HistorySection>(
                segments: const [
                  ButtonSegment(
                    value: _HistorySection.players,
                    icon: Icon(Icons.person_outline),
                    label: Text('Players'),
                  ),
                  ButtonSegment(
                    value: _HistorySection.matches,
                    icon: Icon(Icons.sports_soccer),
                    label: Text('Matches'),
                  ),
                ],
                selected: {_section},
                onSelectionChanged: (selection) =>
                    setState(() => _section = selection.single),
              ),
              const SizedBox(height: AppSpacing.lg),
              switch (_section) {
                _HistorySection.players => players,
                _HistorySection.matches => matches,
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: AppFontSize.titleLarge,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        child,
      ],
    );
  }
}

class _PlayerStatsList extends StatelessWidget {
  const _PlayerStatsList({required this.summary, required this.onApplyRating});

  final MatchHistorySummary summary;
  final void Function(Player player, int rating) onApplyRating;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final stats in summary.stats)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _PlayerStatsCard(
              key: ValueKey(stats.playerId),
              stats: stats,
              suggestion: summary.suggestions[stats.playerId],
              player: summary.players[stats.playerId],
              onApplyRating: onApplyRating,
            ),
          ),
      ],
    );
  }
}

class _PlayerStatsCard extends StatelessWidget {
  const _PlayerStatsCard({
    required this.stats,
    required this.suggestion,
    required this.player,
    required this.onApplyRating,
    super.key,
  });

  static const _percent = 100;

  final PlayerStats stats;
  final RatingSuggestion? suggestion;

  /// Null when the player is no longer in the pool.
  final Player? player;
  final void Function(Player player, int rating) onApplyRating;

  static String _percentLabel(double share) => '${(share * _percent).round()}%';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final secondary = TextStyle(
      color: colors.onSurfaceVariant,
      fontSize: AppFontSize.bodySmall,
    );
    final suggestion = this.suggestion;
    final player = this.player;
    final streak = stats.currentStreak;
    final lastPlayed = stats.lastPlayed;
    return OutlinedCard(
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  stats.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: AppFontSize.titleSmall,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (stats.hasPlayed)
                Text(
                  '${_percentLabel(stats.winRate)} won',
                  style: TextStyle(
                    color: colors.accent,
                    fontFamily: AppFonts.monospace,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          if (!stats.hasPlayed)
            Text('No matches yet', style: secondary)
          else ...[
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${stats.played} played · ${stats.wins}W ${stats.draws}D '
                  '${stats.losses}L',
                  style: secondary,
                ),
                if (streak != null) _StreakChip(streak: streak),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Attended ${stats.matchdaysAttended} of '
              '${stats.eligibleMatchdays} matchdays '
              '(${_percentLabel(stats.attendanceRate)})'
              '${lastPlayed == null ? '' : ' · Last ${DateLabel.format(lastPlayed)}'}',
              style: secondary,
            ),
          ],
          if (suggestion != null && suggestion.suggestsChange && player != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: _RatingSuggestionBanner(
                suggestion: suggestion,
                onApply: () =>
                    onApplyRating(player, suggestion.suggestedRating),
              ),
            ),
        ],
      ),
    );
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.streak});

  final Streak streak;

  String get _description => switch (streak.outcome) {
    MatchOutcome.win => '${streak.length} wins in a row',
    MatchOutcome.draw => '${streak.length} draws in a row',
    MatchOutcome.loss => '${streak.length} losses in a row',
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = switch (streak.outcome) {
      MatchOutcome.win => colors.primary,
      MatchOutcome.draw => colors.onSurfaceVariant,
      MatchOutcome.loss => colors.error,
    };
    return Tooltip(
      message: _description,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs / 2,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: color),
        ),
        child: Text(
          streak.label,
          semanticsLabel: _description,
          style: TextStyle(
            color: color,
            fontFamily: AppFonts.monospace,
            fontSize: AppFontSize.label,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _RatingSuggestionBanner extends StatelessWidget {
  const _RatingSuggestionBanner({
    required this.suggestion,
    required this.onApply,
  });

  final RatingSuggestion suggestion;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rising = suggestion.suggestedRating > suggestion.currentRating;
    return Container(
      padding: const EdgeInsets.only(left: AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Icon(
            rising ? Icons.trending_up : Icons.trending_down,
            size: AppIconSize.md,
            color: rising ? colors.primary : colors.error,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Results suggest ${PlayerRating.label(suggestion.suggestedRating)} '
              '(now ${PlayerRating.label(suggestion.currentRating)}), from '
              '${suggestion.matchesConsidered} matches',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: AppFontSize.bodySmall,
              ),
            ),
          ),
          TextButton(onPressed: onApply, child: const Text('Apply')),
        ],
      ),
    );
  }
}

/// Matches under a heading for each matchday, newest first. Teams can play
/// several matches on one matchday.
class _MatchList extends StatelessWidget {
  const _MatchList({required this.matches, required this.onDelete});

  /// Newest first.
  final List<MatchRecord> matches;
  final ValueChanged<MatchRecord> onDelete;

  @override
  Widget build(BuildContext context) {
    final byMatchday = <DateTime, List<MatchRecord>>{};
    for (final match in matches) {
      byMatchday.putIfAbsent(match.matchday, () => []).add(match);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(key: day, value: dayMatches)
            in byMatchday.entries) ...[
          _MatchdayHeading(day: day, matchCount: dayMatches.length),
          const SizedBox(height: AppSpacing.sm),
          for (final (index, match) in dayMatches.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _MatchCard(
                key: ValueKey(match.id),
                match: match,
                // Newest first, so the last match listed was played first.
                label: dayMatches.length == 1
                    ? 'Match'
                    : 'Match ${dayMatches.length - index}',
                onDelete: () => onDelete(match),
              ),
            ),
        ],
      ],
    );
  }
}

class _MatchdayHeading extends StatelessWidget {
  const _MatchdayHeading({required this.day, required this.matchCount});

  final DateTime day;
  final int matchCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: Text(
            DateLabel.format(day),
            style: TextStyle(
              color: colors.onSurface,
              fontSize: AppFontSize.titleSmall,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (matchCount > 1)
          Text(
            '$matchCount matches',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: AppFontSize.bodySmall,
            ),
          ),
      ],
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({
    required this.match,
    required this.label,
    required this.onDelete,
    super.key,
  });

  final MatchRecord match;

  /// Where the match came in its matchday, e.g. `Match 2`.
  final String label;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return OutlinedCard(
      radius: AppRadius.xl,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xxs,
        AppSpacing.xxs,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: AppFontSize.bodySmall,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Delete match',
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline,
                  size: AppIconSize.lg,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          for (final (index, team) in match.teams.indexed)
            Padding(
              padding: const EdgeInsets.only(
                right: AppSpacing.sm,
                top: AppSpacing.xxs,
              ),
              child: _MatchTeamRow(
                team: team,
                outcome: match.outcomeFor(index),
              ),
            ),
        ],
      ),
    );
  }
}

class _MatchTeamRow extends StatelessWidget {
  const _MatchTeamRow({required this.team, required this.outcome});

  final MatchTeamResult team;
  final MatchOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final won = outcome == MatchOutcome.win;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                team.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: won ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            Text(
              '${team.score}',
              semanticsLabel: '${team.score}, ${outcome.name}',
              style: TextStyle(
                color: won ? colors.primary : colors.onSurface,
                fontFamily: AppFonts.monospace,
                fontSize: AppFontSize.title,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        Text(
          team.players.map((player) => player.name).join(', '),
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: AppFontSize.label,
          ),
        ),
      ],
    );
  }
}

class _NoMatchesYet extends StatelessWidget {
  const _NoMatchesYet({required this.onOpenTeams});

  final VoidCallback onOpenTeams;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.emoji_events_outlined,
                size: AppIconSize.hero,
                color: context.colors.primary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'No matches recorded',
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontSize: AppFontSize.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'After a game, record the score from the Teams tab to track '
                'wins, streaks and attendance.',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.colors.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: onOpenTeams,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.primary,
                  foregroundColor: context.colors.onPrimary,
                  minimumSize: const Size(0, AppSizes.minTouchTarget),
                ),
                child: const Text('Open teams'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
