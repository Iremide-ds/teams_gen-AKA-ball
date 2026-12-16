import 'package:ball/src/core/data/enums/app_tab.dart';
import 'package:ball/src/core/services/notification_service.dart';
import 'package:ball/src/features/match_history/presentation/view_models/match_history_view_model.dart';
import 'package:ball/src/features/match_history/presentation/widgets/match_history_view.dart';
import 'package:ball/src/shared/models/match_record.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_rating.dart';
import 'package:ball/src/shared/state/match_history_controller.dart';
import 'package:ball/src/shared/state/players_controller.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class MatchHistoryScreen extends ConsumerWidget {
  const MatchHistoryScreen({super.key});

  static const _deleteFailedMessage = 'Unable to delete the match.';
  static const _noPositionMessage =
      'Add a position to this player before changing their rating.';
  static const _ratingFailedMessage = 'Unable to update the rating.';

  Future<void> _deleteMatch(
    BuildContext context,
    WidgetRef ref,
    MatchRecord match,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this match?'),
        content: const Text(
          'Stats and rating suggestions will no longer include it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref
          .read(matchHistoryControllerProvider.notifier)
          .deleteMatch(match.id);
    } catch (error, stackTrace) {
      ref
          .read(notificationServiceProvider)
          .reportError(error, stackTrace, _deleteFailedMessage);
    }
  }

  Future<void> _applyRating(WidgetRef ref, Player player, int rating) async {
    final notifications = ref.read(notificationServiceProvider);
    try {
      await ref
          .read(playersControllerProvider.notifier)
          .applyRating(player, rating);
      notifications.showInfo(
        "${player.name}'s rating is now ${PlayerRating.label(rating)}.",
      );
    } on ArgumentError catch (error, stackTrace) {
      notifications.reportError(error, stackTrace, _noPositionMessage);
    } catch (error, stackTrace) {
      notifications.reportError(error, stackTrace, _ratingFailedMessage);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(matchHistorySummaryProvider);
    return switch (summary) {
      AsyncData(:final value) => MatchHistoryView(
        summary: value,
        onApplyRating: (player, rating) => _applyRating(ref, player, rating),
        onDeleteMatch: (match) => _deleteMatch(context, ref, match),
        onOpenTeams: () => context.go(AppTab.teams.path),
      ),
      AsyncError() => _HistoryLoadError(
        onRetry: () => ref.invalidate(matchHistoryControllerProvider),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _HistoryLoadError extends StatelessWidget {
  const _HistoryLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Unable to load match history. Please try again.'),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
