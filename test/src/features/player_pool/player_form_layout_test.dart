import 'package:ball/src/shared/data/match_history_repository_provider.dart';
import 'package:ball/src/shared/data/sample_match_history_repository.dart';
import 'package:ball/src/app/app.dart';
import 'package:ball/src/shared/data/player_pool_repository_provider.dart';
import 'package:ball/src/shared/data/sample_player_pool_repository.dart';
import 'package:ball/src/shared/models/player_position.dart';
import 'package:ball/src/shared/models/player_rating.dart';
import 'package:ball/src/shared/widgets/mentality_details.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  void setWindow(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<SamplePlayerPoolRepository> openAddPlayerForm(
    WidgetTester tester,
  ) async {
    final repository = SamplePlayerPoolRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playerPoolRepositoryProvider.overrideWithValue(repository),
          matchHistoryRepositoryProvider.overrideWithValue(
            SampleMatchHistoryRepository(withSampleMatches: false),
          ),
        ],
        child: const BallApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('New player'), findsOneWidget);
    return repository;
  }

  testWidgets('Expanded windows show the fields beside the mentality', (
    tester,
  ) async {
    setWindow(tester, const Size(1280, 800));
    await openAddPlayerForm(tester);

    final name = tester.getRect(find.widgetWithText(TextFormField, 'Name'));
    final details = tester.getRect(find.byType(MentalityDetails));
    expect(details.left, greaterThan(name.right));
    expect(details.top, lessThan(name.bottom + 200));

    await tester.tap(find.widgetWithText(ChoiceChip, 'The Showman'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Loves dribbling'), findsOneWidget);
  });

  testWidgets('Compact windows with large text render without overflow', (
    tester,
  ) async {
    setWindow(tester, const Size(320, 640));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openAddPlayerForm(tester);

    expect(tester.takeException(), isNull);
    expect(find.widgetWithText(TextFormField, 'Name'), findsOneWidget);
    expect(find.text('Add player'), findsOneWidget);
    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('5/5'), 100, scrollable: list);
    await tester.tap(find.text('5/5'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Enter on the name field submits on wide windows', (
    tester,
  ) async {
    setWindow(tester, const Size(1280, 800));
    final repository = await openAddPlayerForm(tester);
    final before = (await repository.loadPlayers()).length;

    await tester.tap(find.widgetWithText(FilterChip, 'Midfielder'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Keyboard Player',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    final players = await repository.loadPlayers();
    expect(players, hasLength(before + 1));
    final added = players.firstWhere((p) => p.name == 'Keyboard Player');
    expect(added.positions, {PlayerPosition.midfielder});
    expect(added.rating, PlayerRating.initial);
    expect(find.text('New player'), findsNothing);
  });

  testWidgets('Escape leaves the form on wide windows', (tester) async {
    setWindow(tester, const Size(1280, 800));
    await openAddPlayerForm(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('New player'), findsNothing);
  });
}
