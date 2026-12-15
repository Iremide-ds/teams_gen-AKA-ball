import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// The bar at the top of every page.
class AppHeader extends StatelessWidget {
  /// Header for a top-level page: a large title followed by [actions].
  const AppHeader({required this.title, this.actions = const [], super.key})
    : onBack = null,
      _hasBackButton = false;

  /// Header for a sub-page with a back button; a null [onBack] disables it.
  const AppHeader.subpage({
    required this.title,
    required this.onBack,
    super.key,
  }) : actions = const [],
       _hasBackButton = true;

  static const _topLevelPadding = AppSpacing.lg;
  static const _subpagePadding = AppSpacing.xxs;
  static const _topLevelTitleLineHeight = 30.0;
  static const _topLevelTitleLetterSpacing = -0.25;

  final String title;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final bool _hasBackButton;

  @override
  Widget build(BuildContext context) {
    return Container(
      // A minimum rather than a fixed height, so large text can grow it.
      constraints: const BoxConstraints(minHeight: AppSizes.headerHeight),
      padding: EdgeInsets.symmetric(
        horizontal: _hasBackButton ? _subpagePadding : _topLevelPadding,
      ),
      decoration: BoxDecoration(
        color: context.colors.background,
        border: Border(bottom: BorderSide(color: context.colors.outline)),
      ),
      child: Row(
        children: _hasBackButton
            ? _subpageContent(context)
            : _topLevelContent(context),
      ),
    );
  }

  List<Widget> _topLevelContent(BuildContext context) => [
    Expanded(
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: context.colors.onSurface,
          fontSize: AppFontSize.display,
          height: _topLevelTitleLineHeight / AppFontSize.display,
          fontWeight: FontWeight.w700,
          letterSpacing: _topLevelTitleLetterSpacing,
        ),
      ),
    ),
    ...actions,
  ];

  List<Widget> _subpageContent(BuildContext context) => [
    IconButton(
      tooltip: 'Back',
      onPressed: onBack,
      icon: Icon(Icons.arrow_back, color: context.colors.onSurface),
    ),
    Expanded(
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: context.colors.onSurface,
          fontSize: AppFontSize.titleLarge,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  ];
}
