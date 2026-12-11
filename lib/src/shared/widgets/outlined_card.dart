import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// A rounded box with the outline border used throughout the app.
class OutlinedCard extends StatelessWidget {
  const OutlinedCard({
    required this.child,
    this.color,
    this.radius = AppRadius.xxl,
    this.padding,
    this.width,
    this.clipBehavior = Clip.none,
    super.key,
  });

  final Widget child;

  /// Defaults to the surface color.
  final Color? color;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: padding,
      clipBehavior: clipBehavior,
      decoration: BoxDecoration(
        color: color ?? context.colors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: context.colors.outline),
      ),
      child: child,
    );
  }
}
