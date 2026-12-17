import 'package:ball/src/shared/data/match_history_repository_provider.dart';
import 'package:ball/src/shared/data/sample_match_history_repository.dart';
import 'package:ball/src/app/app.dart';
import 'package:ball/src/shared/data/player_pool_repository_provider.dart';
import 'package:ball/src/shared/data/sample_player_pool_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _openGenerator(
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
  await tester.tap(find.text('Generator'));
  await tester.pumpAndSettle();
}

IconButton _stepButton(WidgetTester tester, String tooltip) =>
    tester.widget<IconButton>(
      find.ancestor(
        of: find.byTooltip(tooltip),
        matching: find.byType(IconButton),
      ),
    );

void main() {
  testWidgets('Expanded windows show settings beside the teams', (
    tester,
  ) async {
    await _openGenerator(tester, size: const Size(1280, 800));
    expect(find.text('Generated teams will appear here.'), findsOneWidget);

    await tester.tap(find.text('Generate balanced teams'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Generated teams will appear here.'), findsNothing);

    final settings = tester.getTopLeft(find.text('Match format'));
    final teamA = tester.getTopLeft(find.text('Team A'));
    final teamB = tester.getTopLeft(find.text('Team B'));
    // The teams pane sits to the right of the settings pane, not below it.
    expect(teamA.dx, greaterThan(settings.dx + 300));
    expect(teamA.dy, lessThan(300));
    // There is room for both teams side by side.
    expect(teamB.dx, greaterThan(teamA.dx));
    expect(teamB.dy, teamA.dy);
  });

  testWidgets('Stepper buttons change the match format', (tester) async {
    await _openGenerator(tester);
    expect(find.text('12 playing · 10 minimum'), findsOneWidget);
    expect(_stepButton(tester, 'Fewer teams').onPressed, isNull);

    await tester.tap(find.byTooltip('More teams'));
    await tester.pump();
    expect(find.widgetWithText(TextField, '3'), findsOneWidget);
    expect(find.text('Needs 15 players but only 12 are playing'), findsOne);

    await tester.tap(find.byTooltip('Fewer players per team'));
    await tester.pump();
    expect(find.widgetWithText(TextField, '4'), findsOneWidget);
    expect(find.text('12 playing · 12 minimum'), findsOneWidget);
    expect(_stepButton(tester, 'Fewer teams').onPressed, isNotNull);

    await tester.tap(find.byTooltip('Fewer teams'));
    await tester.tap(find.byTooltip('More players per team'));
    await tester.tap(find.byTooltip('More players per team'));
    await tester.pump();
    expect(find.widgetWithText(TextField, '2'), findsOneWidget);
    expect(find.widgetWithText(TextField, '6'), findsOneWidget);
    expect(find.text('12 playing · 12 minimum'), findsOneWidget);

    // Steps from an empty field start at the minimum.
    await tester.enterText(find.widgetWithText(TextField, '6'), '');
    await tester.pump();
    expect(find.text('Enter a whole number'), findsOneWidget);
    await tester.tap(find.byTooltip('More players per team'));
    await tester.pump();
    expect(find.widgetWithText(TextField, '1'), findsOneWidget);
    expect(find.text('Enter a whole number'), findsNothing);
  });

  testWidgets('Compact windows with large text do not overflow', (
    tester,
  ) async {
    await _openGenerator(tester, size: const Size(360, 720), textScale: 2);
    expect(tester.takeException(), isNull);
    // The fields stack rather than squeezing side by side.
    final teams = tester.getTopLeft(find.widgetWithText(TextField, '2'));
    final perTeam = tester.getTopLeft(find.widgetWithText(TextField, '5'));
    expect(perTeam.dy, greaterThan(teams.dy));

    await tester.ensureVisible(find.text('Generate balanced teams'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate balanced teams'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // The new teams are scrolled into view rather than left below the fold.
    final shareTop = tester.getTopLeft(find.text('Share teams')).dy;
    expect(shareTop, lessThan(720));
    expect(shareTop, greaterThan(0));

    await tester.scrollUntilVisible(
      find.text('Team B'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });
}
