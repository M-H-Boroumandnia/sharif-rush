import 'dart:ui';
import 'player.dart';

class Chaser extends Person {
  Chaser() : super(0, .87);

  @override
  void paintFigure(Canvas canvas) => drawPerson(canvas, guard: true);
}
