import 'package:ball/src/shared/data/match_history_repository_provider.dart';
import 'package:ball/src/shared/data/sample_match_history_repository.dart';
import 'package:ball/src/app/app.dart';
import 'package:ball/src/core/router/router.dart';
import 'package:ball/src/core/theme/app_colors.dart';
import 'package:ball/src/features/home/presentation/widgets/bottom_navigation.dart';
import 'package:ball/src/shared/data/player_pool_repository_provider.dart';
import 'package:ball/src/shared/data/sample_player_pool_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpApp(WidgetTester tester, {Size? size}) async {
  if (size != null) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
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
}

GoRouter _router(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(BallApp)))
        .read(appRouterProvider);

String _location(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.toString();

void main() {
  testWidgets('Compact windows use a bottom navigation bar', (tester) async {
    await _pumpApp(tester, size: const Size(400, 800));
    expect(find.byType(BottomNavigation), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('Medium windows use a rail with labels', (tester) async {
    await _pumpApp(tester, size: const Size(700, 900));
    expect(find.byType(BottomNavigation), findsNothing);
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isFalse);
    expect(rail.labelType, NavigationRailLabelType.all);
  });

  testWidgets('Expanded windows use an extended rail', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800));
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
      isTrue,
    );
  });

  testWidgets('Each tab has its own URL and header title', (tester) async {
    await _pumpApp(tester);
    final router = _router(tester);
    expect(_location(router), '/pool');
    expect(find.text('Player Pool'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);

    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();
    expect(_location(router), '/generator');
    expect(find.text('Team Generator'), findsOneWidget);
    // Adding players only belongs on the pool tab.
    expect(find.text('Add'), findsNothing);

    router.go('/teams');
    await tester.pumpAndSettle();
    expect(find.text('Generated Teams'), findsOneWidget);
    expect(find.text('No teams generated'), findsOneWidget);
  });

  testWidgets('The root URL opens the pool tab', (tester) async {
    await _pumpApp(tester);
    final router = _router(tester);
    router.go('/teams');
    await tester.pumpAndSettle();
    router.go('/');
    await tester.pumpAndSettle();
    expect(_location(router), '/pool');
  });

  testWidgets('Dark mode uses the dark palette', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await _pumpApp(tester);
    final context = tester.element(find.text('Player Pool'));
    expect(AppColors.of(context).background, AppColors.dark.background);
    expect(Theme.of(context).colorScheme.primary, AppColors.dark.primary);
  });

  testWidgets('Material components use the brand colour', (tester) async {
    await _pumpApp(tester);
    final context = tester.element(find.text('Player Pool'));
    expect(Theme.of(context).colorScheme.primary, AppColors.light.primary);
  });

  testWidgets('Hidden tabs cannot keep keyboard focus', (tester) async {
    await _pumpApp(tester);
    // The pool's search field, found even while its tab is hidden.
    bool searchFocused() => tester
        .widget<EditableText>(
          find.byType(EditableText, skipOffstage: false).first,
        )
        .focusNode
        .hasFocus;

    // Focus the pool's search with its shortcut.
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.pumpAndSettle();
    expect(searchFocused(), isTrue);

    // The pool tab is now hidden, so its search must give up focus and
    // further typing must not reach it.
    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();
    expect(searchFocused(), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.pumpAndSettle();
    expect(searchFocused(), isFalse);
  });
}
