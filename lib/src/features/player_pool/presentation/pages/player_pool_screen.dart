import 'package:ball/src/features/player_pool/presentation/view_models/player_pool_controller.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/player_pool_view.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PlayerPoolScreen extends ConsumerWidget {
  const PlayerPoolScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playerPoolControllerProvider);
    final controller = ref.read(playerPoolControllerProvider.notifier);
    return PlayerPoolView(
      state: state,
      onSearchChanged: controller.setSearchQuery,
      onStatusFilterChanged: controller.setStatusFilter,
      onTogglePlayer: controller.togglePlayer,
      onSelectAll: controller.selectAllPlayers,
    );
  }
}
