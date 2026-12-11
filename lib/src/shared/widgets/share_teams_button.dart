import 'package:ball/src/core/services/notification_service.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

class ShareTeamsButton extends ConsumerStatefulWidget {
  const ShareTeamsButton({required this.teams, super.key});

  final List<Team> teams;

  @override
  ConsumerState<ShareTeamsButton> createState() => _ShareTeamsButtonState();
}

class _ShareTeamsButtonState extends ConsumerState<ShareTeamsButton> {
  static const _shareTitle = 'Generated teams';
  static const _shareFailedMessage = 'Unable to share teams. Please try again.';

  bool _sharing = false;

  Future<void> _share() async {
    setState(() => _sharing = true);
    final notifications = ref.read(notificationServiceProvider);
    try {
      await SharePlus.instance.share(
        ShareParams(
          title: _shareTitle,
          text: widget.teams.toShareText(),
          sharePositionOrigin: _buttonBounds(),
        ),
      );
    } catch (error, stackTrace) {
      notifications.reportError(error, stackTrace, _shareFailedMessage);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  /// Where the share sheet anchors on tablets.
  Rect _buttonBounds() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) {
      throw StateError('Cannot locate the share button');
    }
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: widget.teams.isEmpty || _sharing ? null : _share,
      icon: const Icon(Icons.share),
      label: const Text('Share teams'),
    );
  }
}
