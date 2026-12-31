import 'package:flame/game.dart';
import '../models/item_model.dart';
import 'components/chaser.dart';
import 'components/collectible.dart';
import 'components/environment.dart';
import 'components/obstacle.dart';
import 'components/player.dart';

class SharifRushGame extends FlameGame {
  SharifRushGame({this.menu = false});

  final bool menu;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    pauseWhenBackgrounded = false;
    await addAll([
      Environment(),
      if (!menu) ...[
        Obstacle(-1, .38),
        Collectible(ItemModel.book, 0, .47),
        Collectible(ItemModel.coffee, 1, .34),
      ],
      Player()..depth = menu ? .77 : .68,
      Chaser()..depth = menu ? .92 : .87,
    ]);
  }
}
