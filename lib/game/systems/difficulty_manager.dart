import 'dart:math';

class DifficultyManager {
  static const maxSpeed = .52;
  double elapsed = 0;
  double distance = 0;

  double get speed => min(.29 + elapsed * .005, maxSpeed);

  double advance(double dt) {
    final initial = speed;
    elapsed += dt;
    final step = (initial + speed) * .5 * dt;
    distance += step;
    return step;
  }
}
