import 'package:ball/src/core/data/enums/app_tab.dart';
import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// Tab navigation for medium and expanded windows: a rail with labels under
/// the icons, or beside them when [extended].
class SideNavigation extends StatelessWidget {
  const SideNavigation({
    required this.selectedTab,
    required this.onChanged,
    this.extended = false,
    super.key,
  });

  static const _extendedWidth = 200.0;

  final AppTab selectedTab;
  final ValueChanged<AppTab> onChanged;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labelStyle = TextStyle(
      color: colors.onSurfaceVariant,
      fontSize: AppFontSize.label,
      fontWeight: FontWeight.w600,
    );
    return NavigationRail(
      extended: extended,
      minExtendedWidth: _extendedWidth,
      labelType: extended
          ? NavigationRailLabelType.none
          : NavigationRailLabelType.all,
      backgroundColor: colors.surface,
      indicatorColor: colors.surfaceVariant,
      selectedIndex: selectedTab.index,
      onDestinationSelected: (index) => onChanged(AppTab.values[index]),
      groupAlignment: -1,
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Icon(
          Icons.sports_soccer,
          color: colors.primary,
          size: AppIconSize.xxl,
        ),
      ),
      unselectedLabelTextStyle: labelStyle.copyWith(
        fontSize: extended ? AppFontSize.body : AppFontSize.label,
      ),
      selectedLabelTextStyle: labelStyle.copyWith(
        color: colors.primary,
        fontSize: extended ? AppFontSize.body : AppFontSize.label,
      ),
      destinations: [
        for (final tab in AppTab.values)
          NavigationRailDestination(
            icon: Icon(tab.icon, color: colors.onSurfaceVariant),
            selectedIcon: Icon(tab.selectedIcon, color: colors.primary),
            label: Text(tab.label),
          ),
      ],
    );
  }
}
