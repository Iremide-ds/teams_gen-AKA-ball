import 'package:ball/src/shared/data/match_history_repository_provider.dart';
import 'package:ball/src/shared/data/sample_match_history_repository.dart';
import 'package:ball/src/app/app.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/player_card.dart';
import 'package:ball/src/features/player_pool/presentation/widgets/squad_card.dart';
import 'package:ball/src/shared/data/player_pool_repository_provider.dart';
import 'package:ball/src/shared/data/sample_player_pool_repository.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _compact = Size(400, 800);
const _expanded = Size(1280, 800);

Future<void> _pumpPool(
  WidgetTester tester, {
  required Size size,
  double textScale = 1,
  SamplePlayerPoolRepository? repository,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        playerPoolRepositoryProvider.overrideWithValue(
          repository ?? SamplePlayerPoolRepository(),
        ),
        matchHistoryRepositoryProvider.overrideWithValue(
          SampleMatchHistoryRepository(withSampleMatches: false),
        ),
      ],
      child: const BallApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Rect _cardRect(WidgetTester tester, int index) =>
    tester.getRect(find.byType(PlayerCard).at(index));

void main() {
  testWidgets('Compact windows show one column of players', (tester) async {
    await _pumpPool(tester, size: _compact);

    expect(tester.takeException(), isNull);
    expect(find.text('12 of 16 playing'), findsOneWidget);
    final first = _cardRect(tester, 0);
    final second = _cardRect(tester, 1);
    expect(second.left, first.left);
    expect(second.top, greaterThan(first.bottom));
    // The squad card sits above the list rather than beside it.
    expect(tester.getRect(find.byType(SquadCard)).bottom, lessThan(first.top));
  });

  testWidgets('Medium windows show players in two columns', (tester) async {
    await _pumpPool(tester, size: const Size(800, 600));

    expect(tester.takeException(), isNull);
    final first = _cardRect(tester, 0);
    final second = _cardRect(tester, 1);
    expect(second.top, first.top);
    expect(second.left, greaterThan(first.right));
  });

  testWidgets('Expanded windows show filters beside a grid of players', (
    tester,
  ) async {
    await _pumpPool(tester, size: _expanded);

    expect(tester.takeException(), isNull);
    final squad = tester.getRect(find.byType(SquadCard));
    final first = _cardRect(tester, 0);
    final second = _cardRect(tester, 1);
    expect(first.left, greaterThan(squad.right));
    expect(first.top, lessThan(squad.bottom));
    expect(second.top, first.top);
    expect(second.left, greaterThan(first.right));
    // Every filter chip is visible without scrolling sideways.
    expect(find.text('All (16)').hitTestable(), findsOneWidget);
    expect(find.text('Resting (4)').hitTestable(), findsOneWidget);
  });

  testWidgets('Large text on a compact window does not overflow', (
    tester,
  ) async {
    await _pumpPool(tester, size: _compact, textScale: 2);
    expect(tester.takeException(), isNull);

    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, -3000),
      3000,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Tommy Lee'), findsOneWidget);
  });

  testWidgets('Large text on an expanded window does not overflow', (
    tester,
  ) async {
    await _pumpPool(tester, size: _expanded, textScale: 1.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Clear filters restores every player after an empty search', (
    tester,
  ) async {
    await _pumpPool(tester, size: _compact);

    await tester.ensureVisible(find.text('Resting (4)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resting (4)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'nobody');
    await tester.pumpAndSettle();
    expect(find.text('No players match'), findsOneWidget);
    expect(find.byType(PlayerCard), findsNothing);
    expect(find.byTooltip('Clear search'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('No players match'), findsNothing);
    expect(find.text('Marcus Bell'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(find.byTooltip('Clear search'), findsNothing);
  });

  testWidgets('The clear button empties the search', (tester) async {
    await _pumpPool(tester, size: _compact);

    await tester.enterText(find.byType(TextField), 'Marcus');
    await tester.pumpAndSettle();
    expect(find.byType(PlayerCard), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.byType(PlayerCard), findsWidgets);
    expect(find.text('Tariq Mensah'), findsOneWidget);
  });

  testWidgets('An empty pool invites adding players', (tester) async {
    await _pumpPool(tester, size: _compact, repository: _EmptyRepository());

    expect(find.text('0 of 0 playing'), findsOneWidget);
    expect(find.text('No players yet'), findsOneWidget);
    expect(find.text('Clear filters'), findsNothing);
  });

  testWidgets('Slash focuses the search', (tester) async {
    await _pumpPool(tester, size: _expanded);
    final field = find.byType(EditableText);
    expect(tester.widget<EditableText>(field).focusNode.hasFocus, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.pump();
    expect(tester.widget<EditableText>(field).focusNode.hasFocus, isTrue);
  });

  testWidgets('Player details open as a dialog on wide windows', (
    tester,
  ) async {
    await _pumpPool(tester, size: _expanded);

    await tester.tap(find.text('Marcus Bell'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Edit player'), findsOneWidget);
    expect(find.text('Behaviours'), findsOneWidget);
  });

  testWidgets('Player details open as a bottom sheet on compact windows', (
    tester,
  ) async {
    await _pumpPool(tester, size: _compact);

    await tester.tap(find.text('Marcus Bell'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Edit player'), findsOneWidget);
  });

  testWidgets('Tapping beside the playing toggle toggles the player', (
    tester,
  ) async {
    await _pumpPool(tester, size: _compact);

    final card = _cardRect(tester, 0);
    // Inside the toggle's touch target but outside the visible circle.
    await tester.tapAt(card.centerLeft + const Offset(4, 0));
    await tester.pumpAndSettle();
    expect(find.text('11 of 16 playing'), findsOneWidget);
    expect(find.text('Edit player'), findsNothing);
  });
}

class _EmptyRepository extends SamplePlayerPoolRepository {
  @override
  Future<List<Player>> loadPlayers() async => const [];
}
