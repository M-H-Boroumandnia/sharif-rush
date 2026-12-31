import 'dart:math';
import '../../models/item_model.dart';
import '../../models/player_profile.dart';

typedef RunStats = ({int score, int coins, int lives});

class ScoreManager {
  ScoreManager(this.initial);
  final PlayerProfile initial;
  int coins = 0;
  int score = 0;

  void collect(ItemModel item) => coins += item.value;

  void update(double distance) {
    score = (distance * 100).floor() + coins * 2;
  }

  PlayerProfile get profile => initial.withTotals(
        score: score,
        bestScore: max(initial.bestScore, score),
        coins: initial.coins + coins,
      );
}
