import 'package:material_ui/material_ui.dart';

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.primary,
    required this.onPrimary,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineStrong,
    required this.accent,
    required this.error,
    required this.transparent,
  });

  static const light = AppColors(
    background: Color(0xFFF7FBF3),
    surface: Colors.white,
    surfaceVariant: Color(0xFFF1F5ED),
    primary: Color(0xFF005128),
    onPrimary: Colors.white,
    onSurface: Color(0xFF181D18),
    onSurfaceVariant: Color(0xFF3F4940),
    outline: Color(0xFFBFC9BE),
    outlineStrong: Color(0xFF6F7A70),
    accent: Color(0xFF904D00),
    error: Color(0xFFBA1A1A),
    transparent: Colors.transparent,
  );

  static const dark = AppColors(
    background: Color(0xFF0F1510),
    surface: Color(0xFF171D18),
    surfaceVariant: Color(0xFF222B23),
    primary: Color(0xFF8AD7A2),
    onPrimary: Color(0xFF003919),
    onSurface: Color(0xFFDFE4DC),
    onSurfaceVariant: Color(0xFFBFC9BE),
    outline: Color(0xFF3F4940),
    outlineStrong: Color(0xFF89938A),
    accent: Color(0xFFFFB77C),
    error: Color(0xFFFFB4AB),
    transparent: Colors.transparent,
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>()!;

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color primary;
  final Color onPrimary;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineStrong;
  final Color accent;
  final Color error;
  final Color transparent;

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? primary,
    Color? onPrimary,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? outline,
    Color? outlineStrong,
    Color? accent,
    Color? error,
    Color? transparent,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      outline: outline ?? this.outline,
      outlineStrong: outlineStrong ?? this.outlineStrong,
      accent: accent ?? this.accent,
      error: error ?? this.error,
      transparent: transparent ?? this.transparent,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant: Color.lerp(
        onSurfaceVariant,
        other.onSurfaceVariant,
        t,
      )!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineStrong: Color.lerp(outlineStrong, other.outlineStrong, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      error: Color.lerp(error, other.error, t)!,
      transparent: Color.lerp(transparent, other.transparent, t)!,
    );
  }
}
