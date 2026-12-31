import 'pause_overlay.dart';

class GameOverOverlay extends RunPanel {
  const GameOverOverlay(
      {super.key,
      required super.score,
      required super.previousBest,
      required super.coins,
      required super.restart,
      required super.menu});
}
