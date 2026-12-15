import 'package:ball/src/core/data/enums/app_tab.dart';
import 'package:ball/src/core/layout/window_size.dart';
import 'package:ball/src/core/router/navigation_extensions.dart';
import 'package:ball/src/core/router/routes.dart';
import 'package:ball/src/core/services/notification_service.dart';
import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/features/home/presentation/widgets/bottom_navigation.dart';
import 'package:ball/src/features/home/presentation/widgets/side_navigation.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/state/players_controller.dart';
import 'package:ball/src/shared/widgets/app_header.dart';
import 'package:ball/src/shared/widgets/app_scaffold.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The tabbed home page. The router owns which tab is shown, so each tab has
/// its own URL; this page adapts the navigation to the window size.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    required this.currentTab,
    required this.onTabSelected,
    required this.body,
    super.key,
  });

  static const _loadFailedMessage = 'Unable to load player data.';

  final AppTab currentTab;
  final ValueChanged<AppTab> onTabSelected;

  /// The current tab's page.
  final Widget body;

  void _reportLoadFailure(
    WidgetRef ref,
    AsyncValue<List<Player>>? previous,
    AsyncValue<List<Player>> next,
  ) {
    if (next.hasError && !next.isLoading) {
      ref.read(notificationServiceProvider).showError(_loadFailedMessage);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(
      playersControllerProvider,
      (previous, next) => _reportLoadFailure(ref, previous, next),
    );
    final players = ref.watch(playersControllerProvider);
    final playersReady =
        players.hasValue && !players.isLoading && !players.hasError;
    final windowSize = WindowSize.of(context);
    return AppScaffold(
      header: AppHeader(
        title: currentTab.title,
        actions: [
          const _CreditsButton(),
          if (currentTab == AppTab.pool) ...[
            const SizedBox(width: AppSpacing.sm),
            _AddPlayerButton(enabled: playersReady),
          ],
        ],
      ),
      body: _buildBody(ref, players),
      sideNavigation: windowSize.isAtLeastMedium
          ? SideNavigation(
              selectedTab: currentTab,
              onChanged: onTabSelected,
              extended: windowSize.isExpanded,
            )
          : null,
      bottomNavigationBar: windowSize.isCompact
          ? BottomNavigation(selectedTab: currentTab, onChanged: onTabSelected)
          : null,
    );
  }

  Widget _buildBody(WidgetRef ref, AsyncValue<List<Player>> players) {
    if (players.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (players.hasError) {
      return _PlayersLoadError(
        onRetry: () => ref.invalidate(playersControllerProvider),
      );
    }
    return body;
  }
}

class _PlayersLoadError extends StatelessWidget {
  const _PlayersLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Unable to load player data. Please try again.'),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _CreditsButton extends StatelessWidget {
  const _CreditsButton();

  static const _size = 40.0;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Credits',
      onPressed: () => context.safelyPush(CreditsRoute()),
      constraints: const BoxConstraints.tightFor(width: _size, height: _size),
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        backgroundColor: context.colors.surfaceVariant,
        side: BorderSide(color: context.colors.outline),
        shape: const CircleBorder(),
      ),
      icon: Icon(
        Icons.psychology_outlined,
        size: AppIconSize.lg,
        color: context.colors.onSurface,
      ),
    );
  }
}

class _AddPlayerButton extends StatelessWidget {
  const _AddPlayerButton({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: enabled ? () => context.safelyPush(PlayerFormRoute()) : null,
      style: FilledButton.styleFrom(
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: const TextStyle(
          fontSize: AppFontSize.body,
          fontWeight: FontWeight.w600,
        ),
      ),
      icon: const Icon(Icons.person_add_alt_1, size: AppIconSize.md),
      label: const Text('Add'),
    );
  }
}
