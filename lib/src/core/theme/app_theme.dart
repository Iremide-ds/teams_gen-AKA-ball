import 'package:ball/src/core/theme/app_colors.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final appThemeProvider = Provider<ThemeData>(
  (ref) => ThemeData(
    colorScheme: .fromSeed(seedColor: AppColors.seed),
    extensions: const [AppColors.light],
  ),
  name: 'app_theme_provider',
);
