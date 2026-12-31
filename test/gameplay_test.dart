import 'dart:math';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sharif_rush/app/game_app.dart';
import 'package:sharif_rush/game/sharif_rush_game.dart';
import 'package:sharif_rush/game/components/collectible.dart';
import 'package:sharif_rush/game/components/environment.dart';
import 'package:sharif_rush/game/components/obstacle.dart';
import 'package:sharif_rush/game/components/player.dart';
import 'package:sharif_rush/game/systems/collision_manager.dart';
import 'package:sharif_rush/game/systems/difficulty_manager.dart';
import 'package:sharif_rush/game/systems/score_manager.dart';
import 'package:sharif_rush/game/systems/spawn_manager.dart';
import 'package:sharif_rush/models/item_model.dart';
import 'package:sharif_rush/models/player_profile.dart';
import 'package:sharif_rush/services/local_storage.dart';

void main() {
  test('rapid input is bounded and movement takes 160 ms per lane', () {
    final player = Player();
    player.swipe(1);
    player.advance(.08);
    expect(player.lane, .5);
    player.swipe(1);
    player.advance(.2);
    expect(player.lane, 1);
    for (int i = 0; i < 8; i++) {
      player.swipe(-1);
    }
    player.advance(.32);
    expect(player.lane, -1);
  });
  test('damage has a 1.5 second cooldown with independent pickup detection',
      () {
    final health = CollisionManager();
    final player = Player();
    expect(health.overlaps(player, Obstacle(1, .68), .5), isFalse);
    expect(health.overlaps(player, Obstacle(0, .68), .5), isTrue);
    expect(health.hit(), isTrue);
    health.advance(1.49);
    expect(health.hit(), isFalse);
    expect(health.lives, 2);
    expect(health.overlaps(player, Collectible(ItemModel.book, 0, .68), .5),
        isTrue);
    health.advance(.02);
    expect(health.hit(), isTrue);
    expect(health.lives, 1);
  });
  test('every item has the documented value and a checkpoint is idempotent',
      () {
    final score = ScoreManager(const PlayerProfile(bestScore: 500, coins: 20));
    expect(ItemModel.values.map((e) => e.value), [5, 10, 15, 20, 30, 50]);
    for (final item in ItemModel.values) {
      score.collect(item);
    }
    score.update(1);
    expect(score.score, 360);
    expect(score.profile.coins, 150);
    expect(score.profile.bestScore, 500);
    score.update(4);
    expect(score.profile.coins, 150);
    expect(score.profile.bestScore, 660);
  });
  test('speed rises monotonically to the cap and stays there', () {
    final d = DifficultyManager();
    expect(d.speed, .35);
    final start = d.speed;
    for (int i = 0; i < 120; i++) {
      final previous = d.speed;
      d.advance(1);
      expect(d.speed, inInclusiveRange(previous, .77));
      if (i == 40) expect(d.speed, closeTo(.76, 1e-10));
      if (i == 41) expect(d.speed, closeTo(.77, 1e-10));
    }
    expect(d.speed, closeTo(start * 2.2, 1e-10));
  });
  test('10000 patterns leave time for two moves and a safe collectible', () {
    final spawner = SpawnManager(Random(42));
    expect((SpawnManager.gap - 2 * 49 / 400) / DifficultyManager.maxSpeed,
        greaterThan(.32 + .4));
    for (int i = 0; i < 10000; i++) {
      final objects = spawner.spawn(spawner.next);
      final blocked = objects.whereType<Obstacle>().map((e) => e.lane).toSet();
      expect(blocked.length, inInclusiveRange(1, 2));
      for (final item
          in objects.whereType<Collectible>().where((e) => e.depth < 0)) {
        expect(blocked.contains(item.lane), isFalse);
      }
    }
  });
  testWidgets('bridge stays above both characters and does not cause damage',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 800);
    addTearDown(tester.view.reset);
    final game = SharifRushGame();
    await tester.pumpWidget(GameWidget(game: game));
    for (int i = 0; i < 5; i++) {
      await tester.pump();
    }
    final bridge = game.children.whereType<CampusBridge>().single;
    expect(bridge.priority, greaterThan(game.player.priority));
    expect(bridge.priority, greaterThan(game.chaser.priority));
    for (int i = 0; i < 4; i++) {
      game.update(.25);
    }
    expect(game.campus.distance + .32, closeTo(game.player.depth, .01));
    expect(game.children.whereType<CampusArt>().last, bridge);
    expect(game.collision.lives, 3);
    await tester.pumpWidget(const SizedBox());
  });
  for (final size in [
    const Size(320, 568),
    const Size(430, 932),
    const Size(768, 1024)
  ]) {
    testWidgets('follow open lanes for two minutes at $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final game = SharifRushGame(random: Random(21));
      await tester.pumpWidget(GameWidget(game: game));
      for (int i = 0; i < 5; i++) {
        await tester.pump();
      }
      expect(game.isLoaded, isTrue);
      final clock = Random(10);
      while (game.difficulty.elapsed < 120 && !game.paused) {
        for (final item in game.objects.whereType<Collectible>()) {
          if (item.depth >= .27 && item.depth < .52) {
            game.player.swipe(item.lane.toInt() - game.player.target);
          }
        }
        game.update(.01 + clock.nextDouble() * .04);
        expect(game.objects.length, lessThanOrEqualTo(6));
      }
      expect(game.collision.lives, 3);
      expect(game.difficulty.speed, DifficultyManager.maxSpeed);
      expect(game.spawner.rows, greaterThan(85));
      expect(game.score.coins, greaterThan(1600));
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets('swipe, collect, freeze, die, reload totals and restart',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 800);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorage(prefs);
    await tester.pumpWidget(GameApp(storage: storage));
    Future<void> tick(int count) async {
      for (int i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
    }

    SharifRushGame current() => tester
        .widget<GameWidget>(find.byWidgetPredicate((w) => w is GameWidget))
        .game! as SharifRushGame;
    await tick(15);
    await tester.tap(find.text('Start'));
    await tick(60);
    final game = current();
    expect(game.score.coins, 10);
    expect(
        game.objects
            .whereType<Collectible>()
            .where((e) => e.item == ItemModel.book),
        isEmpty);
    Future<void> swipe(double dx) async {
      await tester.dragFrom(const Offset(195, 500), Offset(dx, 0));
      await tick(10);
    }

    await swipe(110);
    expect(game.player.lane, 1);
    await swipe(110);
    expect(game.player.lane, 1);
    await swipe(-110);
    expect(game.player.lane, 0);
    await tick(40);
    expect(game.collision.lives, 2);
    expect(game.collision.immunity, greaterThan(0));
    final item = Collectible(ItemModel.coffee, 0, .68);
    game.objects.add(item);
    game.add(item);
    await tick(2);
    expect(game.score.coins, 25);
    expect(game.objects, isNot(contains(item)));
    await tester.tap(find.byTooltip('Pause'));
    final distance = game.difficulty.distance;
    final immunity = game.collision.immunity;
    final depths = game.objects.map((e) => e.depth).toList();
    await tick(110);
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('+25'), findsOneWidget);
    expect(find.text('${game.score.score}'), findsWidgets);
    expect(game.difficulty.distance, distance);
    expect(game.collision.immunity, immunity);
    expect(game.objects.map((e) => e.depth), depths);
    await tester.tap(find.text('Resume'));
    await tick(20);
    expect(game.difficulty.distance, greaterThan(distance));
    for (int i = 0; i < 2500 && !game.paused; i++) {
      await tick(1);
    }
    await tick(5);
    final slide = tester.widget<SlideTransition>(find
        .ancestor(
            of: find.text('Game over'), matching: find.byType(SlideTransition))
        .first);
    expect(slide.position.value.dy, greaterThan(0));
    await tick(11);
    expect(slide.position.value.dy, 0);
    expect(find.text('Game over'), findsOneWidget);
    expect(game.collision.lives, 0);
    final finalStats = game.stats.value;
    await tick(20);
    expect(game.stats.value, finalStats);
    await prefs.reload();
    expect(storage.read().coins, finalStats.coins);
    expect(storage.read().bestScore, finalStats.score);
    await tester.tap(find.text('Restart'));
    await tick(12);
    expect(current().collision.lives, 3);
    expect(current().score.coins, 0);
    await tester.tap(find.byTooltip('Pause'));
    await tick(12);
    await tester.tap(find.text('Main menu'));
    await tick(12);
    expect(storage.read().coins, finalStats.coins);
    expect(storage.read().bestScore, finalStats.score);
    await tester.pumpWidget(const SizedBox());
  });
}
