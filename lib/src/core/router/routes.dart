import 'package:ball/src/features/home/presentation/pages/credits_screen.dart';
import 'package:ball/src/features/home/presentation/pages/home_screen.dart';
import 'package:ball/src/features/player_pool/presentation/pages/player_form_screen.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final appRoutes = <AppRoute>[RootRoute(), PlayerFormRoute(), CreditsRoute()];

/// A page of the app; [RouteParams] is the type of data passed when pushing it.
sealed class AppRoute<RouteParams extends Object?> {
  String get path;
  String get name;

  Widget build(BuildContext context, GoRouterState state);

  GoRoute toGoRoute() => GoRoute(path: path, name: name, builder: build);
}

class RootRoute extends AppRoute<Never> {
  @override
  String get path => '/';

  @override
  String get name => 'Home';

  @override
  Widget build(BuildContext context, GoRouterState state) => const HomeScreen();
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
