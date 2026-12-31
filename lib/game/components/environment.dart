import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

const ink = Color(0xff142846);
const gold = Color(0xffffc74c);
const cream = Color(0xfffff5db);

abstract class CampusArt extends Component {
  late Vector2 viewport;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    viewport = size.clone();
  }

  void box(Canvas canvas, double x, double y, double w, double h, Color color,
      [double r = 0]) {
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        Paint()..color = color);
  }

  void dot(Canvas canvas, double x, double y, double radius, Color color) {
    canvas.drawCircle(Offset(x, y), radius, Paint()..color = color);
  }
}

class Environment extends CampusArt {
  double distance = 0;
  @override
  void render(Canvas canvas) {
    final h = viewport.y * 400 / viewport.x;
    final shift = distance * h;
    canvas.save();
    canvas.scale(viewport.x / 400);
    box(canvas, 0, 0, 400, h, const Color(0xff73c99a));
    box(canvas, 58, 0, 284, h, const Color(0xff519a80));
    box(canvas, 64, 0, 272, h, cream);
    box(canvas, 71, 0, 258, h, const Color(0xff425979));
    for (double y = shift % 54 - 54; y < h; y += 54) {
      for (final x in [157.0, 243.0]) {
        box(canvas, x - 1.5, y, 3, 24, const Color(0xff91acc1), 2);
      }
    }
    for (int side = 0; side < 2; side++) {
      canvas.save();
      if (side == 1) {
        canvas.translate(400, 0);
        canvas.scale(-1, 1);
      }
      for (double y = -380 + side * 110 + (shift * .8) % 320;
          y < h + 100;
          y += 320) {
        box(canvas, -8, y + 10, 63, 146, const Color(0xff418a76), 5);
        box(canvas, -12, y, 63, 142, const Color(0xffae5848), 4);
        box(canvas, -12, y, 63, 125, cream, 4);
        box(canvas, -12, y + 6, 57, 112, const Color(0xffe98b55), 3);
        for (double i = 14; i < 110; i += 19) {
          box(canvas, 0, y + i, 45, 3, const Color(0xffce6848));
        }
        for (double x = 1; x < 42; x += 13) {
          box(canvas, x, y + 128, 9, 10, ink, 1);
        }
        box(canvas, 13, y + 39, 19, 42, cream, 2);
        box(canvas, 16, y + 42, 13, 35, const Color(0xff45738b));
        for (final t in [y + 192, y + 269]) {
          dot(canvas, 39, t + 9, 29, const Color(0xff408e70));
          dot(canvas, 35, t, 29, const Color(0xff126457));
          dot(canvas, 29, t - 6, 23, const Color(0xff239067));
          dot(canvas, 23, t - 13, 13, const Color(0xff52bc74));
          dot(canvas, 45, t - 6, 9, const Color(0xff38aa71));
        }
      }
      canvas.restore();
    }
    final y = (h * .205 + shift + 62) % (h * 3) - 62;
    if (y > h + 25) {
      canvas.restore();
      return;
    }
    for (final x in [53.0, 325.0]) {
      box(canvas, x, y, 22, 57, ink, 3);
      box(canvas, x + 3, y, 16, 49, cream, 2);
      box(canvas, x + 6, y, 10, 46, const Color(0xffd98951));
    }
    box(canvas, 41, y - 22, 318, 46, ink, 6);
    box(canvas, 41, y - 25, 318, 6, gold, 3);
    final sign = TextPainter(
        text: const TextSpan(
            text: 'SHARIF UNIVERSITY OF TECHNOLOGY',
            style: TextStyle(
                fontFamily: 'Roboto',
                color: cream,
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 1)),
        textDirection: TextDirection.ltr)
      ..layout();
    sign.paint(canvas, Offset((400 - sign.width) / 2, y - sign.height / 2 + 2));
    sign.dispose();
    canvas.restore();
  }
}

abstract class RoadArt extends CampusArt {
  RoadArt(this.lane, this.depth);
  double lane;
  double depth;

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(viewport.x * (.5 + .215 * lane), viewport.y * depth);
    canvas.scale(viewport.x / 400);
    paintFigure(canvas);
    canvas.restore();
  }

  void paintFigure(Canvas canvas);
}
