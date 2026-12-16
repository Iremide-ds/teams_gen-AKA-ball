import 'package:ball/src/app/app.dart';
import 'package:ball/src/core/router/router.dart';
import 'package:ball/src/shared/data/match_history_repository.dart';
import 'package:ball/src/shared/data/match_history_repository_provider.dart';
import 'package:ball/src/shared/data/player_pool_repository_provider.dart';
import 'package:ball/src/shared/data/sample_match_history_repository.dart';
import 'package:ball/src/shared/data/sample_player_pool_repository.dart';
import 'package:ball/src/shared/models/match_record.dart';
import 'package:ball/src/shared/state/match_history_controller.dart';
import 'package:ball/src/shared/state/players_controller.dart';
import 'package:ball/src/shared/widgets/outlined_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<ProviderContainer> _pumpApp(
  WidgetTester tester, {
  MatchHistoryRepository? history,
  Size size = const Size(400, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        playerPoolRepositoryProvider.overrideWithValue(
          SamplePlayerPoolRepository(),
        ),
        matchHistoryRepositoryProvider.overrideWithValue(
          history ?? SampleMatchHistoryRepository(withSampleMatches: false),
        ),
      ],
      child: const BallApp(),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(BallApp)));
}

Future<void> _openHistory(WidgetTester tester) async {
  await tester.tap(find.text('History'));
  await tester.pumpAndSettle();
}

/// The history card for the player called [name].
Finder _cardOf(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(OutlinedCard));

void main() {
  testWidgets('With no matches the history tab points to the teams tab', (
    tester,
  ) async {
    final container = await _pumpApp(tester);
    await _openHistory(tester);
    expect(find.text('Match History'), findsOneWidget);
    expect(find.text('No matches recorded'), findsOneWidget);

    await tester.tap(find.text('Open teams'));
    await tester.pumpAndSettle();
    expect(
      container
          .read(appRouterProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .toString(),
      '/teams',
    );
  });

  testWidgets('A result recorded from the teams tab appears in history', (
    tester,
  ) async {
    final container = await _pumpApp(tester);
    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Generate balanced teams'));
    await tester.tap(find.text('Generate balanced teams'));
    await tester.pumpAndSettle();
    // Results are recorded from the teams tab, not the generator.
    expect(find.text('Record result'), findsNothing);

    await tester.tap(find.text('Teams'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Record result'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Raise Team A score'));
    await tester.tap(find.byTooltip('Raise Team A score'));
    await tester.tap(find.byTooltip('Raise Team B score'));
    await tester.pump();
    await tester.tap(find.text('Save result'));
    await tester.pumpAndSettle();
    expect(find.text('Result saved to match history.'), findsOneWidget);

    final match = container
        .read(matchHistoryControllerProvider)
        .requireValue
        .single;
    expect(match.teams.map((team) => team.score), [2, 1]);
    expect(match.outcomeFor(0), MatchOutcome.win);
    expect(match.teams.expand((team) => team.players), hasLength(12));

    await _openHistory(tester);
    expect(find.text('No matches recorded'), findsNothing);
    expect(find.text('1 played · 1W 0D 0L'), findsWidgets);
    expect(find.text('1 played · 0W 0D 1L'), findsWidgets);
    expect(find.text('No matches yet'), findsWidgets);
  });

  testWidgets('A cleared score cannot be saved', (tester) async {
    final container = await _pumpApp(tester);
    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Generate balanced teams'));
    await tester.tap(find.text('Generate balanced teams'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teams'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Record result'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Team A'), '');
    await tester.pump();
    expect(find.text('Enter a score'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Save result'),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(
      await container.read(matchHistoryControllerProvider.future),
      isEmpty,
    );
  });

  testWidgets('Compact windows switch between players and matches', (
    tester,
  ) async {
    final container = await _pumpApp(
      tester,
      history: SampleMatchHistoryRepository(now: DateTime(2026, 12, 16)),
    );
    await _openHistory(tester);
    // Marcus played all four sample matches: W D W L.
    expect(find.text('Marcus Bell'), findsOneWidget);
    expect(
      find.descendant(
        of: _cardOf('Marcus Bell'),
        matching: find.text('4 played · 2W 1D 1L'),
      ),
      findsOneWidget,
    );
    expect(find.text('Wed 9 Dec 2026'), findsNothing);

    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();
    expect(find.text('Wed 9 Dec 2026'), findsOneWidget);
    expect(find.byTooltip('Delete match'), findsNWidgets(4));

    await tester.tap(find.byTooltip('Delete match').first);
    await tester.pumpAndSettle();
    expect(find.text('Delete this match?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Wed 9 Dec 2026'), findsNothing);
    expect(
      container.read(matchHistoryControllerProvider).requireValue,
      hasLength(3),
    );
  });

  testWidgets('Compact windows with large text do not overflow', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final history = SampleMatchHistoryRepository(now: DateTime(2026, 12, 16));
    final players = SamplePlayerPoolRepository.initialPlayers;
    // Enough wins for a suggestion banner to show.
    for (var day = 1; day <= 5; day++) {
      await history.recordMatch(
        playedAt: DateTime(2026, 12, day),
        teams: [
          MatchTeamResult(
            name: 'Team A',
            score: 1,
            players: [.fromPlayer(players[1])],
          ),
          MatchTeamResult(
            name: 'Team B',
            score: 0,
            players: [.fromPlayer(players[2])],
          ),
        ],
      );
    }
    await _pumpApp(tester, history: history, size: const Size(360, 720));
    await _openHistory(tester);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Results suggest'), findsWidgets);
    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Expanded windows show players and matches side by side', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      history: SampleMatchHistoryRepository(now: DateTime(2026, 12, 16)),
      size: const Size(1280, 800),
    );
    await _openHistory(tester);
    expect(tester.takeException(), isNull);
    expect(find.byWidgetPredicate((w) => w is SegmentedButton), findsNothing);
    final players = tester.getTopLeft(find.text('Players'));
    final matches = tester.getTopLeft(find.text('Matches'));
    expect(matches.dx, greaterThan(players.dx));
    expect(matches.dy, players.dy);
    expect(find.text('Wed 9 Dec 2026'), findsOneWidget);
  });

  testWidgets('Applying a suggested rating updates the player', (tester) async {
    final history = SampleMatchHistoryRepository(withSampleMatches: false);
    final players = SamplePlayerPoolRepository.initialPlayers;
    // Tariq (rated 4) wins five even matches in a row.
    for (var day = 1; day <= 5; day++) {
      await history.recordMatch(
        playedAt: DateTime(2026, 12, day),
        teams: [
          MatchTeamResult(
            name: 'Team A',
            score: 1,
            players: [.fromPlayer(players[1]), .fromPlayer(players[3])],
          ),
          MatchTeamResult(
            name: 'Team B',
            score: 0,
            players: [.fromPlayer(players[2]), .fromPlayer(players[6])],
          ),
        ],
      );
    }
    final container = await _pumpApp(tester, history: history);
    await _openHistory(tester);
    const suggestion = 'Results suggest 5/5 (now 4/5), from 5 matches';
    // Owen, Tariq's teammate, won the same matches.
    expect(find.text(suggestion), findsNWidgets(2));
    // Their opponents lost them all.
    expect(
      find.text('Results suggest 3/5 (now 4/5), from 5 matches'),
      findsNWidgets(2),
    );

    final apply = find.descendant(
      of: _cardOf('Tariq Mensah'),
      matching: find.text('Apply'),
    );
    await tester.ensureVisible(apply);
    await tester.tap(apply);
    await tester.pumpAndSettle();
    final tariq = container
        .read(playersControllerProvider)
        .requireValue
        .singleWhere((player) => player.id == players[1].id);
    expect(tariq.rating, 5);
    expect(find.text("Tariq Mensah's rating is now 5/5."), findsOneWidget);
    // At the new rating, earlier results no longer count.
    expect(find.text(suggestion), findsOneWidget);
    expect(
      find.descendant(
        of: _cardOf('Tariq Mensah'),
        matching: find.text('Apply'),
      ),
      findsNothing,
    );
  });
}
