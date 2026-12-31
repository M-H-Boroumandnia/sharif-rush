import 'dart:math';
import 'package:flutter/material.dart';
import '../../game/components/environment.dart';
import '../../models/character_model.dart';

class CharacterArt extends CustomPainter with Shapes {
  CharacterArt(this.look, this.phase);
  final Character look;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height * .61);
    canvas.scale(min(size.width / 65, size.height / 94));
    draw(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(CharacterArt oldDelegate) =>
      oldDelegate.look != look || oldDelegate.phase != phase;

  void draw(Canvas canvas) {
    final (shirt, hair, pace) = switch (look) {
      Character.computer => (gold, ink, 1.0),
      Character.mechanical => (
          const Color(0xffed4854),
          const Color(0xff572f39),
          1.18
        ),
      Character.civil => (const Color(0xff21b4a1), ink, .94),
      Character.electrical => (const Color(0xff7241bb), ink, 1.15),
      Character.materials => (
          const Color(0xff52cbb5),
          const Color(0xff693337),
          .97
        ),
      Character.aerospace => (const Color(0xff303766), ink, 1.05),
      Character.chemistry => (
          const Color(0xff388855),
          const Color(0xff703c26),
          .89
        ),
      Character.economics => (
          const Color(0xffaf3557),
          const Color(0xff582941),
          .91
        ),
      Character.energy => (
          const Color(0xff862944),
          const Color(0xffe6e3d4),
          .86
        ),
      Character.physics => (const Color(0xff5598b9), ink, 1.0),
      Character.mathematics => (
          const Color(0xff9259ba),
          const Color(0xffc7d7e5),
          .82
        ),
      Character.industrial => (
          const Color(0xffe5692d),
          const Color(0xff623927),
          1.12
        ),
    };
    final skin = look == Character.industrial || look == Character.mechanical
        ? const Color(0xffb76b48)
        : const Color(0xffeaa270);
    final step = phase * pace;
    box(canvas, -25, 19, 50, 12, const Color(0x6009152c), 8);
    for (final side in [-1, 1]) {
      final x = side * 10.0;
      final stride = side * (look.role == Role.runner ? -5 : 5) * cos(step);
      box(canvas, x - 6, 5 + stride, 12, 17, ink, 5);
      box(canvas, x - 7, 16 + stride, 14, 9, cream, 4);
      box(canvas, x * 2 - 6, -10 - stride, 12, 22, shirt, 6);
      if (look == Character.industrial || look == Character.mechanical) {
        box(canvas, x * 2 - 5, -3 - stride, 10, 3, cream);
      }
      dot(canvas, x * 2, 9 - stride, 5, skin);
    }
    canvas.save();
    canvas.translate(0, -3 * sin(step).abs());
    box(canvas, -18, -17, 36, 32, shirt, 10);
    switch (look) {
      case Character.computer:
      case Character.civil:
        box(canvas, -15, -12, 30, 29, ink, 8);
        box(
            canvas,
            -12,
            -10,
            24,
            24,
            look == Character.computer
                ? const Color(0xffeb5745)
                : const Color(0xff24678a),
            6);
        if (look == Character.civil) {
          box(canvas, -20, 7, 40, 7, cream, 3);
          box(canvas, -4, 7, 8, 7, gold);
          for (final x in [-7.0, 0.0, 7.0]) {
            box(canvas, x - 1, -6, 2, 10, cream);
          }
          box(canvas, -9, -6, 18, 2, cream);
        } else {
          box(canvas, -10, -6, 20, 15, ink, 3);
          final line = Paint()
            ..color = cream
            ..strokeWidth = 2;
          canvas.drawLine(const Offset(-7, -2), const Offset(-3, 1), line);
          canvas.drawLine(const Offset(-3, 1), const Offset(-7, 4), line);
          box(canvas, 0, 3, 7, 2, cream);
        }
      case Character.mechanical:
        canvas.save();
        canvas.translate(0, 2);
        for (var i = 0; i < 8; i++) {
          box(canvas, -2, -11, 4, 5, cream, 1);
          canvas.rotate(pi / 4);
        }
        dot(canvas, 0, 0, 8, cream);
        dot(canvas, 0, 0, 4, ink);
        canvas.restore();
      case Character.electrical:
        canvas.drawPath(
            Path()
              ..moveTo(2, -10)
              ..lineTo(-10, 4)
              ..lineTo(-2, 4)
              ..lineTo(-5, 14)
              ..lineTo(10, -2)
              ..lineTo(2, -2)
              ..lineTo(6, -10)
              ..close(),
            Paint()..color = gold);
      case Character.materials:
        final bond = Paint()
          ..color = ink
          ..strokeWidth = 2;
        for (final y in [-5.0, 8.0]) {
          for (final x in [-10.0, 10.0]) {
            canvas.drawLine(Offset(x, y), const Offset(0, 2), bond);
            dot(canvas, x, y, 4, cream);
          }
        }
        dot(canvas, 0, 2, 5, ink);
        dot(canvas, 0, 2, 3, gold);
      case Character.aerospace:
        for (final x in [-13.0, 13.0]) {
          box(canvas, x - 4, -7, 8, 22, cream, 3);
          box(canvas, x - 4, 8, 8, 4, const Color(0xffed4854));
        }
        box(canvas, -8, -10, 16, 24, const Color(0xff69ceeb), 4);
        box(canvas, -5, -5, 10, 6, ink, 2);
        dot(canvas, 0, 7, 3, cream);
      case Character.energy:
        canvas.save();
        canvas.translate(0, 2);
        for (var i = 0; i < 8; i++) {
          box(canvas, -1.5, -12, 3, 4, gold, 1);
          canvas.rotate(pi / 4);
        }
        dot(canvas, 0, 0, 6, gold);
        canvas.restore();
      case Character.chemistry:
        box(canvas, -15, -10, 30, 25, cream, 5);
        box(canvas, -4, -8, 8, 11, ink, 1);
        dot(canvas, 0, 5, 8, ink);
        dot(canvas, 0, 6, 6, shirt);
        dot(canvas, 2, 4, 2, cream);
      case Character.economics:
        box(canvas, -14, -9, 28, 23, ink, 4);
        for (var i = 0; i < 3; i++) {
          box(canvas, -10 + i * 7.0, 5 - i * 5.0, 5, 6 + i * 5.0, gold, 1);
        }
      case Character.physics:
        canvas.save();
        canvas.translate(0, 2);
        final orbit = Paint()
          ..color = cream
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6;
        for (var i = 0; i < 3; i++) {
          canvas.drawOval(
              Rect.fromCenter(center: Offset.zero, width: 26, height: 10),
              orbit);
          canvas.rotate(pi / 3);
        }
        dot(canvas, 0, 0, 3, gold);
        canvas.restore();
      case Character.mathematics:
        box(canvas, -12, -6, 24, 4, cream, 2);
        for (final x in [-6.0, 6.0]) {
          box(canvas, x - 2, -5, 4, 17, cream, 2);
        }
        box(canvas, 14, 0, 11, 17, ink, 2);
        box(canvas, 16, 2, 8, 12, gold, 1);
      case Character.industrial:
        for (final x in [-10.0, 10.0]) {
          box(canvas, x - 2, -10, 4, 24, gold);
        }
        box(canvas, -17, 5, 34, 5, cream, 1);
    }
    dot(canvas, 0, -23, 18, skin);
    box(canvas, -19, -44, 38, 33, hair, 14);
    switch (look) {
      case Character.computer:
        dot(canvas, -11, -39, 10, hair);
        dot(canvas, 2, -42, 10, hair);
        box(canvas, -13, -39, 16, 4, const Color(0xff364566), 2);
      case Character.electrical:
        box(canvas, -21, -48, 42, 16, const Color(0xff69ffdf), 8);
        box(canvas, -18, -43, 36, 16, ink, 7);
        for (final x in [-20.0, 20.0]) {
          box(canvas, x - 5, -36, 10, 20, shirt, 5);
          dot(canvas, x, -26, 4, const Color(0xff69ffdf));
        }
      case Character.materials:
        box(canvas, -21, -49, 42, 26, ink, 10);
        box(canvas, -18, -44, 36, 15, const Color(0xff5aaac6), 5);
        box(canvas, -14, -42, 17, 4, cream, 2);
        box(canvas, -20, -26, 40, 5, gold, 2);
      case Character.aerospace:
        box(canvas, -23, -52, 46, 39, cream, 16);
        box(canvas, -18, -46, 36, 26, ink, 12);
        box(canvas, -13, -42, 25, 14, const Color(0xff4685ac), 7);
        box(canvas, -10, -40, 13, 4, cream, 2);
        for (final x in [-22.0, 22.0]) {
          dot(canvas, x, -30, 5, const Color(0xffed4854));
        }
      case Character.chemistry:
        dot(canvas, 0, -44, 9, hair);
        box(canvas, -21, -38, 42, 12, cream, 4);
        for (final x in [-10.0, 10.0]) {
          box(canvas, x - 8, -36, 16, 8, const Color(0xff40a997), 3);
        }
      case Character.economics:
        dot(canvas, 0, -42, 11, gold);
        dot(canvas, 0, -43, 9, hair);
        box(canvas, -15, -28, 30, 4, gold, 2);
      case Character.energy:
        box(canvas, -21, -49, 42, 29, ink, 12);
        for (final x in [-10.0, 0.0, 10.0]) {
          box(canvas, x - 3, -44, 6, 18, const Color(0xff579ecc), 1);
        }
        box(canvas, -20, -24, 40, 5, gold, 2);
      case Character.physics:
        for (final x in [-16.0, -6.0, 6.0, 16.0]) {
          dot(canvas, x, -39 + x.abs() * .35, 9, hair);
        }
        box(canvas, -16, -31, 18, 4, const Color(0xff405574), 2);
      case Character.civil:
        box(canvas, -21, -50, 42, 29, gold, 14);
        box(canvas, -24, -26, 48, 7, const Color(0xffff982f), 3);
        box(canvas, -4, -52, 8, 26, cream, 3);
      case Character.mechanical:
        box(canvas, -20, -36, 40, 7, cream, 3);
        dot(canvas, 0, -43, 10, hair);
        dot(canvas, 5 * sin(step), -27, 9, hair);
        dot(canvas, 8 * sin(step), -17, 7, hair);
      case Character.mathematics:
        for (final x in [-16.0, -8.0, 0.0, 8.0, 16.0]) {
          dot(canvas, x, -36 + x.abs() * .3, 8, hair);
        }
        dot(canvas, 0, -41, 12, skin);
        box(canvas, -11, -19, 22, 3, cream, 2);
      case Character.industrial:
        box(canvas, -21, -48, 42, 26, cream, 12);
        box(canvas, -23, -30, 46, 6, gold, 3);
        box(canvas, -9, -28, 18, 7, ink, 3);
    }
    canvas.restore();
  }
}
