import 'package:material_ui/material_ui.dart';

/// Material 3 window size classes, used to adapt layouts to the space
/// available.
enum WindowSize {
  /// Phones in portrait: under 600 wide.
  compact,

  /// Small tablets and phones in landscape: 600 to 840 wide.
  medium,

  /// Large tablets, desktop and web: 840 wide and up.
  expanded;

  static const double mediumMinWidth = 600;
  static const double expandedMinWidth = 840;

  /// Windows shorter than this, such as phones in landscape, should hide
  /// decorative content.
  static const double compactMaxHeight = 480;

  /// The class for [width]. Pass a [LayoutBuilder]'s max width to size a
  /// region by the space it actually has, rather than the whole window.
  static WindowSize fromWidth(double width) {
    if (width >= expandedMinWidth) return expanded;
    if (width >= mediumMinWidth) return medium;
    return compact;
  }

  /// The class for the whole window.
  static WindowSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  /// Whether the window is short, as on a phone in landscape.
  static bool isShort(BuildContext context) =>
      MediaQuery.sizeOf(context).height < compactMaxHeight;

  bool get isCompact => this == compact;
  bool get isMedium => this == medium;
  bool get isExpanded => this == expanded;

  /// Medium or expanded.
  bool get isAtLeastMedium => this != compact;
}
