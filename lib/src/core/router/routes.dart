import 'package:ball/src/core/data/enums/app_tab.dart';
import 'package:ball/src/features/home/presentation/pages/credits_screen.dart';
import 'package:ball/src/features/home/presentation/pages/home_screen.dart';
import 'package:ball/src/features/match_history/presentation/pages/match_history_screen.dart';
import 'package:ball/src/features/player_pool/presentation/pages/player_form_screen.dart';
import 'package:ball/src/features/player_pool/presentation/pages/player_pool_screen.dart';
import 'package:ball/src/features/team_generator/presentation/pages/team_generator_screen.dart';
import 'package:ball/src/features/teams/presentation/pages/teams_screen.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final appRoutes = <RouteBase>[
  RootRoute().toGoRoute(),
  homeShellRoute(),
  PlayerFormRoute().toGoRoute(),
  CreditsRoute().toGoRoute(),
];

/// The tabbed home page. Each [AppTab] is a branch with its own URL, and
/// branches stay alive so scroll positions and inputs survive tab switches.
StatefulShellRoute homeShellRoute() => StatefulShellRoute(
  navigatorContainerBuilder: _tabStack,
  builder: (context, state, shell) => HomeScreen(
    currentTab: AppTab.values[shell.currentIndex],
    onTabSelected: (tab) => shell.goBranch(
      tab.index,
      // Re-selecting the current tab returns it to its first page.
      initialLocation: tab.index == shell.currentIndex,
    ),
    body: shell,
  ),
  branches: [
    for (final tab in AppTab.values)
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: tab.path,
            name: tab.name,
            builder: (context, state) => _tabPage(tab),
          ),
        ],
      ),
  ],
);

/// Keeps every tab alive, but lets only the visible one hold keyboard focus
/// or run animations, so shortcuts on a hidden tab never fire.
Widget _tabStack(
  BuildContext context,
  StatefulNavigationShell shell,
  List<Widget> children,
) => IndexedStack(
  index: shell.currentIndex,
  children: [
    for (final (index, child) in children.indexed)
      ExcludeFocus(
        excluding: index != shell.currentIndex,
        child: TickerMode(enabled: index == shell.currentIndex, child: child),
      ),
  ],
);

Widget _tabPage(AppTab tab) => switch (tab) {
  AppTab.pool => const PlayerPoolScreen(),
  AppTab.generator => const TeamGeneratorScreen(),
  AppTab.teams => const TeamsScreen(),
  AppTab.history => const MatchHistoryScreen(),
};

/// A page of the app; [RouteParams] is the type of data passed when pushing it.
sealed class AppRoute<RouteParams extends Object?> {
  String get path;
  String get name;

  Widget build(BuildContext context, GoRouterState state);

  GoRoute toGoRoute() => GoRoute(path: path, name: name, builder: build);
}

/// The app's entry point, which opens the first tab.
class RootRoute extends AppRoute<Never> {
  @override
  String get path => '/';

  @override
  String get name => 'Home';

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SizedBox.shrink();

  @override
  GoRoute toGoRoute() => GoRoute(
    path: path,
    name: name,
    redirect: (context, state) => AppTab.values.first.path,
  );
}

/// Adds a player, or edits the [Player] passed as route data.
class PlayerFormRoute extends AppRoute<Player> {
  @override
  String get path => '/players/form';

  @override
  String get name => 'PlayerForm';

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PlayerFormScreen(player: state.extra as Player?);
}

class CreditsRoute extends AppRoute<Never> {
  @override
  String get path => '/credits';

  @override
  String get name => 'Credits';

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const CreditsScreen();
}
