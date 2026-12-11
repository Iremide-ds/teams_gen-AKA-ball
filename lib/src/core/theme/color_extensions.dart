import 'package:ball/src/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

extension ColorContextX on BuildContext {
  AppColors get colors => AppColors.of(this);
}
