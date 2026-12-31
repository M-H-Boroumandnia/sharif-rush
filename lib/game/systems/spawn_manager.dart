import 'dart:math';
import '../../models/item_model.dart';
import '../components/collectible.dart';
import '../components/environment.dart';
import '../components/obstacle.dart';

class SpawnManager {
  SpawnManager([Random? random]) : random = random ?? Random();
  final Random random;
  static const gap = .64;
  static const patterns = [
    [0],
    [-1],
    [1],
    [-1, 0],
    [0, 1],
    [-1, 1]
  ];
  int rows = 0;
  double next = 0;
  int previous = -1;

  List<RoadArt> spawn(double distance) {
    final result = <RoadArt>[];
    if (rows == 0) result.add(Collectible(ItemModel.book, 0, .42 + distance));
    while (distance >= next) {
      var index = rows < 3 ? [0, 2, 3][rows] : random.nextInt(patterns.length);
      if (index == previous) index = (index + 1) % patterns.length;
      previous = index;
      final blocked = patterns[index];
      final free = [-1, 0, 1]..removeWhere(blocked.contains);
      final lane = rows == 0 ? 1 : free[random.nextInt(free.length)];
      final depth = distance - next - .08;
      for (final x in blocked) {
        result.add(Obstacle(x.toDouble(), depth));
      }
      result.add(Collectible(ItemModel.values[rows % ItemModel.values.length],
          lane.toDouble(), depth));
      next += gap;
      rows++;
    }
    return result;
  }
}
