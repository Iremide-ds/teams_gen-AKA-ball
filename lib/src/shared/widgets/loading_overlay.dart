import 'package:ball/src/core/state/loading_controller.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class LoadingOverlay extends ConsumerWidget {
  const LoadingOverlay({required this.child, super.key});

  static const _barrierOpacity = 0.3;

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(isLoadingProvider);
    return Stack(
      children: [
        child,
        if (loading)
          Positioned.fill(
            child: Stack(
              children: [
                ModalBarrier(
                  dismissible: false,
                  color: context.colors.onSurface.withValues(
                    alpha: _barrierOpacity,
                  ),
                ),
                Center(
                  child: CircularProgressIndicator(
                    color: context.colors.primary,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
