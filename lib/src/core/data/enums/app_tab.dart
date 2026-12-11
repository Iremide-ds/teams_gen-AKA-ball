import 'package:material_ui/material_ui.dart';

enum AppTab {
  pool('Pool', Icons.groups),
  generator('Generator', Icons.tune),
  teams('Teams', Icons.shield_outlined);

  const AppTab(this.label, this.icon);

  final String label;
  final IconData icon;
}
