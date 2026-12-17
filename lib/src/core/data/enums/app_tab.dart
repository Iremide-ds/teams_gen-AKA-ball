import 'package:material_ui/material_ui.dart';

/// The top-level sections of the app, each with its own URL.
enum AppTab {
  pool(
    label: 'Pool',
    title: 'Player Pool',
    path: '/pool',
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups,
  ),
  generator(
    label: 'Generator',
    title: 'Team Generator',
    path: '/generator',
    icon: Icons.tune_outlined,
    selectedIcon: Icons.tune,
  ),
  teams(
    label: 'Teams',
    title: 'Generated Teams',
    path: '/teams',
    icon: Icons.shield_outlined,
    selectedIcon: Icons.shield,
  ),
  history(
    label: 'History',
    title: 'Match History',
    path: '/history',
    icon: Icons.emoji_events_outlined,
    selectedIcon: Icons.emoji_events,
  );

  const AppTab({
    required this.label,
    required this.title,
    required this.path,
    required this.icon,
    required this.selectedIcon,
  });

  /// Short name for the navigation bar or rail.
  final String label;

  /// Page title shown in the header.
  final String title;
  final String path;
  final IconData icon;
  final IconData selectedIcon;
}
