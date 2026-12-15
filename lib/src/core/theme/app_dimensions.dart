/// Gaps and padding.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Corner radii.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 14;
  static const double xl = 16;
  static const double xxl = 20;
  static const double sheet = 24;

  /// Large enough to fully round any chip.
  static const double pill = 999;
}

abstract final class AppFontSize {
  static const double overline = 11;
  static const double label = 12;
  static const double bodySmall = 13;
  static const double body = 14;
  static const double titleSmall = 16;
  static const double title = 18;
  static const double titleLarge = 20;
  static const double headline = 22;
  static const double display = 24;
}

abstract final class AppIconSize {
  static const double xs = 14;
  static const double sm = 16;
  static const double md = 18;
  static const double lg = 20;
  static const double xl = 22;
  static const double xxl = 30;
  static const double hero = 48;
}

abstract final class AppSizes {
  static const double headerHeight = 56;
  static const double bottomNavigationHeight = 64;

  /// Bottom padding for scrolling tab content. The navigation sits outside
  /// the body, so this only needs to leave breathing room.
  static const double scrollBottomInset = AppSpacing.xxl;

  /// Widest a centred reading column grows on large screens.
  static const double contentMaxWidth = 520;

  /// Widest a multi-column page grows before centring on large screens.
  static const double wideContentMaxWidth = 1200;

  /// Width of the side panel in two-pane layouts, such as filters beside a
  /// list or generator settings beside the teams.
  static const double sidePaneWidth = 360;

  /// Smallest comfortable touch target (Material guidance).
  static const double minTouchTarget = 48;
}

abstract final class AppFonts {
  static const monospace = 'monospace';
}
