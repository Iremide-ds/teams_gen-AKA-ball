import 'package:ball/src/core/theme/app_colors.dart';
import 'package:ball/src/core/theme/app_theme.dart';
import 'package:ball/src/shared/data/mentalities.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_position.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/widgets/record_result_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Team _team(String name, int playerId) => Team(
  name: name,
  players: [
    Player(
      id: playerId,
      name: 'Player $playerId',
      mentality: mentalities.first,
      rating: 3,
      playing: true,
      positions: {PlayerPosition.midfielder},
    ),
  ],
);

final _threeTeams = [
  _team('Team A', 1),
  _team('Team B', 2),
  _team('Team C', 3),
];

/// Opens the dialog for [teams] and returns a getter for what it closed with.
Future<MatchResultInput? Function()> _open(
  WidgetTester tester,
  List<Team> teams, {
  DateTime? playedOn,
}) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  MatchResultInput? result;
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(AppColors.light, Brightness.light),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showDialog<MatchResultInput>(
            context: context,
            builder: (_) => RecordResultDialog(
              teams: teams,
              playedOn: playedOn,
              today: DateTime(2026, 12, 16, 20, 30),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return () => result;
}

FilledButton _saveButton(WidgetTester tester) => tester.widget<FilledButton>(
  find.widgetWithText(FilledButton, 'Save result'),
);

void main() {
  testWidgets('With two teams both play and no team choice is shown', (
    tester,
  ) async {
    final result = await _open(tester, _threeTeams.take(2).toList());
    expect(find.byType(FilterChip), findsNothing);
    await tester.tap(find.byTooltip('Raise Team B score'));
    await tester.pump();
    await tester.tap(find.text('Save result'));
    await tester.pumpAndSettle();
    expect(result()?.teamIndexes, [0, 1]);
    expect(result()?.scores, [0, 1]);
  });

  testWidgets('With three teams one match of the matchday is recorded', (
    tester,
  ) async {
    final result = await _open(tester, _threeTeams);
    expect(find.byType(FilterChip), findsNWidgets(3));
    // The first two teams start chosen, and a third cannot join them.
    expect(find.byTooltip('Raise Team C score'), findsNothing);
    FilterChip chip(String name) =>
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, name));
    expect(chip('Team C').onSelected, isNull);
    expect(chip('Team A').onSelected, isNotNull);

    await tester.tap(find.widgetWithText(FilterChip, 'Team A'));
    await tester.pump();
    expect(find.text('Choose two teams.'), findsOneWidget);
    expect(_saveButton(tester).onPressed, isNull);
    expect(chip('Team C').onSelected, isNotNull);

    await tester.tap(find.widgetWithText(FilterChip, 'Team C'));
    await tester.pump();
    expect(find.byTooltip('Raise Team A score'), findsNothing);
    await tester.tap(find.byTooltip('Raise Team C score'));
    await tester.tap(find.byTooltip('Raise Team C score'));
    await tester.pump();
    await tester.tap(find.text('Save result'));
    await tester.pumpAndSettle();
    expect(result()?.teamIndexes, [1, 2]);
    expect(result()?.scores, [0, 2]);
    expect(result()?.playedAt, DateTime(2026, 12, 16, 20, 30));
  });

  testWidgets('Starts on the date of the last match recorded', (tester) async {
    final result = await _open(
      tester,
      _threeTeams,
      playedOn: DateTime(2026, 12, 12, 18),
    );
    expect(find.text('Played Sat 12 Dec 2026'), findsOneWidget);
    await tester.tap(find.text('Save result'));
    await tester.pumpAndSettle();
    expect(result()?.playedAt, DateTime(2026, 12, 12, 20, 30));
  });
}
