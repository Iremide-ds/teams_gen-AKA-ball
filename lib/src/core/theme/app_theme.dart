import 'package:ball/src/core/theme/app_colors.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final appThemeProvider = Provider<ThemeData>(
  (ref) => buildAppTheme(AppColors.light, Brightness.light),
  name: 'app_theme_provider',
);

final appDarkThemeProvider = Provider<ThemeData>(
  (ref) => buildAppTheme(AppColors.dark, Brightness.dark),
  name: 'app_dark_theme_provider',
);

/// A theme whose Material components (buttons, chips, fields, rails) use the
/// brand palette in [colors] rather than a generated one.
ThemeData buildAppTheme(AppColors colors, Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: colors.primary,
    brightness: brightness,
    primary: colors.primary,
    onPrimary: colors.onPrimary,
    surface: colors.surface,
    onSurface: colors.onSurface,
    onSurfaceVariant: colors.onSurfaceVariant,
    outline: colors.outlineStrong,
    outlineVariant: colors.outline,
    error: colors.error,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.background,
    extensions: [colors],
  );
}
