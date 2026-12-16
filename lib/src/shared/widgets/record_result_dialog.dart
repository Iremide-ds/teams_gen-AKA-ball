import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/core/utils/date_label.dart';
import 'package:ball/src/shared/models/match_record.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/widgets/number_stepper_field.dart';
import 'package:material_ui/material_ui.dart';

/// The score of each team, in the order of the teams, and when the match was
/// played.
typedef MatchResultInput = ({List<int> scores, DateTime playedAt});

/// Asks for the final score of each team and the date of the match.
class RecordResultDialog extends StatefulWidget {
  const RecordResultDialog({required this.teams, this.today, super.key});

  /// How far back the date picker goes.
  static const _historyYears = 5;

  final List<Team> teams;

  /// Defaults to now; injectable for tests.
  final DateTime? today;

  /// Shows the dialog and completes with the result, or null if cancelled.
  static Future<MatchResultInput?> show(
    BuildContext context,
    List<Team> teams,
  ) => showDialog<MatchResultInput>(
    context: context,
    builder: (_) => RecordResultDialog(teams: teams),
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
  late DateTime _playedOn = _today;

  bool get _valid => _scores.every(
    (score) => score != null && score <= MatchTeamResult.maxScore,
  );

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

  void _save() => Navigator.of(
    context,
  ).pop<MatchResultInput>((scores: [..._scores.nonNulls], playedAt: _playedAt));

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
              'Enter the final score for each team.',
              style: TextStyle(color: context.colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.lg),
            for (final (index, team) in widget.teams.indexed) ...[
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
