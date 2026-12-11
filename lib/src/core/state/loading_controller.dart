import 'package:hooks_riverpod/hooks_riverpod.dart';

final loadingControllerProvider = NotifierProvider<LoadingController, int>(
  LoadingController.new,
);

final isLoadingProvider = Provider<bool>(
  (ref) => ref.watch(loadingControllerProvider) > 0,
);

/// Counts in-flight tracked operations so overlapping work keeps the overlay
/// visible until the last one finishes.
class LoadingController extends Notifier<int> {
  @override
  int build() => 0;

  Future<T> track<T>(Future<T> Function() action) async {
    state++;
    try {
      return await action();
    } finally {
      if (ref.mounted) state--;
    }
  }
}
