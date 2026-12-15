import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// Searches the pool by name or mentality, with a button to clear the query.
class PlayerSearchField extends StatelessWidget {
  const PlayerSearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    super.key,
  });

  static const _minHeight = 40.0;

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  void _clear() {
    controller.clear();
    onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: context.colors.outline),
    );
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          filled: true,
          fillColor: context.colors.surface,
          isDense: true,
          constraints: const BoxConstraints(minHeight: _minHeight),
          prefixIcon: Icon(
            Icons.search,
            size: AppIconSize.lg,
            color: context.colors.onSurfaceVariant,
          ),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  onPressed: _clear,
                  tooltip: 'Clear search',
                  icon: Icon(
                    Icons.close,
                    size: AppIconSize.lg,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
          hintText: 'Search by name or mentality...',
          hintStyle: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: AppFontSize.body,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          border: border,
          enabledBorder: border,
          focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: context.colors.primary),
          ),
        ),
      ),
    );
  }
}
