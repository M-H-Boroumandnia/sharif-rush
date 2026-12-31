import 'dart:math';
import '../components/environment.dart';
import '../components/player.dart';
import '../components/obstacle.dart';

class CollisionManager {
  int lives = 3;
  double immunity = 0;

  void advance(double dt) => immunity = max(0, immunity - dt);

  bool hit() {
    if (lives == 0 || immunity > 0) return false;
    lives--;
    immunity = 1.5;
    return true;
  }

  bool overlaps(Player player, RoadArt object, double aspect) {
    final dx = (player.lane - object.lane).abs() * 86;
    final dy = (object.depth - player.depth) * 400 / aspect + 7;
    if (object is Obstacle) return dx < 49 && dy.abs() < 42;
    return dx < 40 && dy.abs() < 51;
  }
}
