import 'package:ball/src/core/data/enums/app_tab.dart';
import 'package:ball/src/core/router/navigation_extensions.dart';
import 'package:ball/src/core/router/routes.dart';
import 'package:ball/src/core/services/notification_service.dart';
import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/features/home/presentation/widgets/bottom_navigation.dart';
import 'package:ball/src/features/player_pool/presentation/pages/player_pool_screen.dart';
import 'package:ball/src/features/team_generator/presentation/pages/team_generator_screen.dart';
import 'package:ball/src/features/teams/presentation/pages/teams_screen.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/state/players_controller.dart';
import 'package:ball/src/shared/widgets/app_header.dart';
import 'package:ball/src/shared/widgets/app_scaffold.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _loadFailedMessage = 'Unable to load player data.';

  AppTab _selectedTab = AppTab.pool;

  void _selectTab(AppTab tab) => setState(() => _selectedTab = tab);

  void _reportLoadFailure(
    AsyncValue<List<Player>>? previous,
    AsyncValue<List<Player>> next,
  ) {
    if (next.hasError && !next.isLoading) {
      ref.read(notificationServiceProvider).showError(_loadFailedMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(playersControllerProvider, _reportLoadFailure);
    final players = ref.watch(playersControllerProvider);
    final playersReady =
        players.hasValue && !players.isLoading && !players.hasError;
    return AppScaffold(
      header: AppHeader(
        title: 'Player Pool',
        actions: [
          const _CreditsButton(),
          const SizedBox(width: AppSpacing.sm),
          _AddPlayerButton(enabled: playersReady),
        ],
      ),
      body: _buildBody(players),
      bottomNavigationBar: BottomNavigation(
        selectedTab: _selectedTab,
        onChanged: _selectTab,
      ),
    );
  }

  Widget _buildBody(AsyncValue<List<Player>> players) {
    if (players.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (players.hasError) {
      return _PlayersLoadError(
        onRetry: () => ref.invalidate(playersControllerProvider),
      );
    }
    return switch (_selectedTab) {
      AppTab.pool => const PlayerPoolScreen(),
      AppTab.generator => const TeamGeneratorScreen(),
      AppTab.teams => TeamsScreen(
        onGenerate: () => _selectTab(AppTab.generator),
      ),
    };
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

  static const _height = 36.0;

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? () => context.safelyPush(PlayerFormRoute()) : null,
      child: Container(
        height: _height,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        color: context.colors.primary,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_add_alt_1,
              color: context.colors.onPrimary,
              size: AppIconSize.md,
            ),
            const SizedBox(width: AppSpacing.xxs),
            Text(
              'Add',
              style: TextStyle(
                color: context.colors.onPrimary,
                fontSize: AppFontSize.body,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
