import 'package:ball/src/core/services/notification_service.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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
  static const _copiedMessage = 'Teams copied to the clipboard.';

  bool _sharing = false;

  Future<void> _share() async {
    setState(() => _sharing = true);
    final notifications = ref.read(notificationServiceProvider);
    final text = widget.teams.toShareText();
    try {
      await SharePlus.instance.share(
        ShareParams(
          title: _shareTitle,
          text: text,
          sharePositionOrigin: _buttonBounds(),
          // Browsers without the Web Share API copy to the clipboard instead
          // of opening an email client.
          mailToFallbackEnabled: !kIsWeb,
        ),
      );
    } catch (error, stackTrace) {
      if (kIsWeb && await _copyToClipboard(text)) {
        notifications.showInfo(_copiedMessage);
      } else {
        notifications.reportError(error, stackTrace, _shareFailedMessage);
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<bool> _copyToClipboard(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      return true;
    } catch (_) {
      return false;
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
