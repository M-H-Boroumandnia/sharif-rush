import 'dart:math';

class DifficultyManager {
  static const startSpeed = .35;
  static const maxSpeed = startSpeed * 2.2;
  double elapsed = 0;
  double distance = 0;

  double get speed => min(startSpeed + elapsed * .01, maxSpeed);

  double advance(double dt) {
    final initial = speed;
    elapsed += dt;
    final step = (initial + speed) * .5 * dt;
    distance += step;
    return step;
  }
}
