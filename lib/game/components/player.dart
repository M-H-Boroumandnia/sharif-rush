import 'package:flutter/painting.dart';
import 'dart:math';
import 'environment.dart';
import '../../models/character_model.dart';
import '../../features/characters/character_art.dart';

class Player extends Person {
  Player([Character look = Character.computer]) : super(0, .68, look);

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
      drawPerson(canvas);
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
  Person(super.lane, super.depth, this.look);
  final Character look;
  double phase = 0;
  void drawPerson(Canvas canvas) => CharacterArt(look, phase).draw(canvas);
}
