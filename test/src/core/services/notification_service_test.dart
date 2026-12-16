import 'package:ball/src/shared/data/match_history_repository_provider.dart';
import 'package:ball/src/shared/data/sample_match_history_repository.dart';
import 'package:ball/src/app/app.dart';
import 'package:ball/src/core/services/notification_service.dart';
import 'package:ball/src/shared/data/player_pool_repository_provider.dart';
import 'package:ball/src/shared/data/sample_player_pool_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() {
  testWidgets('shows error toasts', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playerPoolRepositoryProvider.overrideWithValue(
            SamplePlayerPoolRepository(),
          ),
          matchHistoryRepositoryProvider.overrideWithValue(
            SampleMatchHistoryRepository(withSampleMatches: false),
          ),
        ],
        child: const BallApp(),
      ),
    );
    await tester.pumpAndSettle();
    final service = ProviderScope.containerOf(
      tester.element(find.byType(BallApp)),
    ).read(notificationServiceProvider);

    service.showInfo('Copied');
    await tester.pump();
    expect(find.text('Copied'), findsOneWidget);

    service.showError('Toast failed');
    await tester.pump();
    expect(find.text('Toast failed'), findsOneWidget);

    service.reportError(StateError('boom'), StackTrace.empty, 'Reported');
    await tester.pump();
    expect(find.text('Reported'), findsOneWidget);
  });
}
