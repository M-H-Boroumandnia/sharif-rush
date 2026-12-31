import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sharif_rush/app/game_app.dart';
import 'package:sharif_rush/features/characters/character_art.dart';
import 'package:sharif_rush/game/sharif_rush_game.dart';
import 'package:sharif_rush/models/character_model.dart';
import 'package:sharif_rush/models/player_profile.dart';
import 'package:sharif_rush/services/local_storage.dart';

void main() {
  testWidgets('scroll to the final outfits and retain score and balance',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final storage = LocalStorage(await SharedPreferences.getInstance());
    await storage
        .save(const PlayerProfile(score: 103, bestScore: 740, coins: 620));
    await tester.pumpWidget(GameApp(storage: storage));
    await tester.tap(find.text('Character shop'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byIcon(Icons.storefront_rounded), findsOneWidget);
    final header = tester.getRect(find.byKey(const ValueKey('menuContent')));
    final back = tester.getRect(find.byIcon(Icons.arrow_back_rounded));
    final coins = tester.getRect(find.text(' 620'));
    expect(back.left - header.left, closeTo(header.right - coins.right, 1));
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    final listView = tester.widget<ListView>(find.byType(ListView));
    expect(listView.physics, isA<ClampingScrollPhysics>());
    await tester.fling(find.byType(ListView), const Offset(0, 300), 3500);
    await tester.pump(const Duration(milliseconds: 200));
    expect(listView.controller!.offset, 0);
    for (final c in [Character.aerospace, Character.energy]) {
      await tester.tap(find.text(c.role == Role.runner ? 'Runner' : 'Chaser'));
      await tester.pump();
      expect(listView.controller!.offset, 0);
      final button = find.byKey(ValueKey(c));
      await tester.scrollUntilVisible(button, 150,
          scrollable: find.byType(Scrollable));
      await tester.pump();
      final list = tester.getRect(find.byType(ListView));
      final row = tester.getRect(
          find.ancestor(of: button, matching: find.byType(Container)).first);
      expect(list.right - row.right, greaterThanOrEqualTo(10));
      await tester.tap(button);
      await tester.pump();
      await tester.pump();
      expect(storage.read().selected(c), isTrue);
    }
    await tester.tap(find.byTooltip('Main menu'));
    await tester.pumpAndSettle();
    for (final value in ['103', '740', '20']) {
      expect(find.text(value), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });

  for (final size in [
    const Size(320, 568),
    const Size(390, 800),
    const Size(768, 1024)
  ]) {
    testWidgets('buy, select, reload and run with both roles at $size',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = LocalStorage(prefs);
      await storage.save(const PlayerProfile(coins: 50, bestScore: 500));
      Future<void> wait() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();
      }

      Future<void> press(Finder target) async {
        await tester.tap(target);
        await wait();
      }

      Finder action(Character c) => find.byKey(ValueKey(c));
      SharifRushGame game() => tester
          .widget<GameWidget>(find.byWidgetPredicate((w) => w is GameWidget))
          .game! as SharifRushGame;
      await tester.pumpWidget(GameApp(storage: storage));
      await wait();
      await press(find.text('Character shop'));
      expect(
          tester.widget<TextButton>(action(Character.civil)).onPressed, isNull);
      await press(action(Character.civil));
      expect(storage.read().coins, 50);
      await tester.tap(action(Character.mechanical));
      await tester.tap(action(Character.mechanical));
      await wait();
      expect(storage.read().coins, 25);
      expect(storage.read().runner, Character.mechanical);
      await press(action(Character.computer));
      await press(action(Character.mechanical));
      expect(storage.read().coins, 25);
      await press(find.text('Chaser'));
      await press(action(Character.mathematics));
      expect(storage.read().coins, 0);
      expect(storage.read().runner, Character.mechanical);
      expect(storage.read().chaser, Character.mathematics);
      await tester.binding.handlePopRoute();
      await wait();
      final previews = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<CharacterArt>();
      expect(previews.map((p) => p.look),
          [Character.mechanical, Character.mathematics]);
      await tester.pumpWidget(const SizedBox());
      await prefs.reload();
      await tester.pumpWidget(GameApp(storage: LocalStorage(prefs)));
      await wait();
      await press(find.text('Character shop'));
      await press(find.text('Chaser'));
      await press(action(Character.physics));
      await press(action(Character.mathematics));
      expect(storage.read().coins, 0);
      await press(find.byTooltip('Main menu'));
      await press(find.text('Start'));
      expect(game().player.look, Character.mechanical);
      expect(game().chaser.look, Character.mathematics);
      for (int i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(storage.read().coins, 10);
      expect(storage.read().bestScore, 500);
      expect(storage.read().owns(Character.mathematics), isTrue);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
