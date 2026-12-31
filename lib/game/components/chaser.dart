import 'dart:ui';
import 'player.dart';
import '../../models/character_model.dart';

class Chaser extends Person {
  Chaser([Character look = Character.guard]) : super(0, .87, look);

  @override
  void paintFigure(Canvas canvas) => drawPerson(canvas);
}
