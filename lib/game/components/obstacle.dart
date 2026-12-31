import 'dart:ui';
import 'environment.dart';

class Obstacle extends RoadArt {
  Obstacle(super.lane, super.depth);

  @override
  void paintFigure(Canvas canvas) {
    for (final x in [-22.0, 15.0]) {
      box(canvas, x, -18, 7, 36, ink, 2);
      box(canvas, x - 4, 14, 15, 5, ink, 2);
      dot(canvas, x + 3, -17, 5, gold);
    }
    box(canvas, -34, -13, 68, 24, ink, 4);
    box(canvas, -31, -10, 62, 18, cream, 2);
    for (double x = -30; x < 20; x += 17) {
      final stripe = Path()
        ..moveTo(x, 8)
        ..relativeLineTo(8, -18)
        ..relativeLineTo(9, 0)
        ..relativeLineTo(-8, 18)
        ..close();
      canvas.drawPath(stripe, Paint()..color = const Color(0xffef5935));
    }
  }
}
