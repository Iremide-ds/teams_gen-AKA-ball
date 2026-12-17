import 'dart:math' as math;

import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/widgets/record_result_button.dart';
import 'package:ball/src/shared/widgets/share_teams_button.dart';
import 'package:ball/src/shared/widgets/team_card.dart';
import 'package:ball/src/shared/widgets/team_swap_instructions.dart';
import 'package:material_ui/material_ui.dart';

/// Generated teams with the share action, optionally the record-result
/// action, and swap instructions above them.
///
/// Teams sit side by side in columns when there is room, one column on
/// narrow screens.
class GeneratedTeamsList extends StatelessWidget {
  const GeneratedTeamsList({
    required this.teams,
    this.showRecordResult = false,
    super.key,
  });

  /// Narrowest a team card gets before the grid drops a column.
  static const minCardWidth = 280.0;

  /// Widest a team card gets when cards sit side by side.
  static const maxCardWidth = 400.0;

  static const _gap = AppSpacing.md;

  final List<Team> teams;

  /// Whether to offer recording the match result beside sharing.
  final bool showRecordResult;

  @override
  Widget build(BuildContext context) {
    if (teams.isEmpty) return const SizedBox.shrink();
    final actions = _TeamActions(
      teams: teams,
      showRecordResult: showRecordResult,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = math.min(
          constraints.maxWidth,
          AppSizes.wideContentMaxWidth,
        );
        final columns = _columnCount(available);
        final width = _gridWidth(available, columns);
        return Center(
          child: SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (columns > 1)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(child: TeamSwapInstructions()),
                      const SizedBox(width: AppSpacing.md),
                      actions,
                    ],
                  )
                else ...[
                  actions,
                  const SizedBox(height: AppSpacing.md),
                  const TeamSwapInstructions(),
                ],
                const SizedBox(height: AppSpacing.md),
                _TeamColumns(teams: teams, columns: columns, gap: _gap),
              ],
            ),
          ),
        );
      },
    );
  }

  int _columnCount(double width) {
    final fits = ((width + _gap) / (minCardWidth + _gap)).floor();
    return fits.clamp(1, teams.length);
  }

  /// One column fills a reading column; several are capped at
  /// [maxCardWidth] each.
  double _gridWidth(double available, int columns) {
    if (columns == 1) return math.min(available, AppSizes.contentMaxWidth);
    final capped = columns * maxCardWidth + (columns - 1) * _gap;
    return math.min(available, capped);
  }
}

/// Sharing and, if [showRecordResult], recording the result, wrapping onto
/// a second line when there is not room for both.
class _TeamActions extends StatelessWidget {
  const _TeamActions({required this.teams, required this.showRecordResult});

  final List<Team> teams;
  final bool showRecordResult;

  @override
  Widget build(BuildContext context) {
    if (!showRecordResult) return ShareTeamsButton(teams: teams);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        ShareTeamsButton(teams: teams),
        RecordResultButton(teams: teams),
      ],
    );
  }
}

/// Teams dealt left to right into [columns], so cards of different heights
/// stack without leaving gaps.
class _TeamColumns extends StatelessWidget {
  const _TeamColumns({
    required this.teams,
    required this.columns,
    required this.gap,
  });

  final List<Team> teams;
  final int columns;
  final double gap;

  @override
  Widget build(BuildContext context) {
    Widget column(int index) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = index; i < teams.length; i += columns)
          Padding(
            padding: EdgeInsets.only(bottom: gap),
            child: TeamCard(team: teams[i]),
          ),
      ],
    );
    if (columns == 1) return column(0);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < columns; index++) ...[
          if (index > 0) SizedBox(width: gap),
          Expanded(child: column(index)),
        ],
      ],
    );
  }
}
