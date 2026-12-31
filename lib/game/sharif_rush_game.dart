import 'dart:math';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import '../models/player_profile.dart';
import 'components/chaser.dart';
import 'components/collectible.dart';
import 'components/environment.dart';
import 'components/player.dart';
import 'systems/collision_manager.dart';
import 'systems/difficulty_manager.dart';
import 'systems/score_manager.dart';
import 'systems/spawn_manager.dart';

class SharifRushGame extends FlameGame {
  SharifRushGame(
      {this.menu = false,
      PlayerProfile profile = const PlayerProfile(),
      this.onSave,
      this.onFinish,
      Random? random})
      : player = Player(profile.runner),
        chaser = Chaser(profile.chaser),
        score = ScoreManager(profile),
        spawner = SpawnManager(random) {
    pauseWhenBackgrounded = false;
  }

  final bool menu;
  final void Function(PlayerProfile)? onSave;
  final VoidCallback? onFinish;
  final stats = ValueNotifier<RunStats>((score: 0, coins: 0, lives: 3));
  final Player player;
  final Chaser chaser;
  final campus = Environment();
  final objects = <RoadArt>[];
  final difficulty = DifficultyManager();
  final collision = CollisionManager();
  final ScoreManager score;
  final SpawnManager spawner;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    if (menu) {
      player.lane = -.62;
      chaser.lane = .62;
      player.depth = chaser.depth = .87;
    }
    player.priority = 2;
    chaser.priority = 2;
    await addAll([campus, player, chaser, CampusBridge(campus, menu: menu)]);
    if (!menu) _spawn();
  }

  void _spawn() {
    for (final object in spawner.spawn(difficulty.distance)) {
      objects.add(object);
      add(object);
    }
  }

  void checkpoint() {
    if (!menu) onSave?.call(score.profile);
  }

  @override
  void update(double dt) {
    if (paused) return;
    super.update(dt);
    if (menu || !isLoaded || size.y <= 0 || collision.lives == 0) return;
    var remaining = min(dt, .25);
    final oldCoins = score.coins;
    while (remaining > 0 && collision.lives > 0) {
      final step = min(remaining, 1 / 120);
      _advance(step);
      remaining -= step;
    }
    score.update(difficulty.distance);
    stats.value =
        (score: score.score, coins: score.coins, lives: collision.lives);
    if (oldCoins != score.coins || collision.lives == 0) checkpoint();
    if (collision.lives == 0) {
      pauseEngine();
      onFinish?.call();
    }
  }

  void _advance(double dt) {
    final delta = difficulty.advance(dt);
    campus.distance = difficulty.distance;
    player.advance(dt);
    player.phase = campus.distance * 46;
    collision.advance(dt);
    for (final object in objects) {
      object.depth += delta;
    }
    objects.removeWhere((object) {
      if (object.depth > 1.1) {
        object.removeFromParent();
        return true;
      }
      if (!collision.overlaps(player, object, size.x / size.y)) return false;
      if (object is Collectible) {
        score.collect(object.item);
        player.value = object.item.value;
        player.reward = .55;
        object.removeFromParent();
        return true;
      }
      collision.hit();
      return false;
    });
    player.immunity = collision.immunity;
    chaser.lane += (player.lane - chaser.lane) * dt * 6;
    chaser.phase = player.phase * .93;
    chaser.depth = max(
        player.depth + .21 * size.x / size.y, .89 - .055 * collision.immunity);
    if (difficulty.distance >= spawner.next) _spawn();
  }
}
