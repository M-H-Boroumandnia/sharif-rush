import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sharif_rush/app/game_app.dart';
import 'package:sharif_rush/game/overlays/game_over_overlay.dart';
import 'package:sharif_rush/game/overlays/hud_overlay.dart';
import 'package:sharif_rush/services/local_storage.dart';

void main() {
  testWidgets('large totals leave the hearts and pause control visible',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: HudOverlay(
                score: 12345678, coins: 123456, lives: 1, pause: () {}))));
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsNWidgets(2));
    expect(tester.getRect(find.text('12345678')).right,
        lessThan(tester.getRect(find.text('123456')).left));
    expect(tester.getRect(find.text('123456')).right,
        lessThan(tester.getRect(find.byIcon(Icons.favorite)).left));
    final button = tester.getSize(find.byType(IconButton));
    expect(button.shortestSide, greaterThanOrEqualTo(48));
  });

  for (final size in [
    const Size(320, 568),
    const Size(430, 932),
    const Size(768, 1024)
  ]) {
    testWidgets('menu, pause and explicit resume at $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(GameApp(storage: LocalStorage(prefs)));
      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();
      }

      Future<void> press(String label) async {
        await tester.tap(find.text(label));
        await settle();
      }

      double panelWidth(String label) {
        final panel = find.ancestor(
            of: find.text(label),
            matching: find.byWidgetPredicate((w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).border != null));
        return tester
            .getSize(find
                .descendant(of: panel, matching: find.byType(DecoratedBox))
                .first)
            .width;
      }

      await settle();
      final content = find.byKey(const ValueKey('menuContent'));
      final startWidth = tester.getSize(content).width;
      expect(find.byType(GameWidget), findsNothing);
      await press('Character shop');
      final shopWidth = tester.getSize(content).width;
      expect(find.byType(GameWidget), findsNothing);
      expect(startWidth, shopWidth);
      expect(shopWidth, (size.width - 24).clamp(0, 380));
      await tester.tap(find.byTooltip('Main menu'));
      await settle();
      await tester.tap(find.text('Start'));
      await tester.pump();
      expect(
          find.descendant(
              of: find.byType(HudOverlay), matching: find.text('0')),
          findsNWidgets(2));
      await tester.pump(const Duration(milliseconds: 140));
      final zoom = tester.widget<ScaleTransition>(find
          .ancestor(
              of: find.text('Start'), matching: find.byType(ScaleTransition))
          .first);
      expect(zoom.scale.value, closeTo(1.11, .01));
      await tester.pump(const Duration(milliseconds: 160));
      expect(find.text('Start'), findsNothing);
      expect(find.byIcon(Icons.favorite), findsNWidgets(3));
      await tester.binding.handlePopRoute();
      await settle();
      expect(find.text('Paused'), findsOneWidget);
      expect(panelWidth('Paused'), shopWidth);
      await press('Resume');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle();
      final game = tester
          .widget<GameWidget>(find.byWidgetPredicate((w) => w is GameWidget))
          .game!;
      expect(game.paused, isTrue);
      await press('Resume');
      expect(game.paused, isFalse);
      await tester.tap(find.byTooltip('Pause'));
      await settle();
      await press('Restart');
      expect(find.byIcon(Icons.favorite), findsNWidgets(3));
      await tester.tap(find.byTooltip('Pause'));
      await settle();
      await press('Main menu');
      expect(find.text('Start'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets('results keep earned coins separate from scores', (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: GameOverOverlay(
                score: 20,
                previousBest: 80,
                coins: 5,
                restart: () {},
                menu: () {}))));
    expect(tester.getSize(find.byType(DecoratedBox).first).width, 380);
    expect(tester.getCenter(find.text('Game over')).dx,
        closeTo(tester.getCenter(find.text('20')).dx, 1));
    expect(find.text('20'), findsOneWidget);
    expect(find.text('80'), findsOneWidget);
    expect(find.text('+5'), findsOneWidget);
    expect(find.text('New best'), findsNothing);
  });
  testWidgets('a record fits on a small results card', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: GameOverOverlay(
                score: 12345678,
                previousBest: 800,
                coins: 123456,
                restart: () {},
                menu: () {}))));
    expect(find.text('New best'), findsOneWidget);
    expect(find.text('12345678'), findsNWidgets(2));
    expect(find.text('+123456'), findsOneWidget);
    expect(find.text('Main menu').hitTestable(), findsOneWidget);
  });
}
