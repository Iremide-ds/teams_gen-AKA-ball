import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/core/utils/date_label.dart';
import 'package:ball/src/shared/models/match_record.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/widgets/number_stepper_field.dart';
import 'package:material_ui/material_ui.dart';

/// The teams that played, as indexes into the dialog's teams in their order,
/// the score of each of them, and when the match was played.
typedef MatchResultInput = ({
  List<int> teamIndexes,
  List<int> scores,
  DateTime playedAt,
});

/// Asks which teams played, their final scores and the date of the match.
///
/// A match is always between two teams. With more teams generated, they take
/// turns playing each other on the matchday, so the dialog starts with the
/// first two chosen and lets the user pick the pair that played.
class RecordResultDialog extends StatefulWidget {
  const RecordResultDialog({
    required this.teams,
    this.playedOn,
    this.today,
    super.key,
  });

  /// How far back the date picker goes.
  static const _historyYears = 5;

  final List<Team> teams;

  /// The date the dialog starts on, such as the day of the last match
  /// recorded; defaults to today.
  final DateTime? playedOn;

  /// Defaults to now; injectable for tests.
  final DateTime? today;

  /// Shows the dialog and completes with the result, or null if cancelled.
  static Future<MatchResultInput?> show(
    BuildContext context,
    List<Team> teams, {
    DateTime? playedOn,
  }) => showDialog<MatchResultInput>(
    context: context,
    builder: (_) => RecordResultDialog(teams: teams, playedOn: playedOn),
  );

  @override
  State<RecordResultDialog> createState() => _RecordResultDialogState();
}

class _RecordResultDialogState extends State<RecordResultDialog> {
  late final _controllers = [
    for (final _ in widget.teams) TextEditingController(text: '0'),
  ];
  late final List<int?> _scores = [for (final _ in widget.teams) 0];
  late final DateTime _today = DateUtils.dateOnly(
    widget.today ?? DateTime.now(),
  );
  late DateTime _playedOn = _initialPlayedOn;

  static const _teamsPerMatch = 2;

  /// Indexes of the two teams that played, at most [_teamsPerMatch].
  late final _selected = <int>{0, 1};

  List<int> get _selectedIndexes => [
    for (final (index, _) in widget.teams.indexed)
      if (_selected.contains(index)) index,
  ];

  DateTime get _initialPlayedOn {
    final playedOn = widget.playedOn;
    if (playedOn == null) return _today;
    final day = DateUtils.dateOnly(playedOn);
    return day.isAfter(_today) ? _today : day;
  }

  bool get _valid =>
      _selected.length == _teamsPerMatch &&
      _selectedIndexes.every((index) {
        final score = _scores[index];
        return score != null && score <= MatchTeamResult.maxScore;
      });

  void _toggleTeam(int index, bool selected) => setState(() {
    if (selected) {
      _selected.add(index);
    } else {
      _selected.remove(index);
    }
  });

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _playedOn,
      firstDate: DateTime(
        _today.year - RecordResultDialog._historyYears,
        _today.month,
        _today.day,
      ),
      lastDate: _today,
      helpText: 'Match date',
    );
    if (picked != null && mounted) setState(() => _playedOn = picked);
  }

  /// The chosen day at the current time of day, so several matches recorded
  /// for one day keep the order they were played in.
  DateTime get _playedAt {
    final now = widget.today ?? DateTime.now();
    return DateTime(
      _playedOn.year,
      _playedOn.month,
      _playedOn.day,
      now.hour,
      now.minute,
      now.second,
    );
  }

  void _save() {
    final indexes = _selectedIndexes;
    Navigator.of(context).pop<MatchResultInput>((
      teamIndexes: indexes,
      scores: [for (final index in indexes) _scores[index]!],
      playedAt: _playedAt,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Record result'),
      scrollable: true,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.teams.length > _teamsPerMatch
                  ? 'Choose the two teams that played, then enter their final '
                        'scores. Record each match of the matchday separately.'
                  : 'Enter the final score for each team.',
              style: TextStyle(color: context.colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (widget.teams.length > _teamsPerMatch) ...[
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final (index, team) in widget.teams.indexed)
                    FilterChip(
                      label: Text(team.name),
                      selected: _selected.contains(index),
                      // Once two are chosen, unchoose one to pick another.
                      onSelected:
                          _selected.contains(index) ||
                              _selected.length < _teamsPerMatch
                          ? (selected) => _toggleTeam(index, selected)
                          : null,
                    ),
                ],
              ),
              if (_selected.length < _teamsPerMatch)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    'Choose two teams.',
                    style: TextStyle(
                      color: context.colors.error,
                      fontSize: AppFontSize.bodySmall,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
            ],
            for (final (index, team) in widget.teams.indexed)
              if (_selected.contains(index)) ...[
                NumberStepperField(
                  controller: _controllers[index],
                  label: team.name,
                  min: 0,
                  max: MatchTeamResult.maxScore,
                  decrementTooltip: 'Lower ${team.name} score',
                  incrementTooltip: 'Raise ${team.name} score',
                  errorText: _scores[index] == null ? 'Enter a score' : null,
                  onChanged: (score) => setState(() => _scores[index] = score),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event, size: AppIconSize.md),
              label: Text('Played ${DateLabel.format(_playedOn)}'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _valid ? _save : null,
          child: const Text('Save result'),
        ),
      ],
    );
  }
}
