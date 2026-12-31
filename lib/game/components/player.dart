import 'package:flutter/painting.dart';
import 'dart:math';
import 'environment.dart';

class Player extends Person {
  Player() : super(0, .68);

  int target = 0;
  double immunity = 0;
  double reward = 0;
  int value = 0;

  void swipe(int direction) {
    target = (target + direction.sign).clamp(-1, 1);
  }

  void advance(double dt) {
    final step = dt / .16;
    lane += (target - lane).clamp(-step, step);
    reward = max(0, reward - dt);
  }

  @override
  void paintFigure(Canvas canvas) {
    if (immunity > 0) {
      dot(canvas, 0, -8, 40, const Color(0x55ff6666));
    }
    if (immunity == 0 || (immunity * 10).floor().isEven) {
      drawPerson(canvas, guard: false);
    }
    if (reward > 0) {
      final label = TextPainter(
          text: TextSpan(
              text: '+$value',
              style: const TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: gold,
                  shadows: [Shadow(color: ink, blurRadius: 4)])),
          textDirection: TextDirection.ltr)
        ..layout();
      label.paint(canvas, Offset(-label.width / 2, -110 + reward * 64));
      label.dispose();
    }
  }
}

abstract class Person extends RoadArt {
  Person(super.lane, super.depth);
  double phase = 0;
  void drawPerson(Canvas canvas, {required bool guard}) {
    const skin = Color(0xffeaa270);
    final shirt = guard ? const Color(0xff5598b9) : gold;
    box(canvas, -25, 19, 50, 12, const Color(0x6009152c), 8);
    for (final side in [-1, 1]) {
      final x = side * 10.0;
      final stride = side * (guard ? 5.0 : -5.0) * cos(phase);
      box(canvas, x - 6, 5 + stride, 12, 17, ink, 5);
      box(canvas, x - 7, 16 + stride, 14, 9, cream, 4);
      box(canvas, x * 2 - 6, -10 - stride, 12, 22, shirt, 6);
      dot(canvas, x * 2, 9 - stride, 5, skin);
    }
    canvas.translate(0, -3 * sin(phase).abs());
    box(canvas, -18, -17, 36, 32, shirt, 10);
    box(canvas, -15, -12, 30, 29, ink, 8);
    if (!guard) {
      box(canvas, -12, -10, 24, 24, const Color(0xffeb5745), 6);
      box(canvas, -9, 2, 18, 9, const Color(0xffad3932), 3);
      box(canvas, -8, 2, 16, 2, cream);
    } else {
      box(canvas, -8, -4, 16, 5, gold, 1);
    }
    dot(canvas, 0, -23, 18, skin);
    box(canvas, -19, -44, 38, 33, ink, 14);
    if (guard) {
      box(canvas, -22, -48, 44, 18, const Color(0xff28618a), 8);
      box(canvas, -20, -34, 40, 4, gold);
    } else {
      dot(canvas, -11, -39, 10, ink);
      dot(canvas, 2, -42, 10, ink);
      box(canvas, -13, -39, 16, 4, const Color(0xff364566), 2);
    }
  }
}
