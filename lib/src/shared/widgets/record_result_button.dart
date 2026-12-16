import 'package:ball/src/core/services/notification_service.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/state/match_history_controller.dart';
import 'package:ball/src/shared/widgets/record_result_dialog.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for the score of [teams] and saves it to the match history.
class RecordResultButton extends ConsumerStatefulWidget {
  const RecordResultButton({required this.teams, super.key});

  final List<Team> teams;

  @override
  ConsumerState<RecordResultButton> createState() => _RecordResultButtonState();
}

class _RecordResultButtonState extends ConsumerState<RecordResultButton> {
  static const _savedMessage = 'Result saved to match history.';
  static const _saveFailedMessage = 'Unable to save the result.';

  bool _saving = false;

  /// The day of the last match saved, so the next match of the same
  /// matchday starts on it.
  DateTime? _lastPlayedOn;

  Future<void> _record() async {
    final result = await RecordResultDialog.show(
      context,
      widget.teams,
      playedOn: _lastPlayedOn,
    );
    if (result == null || !mounted) return;
    setState(() => _saving = true);
    final notifications = ref.read(notificationServiceProvider);
    try {
      await ref
          .read(matchHistoryControllerProvider.notifier)
          .recordResult(
            teams: [
              for (final index in result.teamIndexes) widget.teams[index],
            ],
            scores: result.scores,
            playedAt: result.playedAt,
          );
      _lastPlayedOn = result.playedAt;
      notifications.showInfo(_savedMessage);
    } catch (error, stackTrace) {
      notifications.reportError(error, stackTrace, _saveFailedMessage);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: widget.teams.length < 2 || _saving ? null : _record,
      icon: const Icon(Icons.scoreboard_outlined),
      label: const Text('Record result'),
    );
  }
}
