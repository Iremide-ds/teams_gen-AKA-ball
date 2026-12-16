import 'package:ball/src/shared/data/match_history_repository_provider.dart';
import 'package:ball/src/shared/data/sample_match_history_repository.dart';

import 'dart:async';

import 'package:ball/src/app/app.dart';
import 'package:ball/src/core/data/enums/app_environment.dart';
import 'package:ball/src/core/router/router.dart';
import 'package:ball/src/core/state/environment_provider.dart';
import 'package:ball/src/core/theme/app_colors.dart';
import 'package:ball/src/features/home/presentation/pages/credits_screen.dart';
import 'package:ball/src/core/theme/app_theme.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/player_card.dart';
import 'package:ball/src/shared/data/sample_player_pool_repository.dart';
import 'package:ball/src/shared/data/app_database.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_mentality.dart';
import 'package:ball/src/shared/models/player_details.dart';
import 'package:ball/src/shared/models/player_position.dart';
import 'package:ball/src/shared/widgets/loading_overlay.dart';
import 'package:ball/src/shared/state/app_database_provider.dart';
import 'package:ball/src/shared/state/generated_teams_controller.dart';
import 'package:ball/src/shared/data/player_pool_repository_provider.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() {
  testWidgets('Global overlay blocks input while a save is in progress', (
    tester,
  ) async {
    final repository = _SlowSaveRepository();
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
    expect(find.byType(LoadingOverlay), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    final checkbox = find.descendant(
      of: find.byType(PlayerCard).first,
      matching: find.byType(InkWell),
    );
    await tester.tap(checkbox.last);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(ModalBarrier), findsWidgets);

    repository.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('11 of 16 playing'), findsOneWidget);
  });

  testWidgets('Player loading blocks edits until players are available', (
    tester,
  ) async {
    final repository = _DelayedRepository();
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
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Add'));
    await tester.pump();
    expect(find.text('Add player'), findsNothing);

    repository.complete();
    await tester.pumpAndSettle();
    expect(find.text('12 of 16 playing'), findsOneWidget);
  });

  testWidgets('A player loading failure can be retried', (tester) async {
    final repository = _FailOnceRepository();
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
    expect(
      find.text('Unable to load player data. Please try again.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Add'));
    await tester.pump();
    expect(find.text('Add player'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('12 of 16 playing'), findsOneWidget);
  });

  testWidgets('Player pool screen renders', (WidgetTester tester) async {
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

    expect(find.text('Player Pool'), findsOneWidget);
    expect(find.text('12 of 16 playing'), findsOneWidget);
    expect(find.text('Marcus Bell'), findsOneWidget);
  });

  testWidgets('Credits opens separately and keeps the Add player action', (
    tester,
  ) async {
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
    await tester.tap(find.byTooltip('Credits'));
    await tester.pumpAndSettle();
    expect(find.text('MEET THE CREW'), findsOneWidget);
    expect(find.text('THE MANAGER'), findsOneWidget);
    expect(find.text('Developer'), findsOneWidget);
    expect(find.text('ASSISTANT COACH'), findsOneWidget);
    expect(find.text('Coding agent'), findsOneWidget);
    expect(find.text('Player Pool'), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Player Pool'), findsOneWidget);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('New player'), findsOneWidget);
  });

  testWidgets('Credits direct route returns to the player pool', (
    tester,
  ) async {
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
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BallApp)),
    );
    container.read(appRouterProvider).go('/credits');
    await tester.pumpAndSettle();
    expect(find.text('Credits'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Player Pool'), findsOneWidget);
  });

  testWidgets('Credits remain readable on a small screen with larger text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CreditsContent())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ire'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Claude and Copilot'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Coding agent'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Made for match day'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Made for match day'), findsOneWidget);
  });

  testWidgets('Player pool uses the installed color extension', (tester) async {
    final repository = SamplePlayerPoolRepository();
    final colors = AppColors.light.copyWith(
      background: Colors.orange,
      primary: Colors.blue,
      onSurface: Colors.red,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playerPoolRepositoryProvider.overrideWithValue(repository),
          matchHistoryRepositoryProvider.overrideWithValue(
            SampleMatchHistoryRepository(withSampleMatches: false),
          ),
          appThemeProvider.overrideWithValue(ThemeData(extensions: [colors])),
        ],
        child: const BallApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      Colors.orange,
    );
    expect(
      tester.widget<Text>(find.text('Marcus Bell')).style?.color,
      Colors.red,
    );
    expect(tester.widget<Icon>(find.byIcon(Icons.groups)).color, Colors.blue);

    await tester.tap(find.text('Marcus Bell'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('The Winner').last).style?.color,
      Colors.blue,
    );

    Navigator.of(tester.element(find.text('Behaviours'))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('Match format')).style?.color,
      Colors.red,
    );
  });

  testWidgets('Tabs share generated teams and player selection', (
    tester,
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

    await tester.tap(find.text('Teams'));
    await tester.pumpAndSettle();
    expect(find.text('No teams generated'), findsOneWidget);

    await tester.tap(find.text('Open generator'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '5'), findsOneWidget);
    expect(find.widgetWithText(TextField, '2'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, '5'), '6');
    await tester.pump();
    await tester.tap(find.text('Generate balanced teams'));
    await tester.pumpAndSettle();
    expect(find.text('Team A'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Team B'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Team B'), findsOneWidget);

    await tester.tap(find.text('Teams'));
    await tester.pumpAndSettle();
    expect(find.text('Team A'), findsOneWidget);
    expect(find.text('Team B'), findsOneWidget);

    await tester.tap(find.text('Pool'));
    await tester.pumpAndSettle();
    final checkbox = find.descendant(
      of: find.byType(PlayerCard).first,
      matching: find.byType(InkWell),
    );
    await tester.tap(checkbox.last);
    await tester.pumpAndSettle();
    expect(find.text('11 of 16 playing'), findsOneWidget);

    await tester.tap(find.text('Teams'));
    await tester.pumpAndSettle();
    expect(find.text('No teams generated'), findsOneWidget);
    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();
    expect(find.text('11 playing · 12 minimum'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, '6'), '5');
    await tester.pump();
    expect(find.text('11 playing · 10 minimum'), findsOneWidget);
    await tester.tap(find.text('Generate balanced teams'));
    await tester.pumpAndSettle();
    expect(find.text('Team A'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Team B'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Team B'), findsOneWidget);
  });

  testWidgets('Shares the complete roster from both team views', (
    tester,
  ) async {
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    final calls = <MethodCall>[];
    final firstShare = Completer<String?>();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) {
          calls.add(call);
          if (calls.length == 1) return firstShare.future;
          return Future.value('dev.fluttercommunity.plus/share/dismissed');
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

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
    await tester.tap(find.text('Teams'));
    await tester.pumpAndSettle();
    expect(find.text('Share teams'), findsNothing);
    await tester.tap(find.text('Open generator'));
    await tester.pumpAndSettle();
    expect(find.text('Share teams'), findsNothing);
    await tester.tap(find.text('Generate balanced teams'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(BallApp)),
    );
    final teams = container.read(generatedTeamsControllerProvider);
    final expected = teams
        .map(
          (team) =>
              '${team.name}\n${team.players.map((player) => '- ${player.name}').join('\n')}',
        )
        .join('\n\n');
    await tester.tap(find.text('Share teams'));
    await tester.pump();
    expect(calls, hasLength(1));
    expect(calls.single.method, 'share');
    expect(calls.single.arguments['text'], expected);
    expect(calls.single.arguments['originWidth'], greaterThan(0));
    expect(calls.single.arguments['originHeight'], greaterThan(0));
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Share teams'),
          )
          .onPressed,
      isNull,
    );
    firstShare.complete('dev.fluttercommunity.plus/share/dismissed');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teams'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share teams'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(2));
    expect(calls.last.arguments['text'], expected);
  });

  testWidgets('Swaps players across tabs and shares the updated roster', (
    tester,
  ) async {
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return 'dev.fluttercommunity.plus/share/dismissed';
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });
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
    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate balanced teams'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BallApp)),
    );
    final original = container.read(generatedTeamsControllerProvider);
    final first = original[0].players.first;
    final second = original[1].players.first;

    await tester.tap(find.text('Teams'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(first.name),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(first.name));
    await tester.pumpAndSettle();
    expect(container.read(teamSwapControllerProvider), first.id);

    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();
    expect(
      find.text('Select a player on another team, or tap again to cancel.'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text(second.name),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(second.name));
    await tester.pumpAndSettle();
    final swapped = container.read(generatedTeamsControllerProvider);
    expect(swapped[0].players.first.id, second.id);
    expect(swapped[1].players.first.id, first.id);
    expect(
      swapped.map((team) => team.players.length),
      original.map((team) => team.players.length),
    );
    expect(container.read(teamSwapControllerProvider), isNull);

    await tester.tap(find.text('Teams'));
    await tester.pumpAndSettle();
    // Tabs keep their scroll position, so the Teams tab is still scrolled
    // down to the first player.
    await tester.scrollUntilVisible(
      find.text('Share teams'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share teams'));
    await tester.pumpAndSettle();
    final text = calls.single.arguments['text'] as String;
    final sections = text.split('\n\n');
    expect(sections[0], contains('- ${second.name}'));
    expect(sections[0], isNot(contains('- ${first.name}')));
    expect(sections[1], contains('- ${first.name}'));
    expect(sections[1], isNot(contains('- ${second.name}')));
  });

  testWidgets('Reports failures opening the share sheet', (tester) async {
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          throw PlatformException(code: 'share_failed');
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });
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
    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate balanced teams'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share teams'));
    await tester.pumpAndSettle();
    expect(
      find.text('Unable to share teams. Please try again.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Share teams'),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('Generator inputs are validated before generating', (
    tester,
  ) async {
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
    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();

    final generate = find.widgetWithText(
      ElevatedButton,
      'Generate balanced teams',
    );
    bool enabled() => tester.widget<ElevatedButton>(generate).onPressed != null;
    final perTeam = find.widgetWithText(TextField, '5');
    final teams = find.widgetWithText(TextField, '2');
    expect(enabled(), isTrue);

    await tester.enterText(perTeam, '7');
    await tester.pump();
    expect(
      find.text('Needs 14 players but only 12 are playing'),
      findsOneWidget,
    );
    expect(enabled(), isFalse);

    await tester.enterText(find.widgetWithText(TextField, '7'), '0');
    await tester.pump();
    expect(find.text('Must be at least 1'), findsOneWidget);
    expect(enabled(), isFalse);

    await tester.enterText(find.widgetWithText(TextField, '0'), '');
    await tester.pump();
    expect(find.text('Enter a whole number'), findsOneWidget);
    expect(enabled(), isFalse);

    await tester.enterText(find.widgetWithText(TextField, ''), '4');
    await tester.enterText(teams, '1');
    await tester.pump();
    expect(find.text('Must be at least 2'), findsOneWidget);
    expect(enabled(), isFalse);

    await tester.enterText(find.widgetWithText(TextField, '1'), '3');
    await tester.pump();
    expect(find.text('12 playing · 12 minimum'), findsOneWidget);
    expect(enabled(), isTrue);
    await tester.tap(generate);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Team C'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Team C'), findsOneWidget);
  });

  testWidgets('A live player can be created from an empty pool', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          environmentProvider.overrideWithValue(AppEnvironment.live),
          appDatabaseProvider.overrideWithValue(database),
        ],
        child: const BallApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0 of 0 playing'), findsOneWidget);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('New player'), findsOneWidget);
    await tester.tap(find.text('Add player').last);
    await tester.pumpAndSettle();
    expect(find.text('Enter a player name'), findsOneWidget);
    expect(find.text('Select at least one position'), findsOneWidget);
    final list = find.byType(Scrollable).first;
    final defender = find.widgetWithText(FilterChip, 'Defender');
    await tester.scrollUntilVisible(defender, 100, scrollable: list);
    await tester.tap(defender);
    await tester.pumpAndSettle();
    final striker = find.widgetWithText(FilterChip, 'Striker');
    await tester.scrollUntilVisible(striker, 100, scrollable: list);
    await tester.tap(striker);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'The Neutral'))
          .selected,
      isTrue,
    );
    final showman = find.widgetWithText(ChoiceChip, 'The Showman');
    await tester.scrollUntilVisible(showman, 100, scrollable: list);
    await tester.tap(showman);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('Loves dribbling'),
      100,
      scrollable: list,
    );
    expect(find.textContaining('Loves dribbling'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Name'),
      -100,
      scrollable: list,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Live Player',
    );
    await tester.tap(find.text('Add player').last);
    await tester.pumpAndSettle();

    expect(find.text('1 of 1 playing'), findsOneWidget);
    expect(find.text('Live Player'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BallApp)),
    );
    expect(
      (await container.read(playerPoolRepositoryProvider).loadPlayers())
          .single
          .name,
      'Live Player',
    );
    expect(
      (await container.read(playerPoolRepositoryProvider).loadPlayers())
          .single
          .positions,
      {PlayerPosition.defender, PlayerPosition.striker},
    );
    await tester.tap(find.text('Live Player'));
    await tester.pumpAndSettle();
    expect(find.text('Defender, Striker'), findsOneWidget);

    await tester.tap(find.text('Edit player'));
    await tester.pumpAndSettle();
    expect(find.text('Save changes'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Live Player'), findsOneWidget);
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Defender'))
          .selected,
      isTrue,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Live Player'),
      'Edited Player',
    );
    await tester.tap(find.text('3/5'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5/5').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Defender'));
    final neutral = find.widgetWithText(ChoiceChip, 'The Neutral');
    await tester.scrollUntilVisible(neutral, 100, scrollable: list);
    await tester.pumpAndSettle();
    await tester.tap(neutral);
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Edited Player'), findsOneWidget);
    final updated =
        (await container.read(playerPoolRepositoryProvider).loadPlayers())
            .single;
    expect(updated.name, 'Edited Player');
    expect(updated.positions, {PlayerPosition.striker});
    expect(updated.rating, 5);
    expect(updated.mentality.id, PlayerMentalityId.neutral);
  });

  testWidgets('A failed edit reports an error and keeps the original player', (
    tester,
  ) async {
    final repository = _FailingEditRepository();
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
    await tester.tap(find.text('Marcus Bell'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit player'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Marcus Bell'),
      'Changed',
    );
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(
      find.text('Unable to save player. Please try again.'),
      findsOneWidget,
    );
    expect((await repository.loadPlayers()).first.name, 'Marcus Bell');
    expect(find.text('Save changes'), findsOneWidget);
  });

  testWidgets('Editing validates fields and cancelling keeps the player', (
    tester,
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
    await tester.tap(find.text('Marcus Bell'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit player'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Marcus Bell'),
      '',
    );
    await tester.tap(find.widgetWithText(FilterChip, 'Goalkeeper'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a player name'), findsOneWidget);
    expect(find.text('Select at least one position'), findsOneWidget);
    expect((await repository.loadPlayers()).first.name, 'Marcus Bell');
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Marcus Bell'), findsOneWidget);
  });

  testWidgets('Failed player updates are reported without changing selection', (
    tester,
  ) async {
    final repository = _FailingRepository();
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
    final checkbox = find.descendant(
      of: find.byType(PlayerCard).first,
      matching: find.byType(InkWell),
    );
    await tester.tap(checkbox.last);
    await tester.pumpAndSettle();
    expect(find.text('12 of 16 playing'), findsOneWidget);
    expect(
      find.text('Unable to update players. Please try again.'),
      findsOneWidget,
    );
  });

  test('AppColors interpolates palette values', () {
    final end = AppColors.light.copyWith(
      primary: Colors.blue,
      background: Colors.red,
    );
    final result = AppColors.light.lerp(end, 0.5);

    expect(
      result.primary,
      Color.lerp(AppColors.light.primary, Colors.blue, 0.5),
    );
    expect(
      result.background,
      Color.lerp(AppColors.light.background, Colors.red, 0.5),
    );
    expect(result.onSurface, AppColors.light.onSurface);
  });
}

class _FailingRepository extends SamplePlayerPoolRepository {
  @override
  Future<void> setPlaying(int id, bool playing) async {
    throw StateError('Database write failed');
  }
}

class _FailingEditRepository extends SamplePlayerPoolRepository {
  @override
  Future<void> updatePlayer(int id, PlayerDetails details) async {
    throw StateError('Database write failed');
  }
}

class _DelayedRepository extends SamplePlayerPoolRepository {
  final _loaded = Completer<void>();

  void complete() => _loaded.complete();

  @override
  Future<List<Player>> loadPlayers() async {
    await _loaded.future;
    return super.loadPlayers();
  }
}

class _FailOnceRepository extends SamplePlayerPoolRepository {
  bool _fail = true;

  @override
  Future<List<Player>> loadPlayers() async {
    if (_fail) {
      _fail = false;
      throw StateError('Database read failed');
    }
    return super.loadPlayers();
  }
}

class _SlowSaveRepository extends SamplePlayerPoolRepository {
  final _saved = Completer<void>();

  void complete() => _saved.complete();

  @override
  Future<void> setPlaying(int id, bool playing) async {
    await _saved.future;
    return super.setPlaying(id, playing);
  }
}
