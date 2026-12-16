import 'package:ball/src/shared/data/match_history_repository_provider.dart';
import 'package:ball/src/shared/data/sample_match_history_repository.dart';
import 'package:ball/src/app/app.dart';
import 'package:ball/src/shared/data/player_pool_repository_provider.dart';
import 'package:ball/src/shared/data/sample_player_pool_repository.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/state/generated_teams_controller.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<ProviderContainer> _pumpApp(
  WidgetTester tester, {
  Size? size,
  double? textScale,
}) async {
  if (size != null) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  if (textScale != null) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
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
  return ProviderScope.containerOf(tester.element(find.byType(BallApp)));
}

Future<void> _generateAndOpenTeams(WidgetTester tester) async {
  await tester.tap(find.text('Generator'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Generate balanced teams'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Generate balanced teams'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Teams'));
  await tester.pumpAndSettle();
}

List<Team> _teams(ProviderContainer container) =>
    container.read(generatedTeamsControllerProvider);

void main() {
  testWidgets('Wide windows show teams side by side', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800));
    await _generateAndOpenTeams(tester);
    expect(tester.takeException(), isNull);

    final teamA = tester.getTopLeft(find.text('Team A'));
    final teamB = tester.getTopLeft(find.text('Team B'));
    expect(teamB.dx, greaterThan(teamA.dx));
    expect(teamB.dy, teamA.dy);
    // Without a mouse, the drag hint explains the long press.
    expect(
      find.text(
        'Or press and hold a player, then drag them onto another team.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Compact windows stack teams in one column', (tester) async {
    await _pumpApp(tester, size: const Size(400, 800));
    await _generateAndOpenTeams(tester);

    final teamA = tester.getTopLeft(find.text('Team A'));
    await tester.scrollUntilVisible(
      find.text('Team B'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final teamB = tester.getTopLeft(find.text('Team B'));
    expect(teamB.dx, teamA.dx);
  });

  testWidgets('Dragging a player onto another team swaps them', (tester) async {
    final container = await _pumpApp(tester, size: const Size(1280, 800));
    await _generateAndOpenTeams(tester);
    final original = _teams(container);
    final first = original[0].players.first;
    final second = original[1].players.first;
    final teammate = original[0].players.last;

    // A mouse drags straight away.
    final mouse = await tester.startGesture(
      tester.getCenter(find.text(first.name)),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(20, 0));
    await tester.pump();
    await mouse.moveTo(tester.getCenter(find.text(second.name).first));
    await tester.pump();
    await mouse.up();
    await tester.pumpAndSettle();
    var teams = _teams(container);
    expect(teams[0].players.first.id, second.id);
    expect(teams[1].players.first.id, first.id);
    expect(container.read(teamSwapControllerProvider), isNull);

    // Dropping onto a teammate does nothing.
    final sameTeam = await tester.startGesture(
      tester.getCenter(find.text(second.name)),
      kind: PointerDeviceKind.mouse,
    );
    await sameTeam.moveBy(const Offset(20, 0));
    await tester.pump();
    await sameTeam.moveTo(tester.getCenter(find.text(teammate.name).first));
    await tester.pump();
    await sameTeam.up();
    await tester.pumpAndSettle();
    expect(_teams(container), same(teams));

    // Touch drags after a long press.
    final touch = await tester.startGesture(
      tester.getCenter(find.text(first.name)),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await touch.moveTo(tester.getCenter(find.text(second.name).first));
    await tester.pump();
    await touch.up();
    await tester.pumpAndSettle();
    teams = _teams(container);
    expect(teams[0].players.first.id, first.id);
    expect(teams[1].players.first.id, second.id);
  });

  testWidgets('Tapping still swaps players', (tester) async {
    final container = await _pumpApp(tester, size: const Size(1280, 800));
    await _generateAndOpenTeams(tester);
    final original = _teams(container);
    final first = original[0].players.first;
    final second = original[1].players.first;

    await tester.tap(find.text(first.name));
    await tester.pumpAndSettle();
    expect(container.read(teamSwapControllerProvider), first.id);
    await tester.tap(find.text(second.name));
    await tester.pumpAndSettle();
    final teams = _teams(container);
    expect(teams[0].players.first.id, second.id);
    expect(teams[1].players.first.id, first.id);
  });

  testWidgets('Compact windows with large text do not overflow', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(360, 720), textScale: 2);
    await tester.tap(find.text('Teams'));
    await tester.pumpAndSettle();
    expect(find.text('No teams generated'), findsOneWidget);
    expect(find.text('Open generator'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _generateAndOpenTeams(tester);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Team B'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });
}
