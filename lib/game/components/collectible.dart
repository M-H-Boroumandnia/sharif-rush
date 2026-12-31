import 'package:flutter/material.dart';
import '../../models/item_model.dart';
import 'environment.dart';

class Collectible extends RoadArt {
  Collectible(this.item, super.lane, super.depth);
  final ItemModel item;

  @override
  void paintFigure(Canvas canvas) {
    dot(canvas, 0, 3, 23, ink);
    dot(canvas, 0, 0, 22, gold);
    dot(canvas, 0, 0, 18, cream);
    final symbol = TextPainter(
        text: TextSpan(
            text: String.fromCharCode(item.icon.codePoint),
            style: TextStyle(
                fontFamily: item.icon.fontFamily, fontSize: 24, color: ink)),
        textDirection: TextDirection.ltr)
      ..layout();
    symbol.paint(canvas, Offset(-symbol.width / 2, -symbol.height / 2));
    symbol.dispose();
  }
}
