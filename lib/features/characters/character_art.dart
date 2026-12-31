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
      Character.student => (gold, ink, 1.0),
      Character.athlete => (
          const Color(0xffed4854),
          const Color(0xff572f39),
          1.18
        ),
      Character.engineer => (const Color(0xff21b4a1), ink, .94),
      Character.dj => (const Color(0xff7241bb), ink, 1.15),
      Character.artist => (
          const Color(0xff52cbb5),
          const Color(0xff693337),
          .97
        ),
      Character.graduate => (const Color(0xff303766), ink, 1.05),
      Character.gardener => (
          const Color(0xff388855),
          const Color(0xff703c26),
          .89
        ),
      Character.librarian => (
          const Color(0xffaf3557),
          const Color(0xff582941),
          .91
        ),
      Character.dean => (const Color(0xff862944), const Color(0xffe6e3d4), .86),
      Character.guard => (const Color(0xff5598b9), ink, 1.0),
      Character.professor => (
          const Color(0xff9259ba),
          const Color(0xffc7d7e5),
          .82
        ),
      Character.coach => (
          const Color(0xffe5692d),
          const Color(0xff623927),
          1.12
        ),
    };
    final skin = look == Character.coach || look == Character.athlete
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
      if (look == Character.coach || look == Character.athlete) {
        box(canvas, x * 2 - 5, -3 - stride, 10, 3, cream);
      }
      dot(canvas, x * 2, 9 - stride, 5, skin);
    }
    canvas.save();
    canvas.translate(0, -3 * sin(step).abs());
    box(canvas, -18, -17, 36, 32, shirt, 10);
    switch (look) {
      case Character.student:
      case Character.engineer:
        box(canvas, -15, -12, 30, 29, ink, 8);
        box(
            canvas,
            -12,
            -10,
            24,
            24,
            look == Character.student
                ? const Color(0xffeb5745)
                : const Color(0xff24678a),
            6);
        box(canvas, -9, 2, 18, 9, ink.withAlpha(95), 3);
        box(canvas, -8, 2, 16, 2, cream);
        if (look == Character.engineer) {
          box(canvas, -20, 7, 40, 7, cream, 3);
          box(canvas, -4, 7, 8, 7, gold);
        }
      case Character.athlete:
        box(canvas, -6, -6, 13, 4, cream, 1);
        for (int i = 0; i < 5; i++) {
          box(canvas, 3 - i * 2.0, -2 + i * 2.0, 5, 4, cream, 1);
        }
      case Character.dj:
        for (var i = 0; i < 5; i++) {
          final h = 6 + 9 * sin(step + i).abs();
          box(canvas, -12 + i * 5, 3 - h / 2, 3, h, const Color(0xff69ffdf), 1);
        }
      case Character.artist:
        box(canvas, -13, -9, 26, 22, cream, 4);
        dot(canvas, -5, 1, 5, shirt);
        dot(canvas, 6, 7, 4, gold);
        dot(canvas, 5, -2, 3, const Color(0xffed4854));
      case Character.graduate:
      case Character.dean:
        final trim = look == Character.dean ? gold : const Color(0xff66cfef);
        for (final side in [-1, 1]) {
          canvas.save();
          canvas.rotate(side * .75);
          box(canvas, -3, -18, 6, 24, trim, 2);
          canvas.restore();
        }
        dot(canvas, 0, 5, 5, gold);
        if (look == Character.graduate) {
          box(canvas, 14, -2, 9, 24, cream, 3);
          box(canvas, 14, 7, 9, 5, const Color(0xffed4854));
        } else {
          box(canvas, -17, 11, 34, 3, gold);
        }
      case Character.gardener:
        box(canvas, -14, -9, 28, 24, const Color(0xff245767), 4);
        for (final x in [-10.0, 10.0]) {
          dot(canvas, x, -4, 2, gold);
        }
        box(canvas, -9, 2, 18, 10, const Color(0xff4990a4), 2);
      case Character.librarian:
        for (var i = 0; i < 3; i++) {
          final y = -2 + i * 7.0;
          box(canvas, -11, y, 25, 7, [gold, ink, const Color(0xff52cbb5)][i],
              2);
          box(canvas, -7, y + 2, 20, 3, cream, 1);
        }
      case Character.guard:
        box(canvas, -15, -12, 30, 29, ink, 8);
        box(canvas, -8, -4, 16, 5, gold, 1);
      case Character.professor:
        box(canvas, -17, -10, 34, 32, shirt, 5);
        box(canvas, -13, -10, 26, 6, cream, 3);
        box(canvas, 11, 0, 14, 18, ink, 2);
        box(canvas, 13, 2, 11, 13, const Color(0xff92452c), 2);
        box(canvas, 13, 14, 11, 2, cream);
      case Character.coach:
        box(canvas, -15, -5, 30, 5, cream, 2);
        box(canvas, -15, 3, 30, 4, ink, 2);
    }
    dot(canvas, 0, -23, 18, skin);
    box(canvas, -19, -44, 38, 33, hair, 14);
    switch (look) {
      case Character.student:
        dot(canvas, -11, -39, 10, hair);
        dot(canvas, 2, -42, 10, hair);
        box(canvas, -13, -39, 16, 4, const Color(0xff364566), 2);
      case Character.dj:
        box(canvas, -21, -48, 42, 16, const Color(0xff69ffdf), 8);
        box(canvas, -18, -43, 36, 16, ink, 7);
        for (final x in [-20.0, 20.0]) {
          box(canvas, x - 5, -36, 10, 20, shirt, 5);
          dot(canvas, x, -26, 4, const Color(0xff69ffdf));
        }
      case Character.artist:
        canvas.rotate(-.2);
        dot(canvas, 0, -49, 4, ink);
        box(canvas, -19, -48, 45, 22, const Color(0xffed4854), 11);
        box(canvas, -16, -30, 34, 5, const Color(0xff9a2442), 2);
      case Character.graduate:
        canvas.drawPath(
            Path()
              ..moveTo(-28, -37)
              ..lineTo(0, -52)
              ..lineTo(28, -37)
              ..lineTo(0, -22)
              ..close(),
            Paint()..color = shirt);
        box(canvas, 0, -38, 22, 3, gold);
        box(canvas, 19, -38, 3, 19, gold);
        dot(canvas, 20, -17, 4, gold);
      case Character.gardener:
        box(canvas, -28, -35, 56, 16, gold, 8);
        box(canvas, -18, -47, 36, 24, const Color(0xfff0a342), 10);
        box(canvas, -18, -32, 36, 6, shirt, 2);
      case Character.librarian:
        dot(canvas, 0, -42, 11, gold);
        dot(canvas, 0, -43, 9, hair);
        box(canvas, -15, -28, 30, 4, gold, 2);
      case Character.dean:
        box(canvas, -22, -48, 44, 24, ink, 11);
        box(canvas, -21, -32, 42, 5, gold, 2);
        dot(canvas, 0, -38, 5, gold);
      case Character.guard:
        box(canvas, -22, -48, 44, 18, const Color(0xff28618a), 8);
        box(canvas, -20, -34, 40, 4, gold);
      case Character.engineer:
        box(canvas, -21, -50, 42, 29, gold, 14);
        box(canvas, -24, -26, 48, 7, const Color(0xffff982f), 3);
        box(canvas, -4, -52, 8, 26, cream, 3);
      case Character.athlete:
        box(canvas, -20, -36, 40, 7, cream, 3);
        dot(canvas, 0, -43, 10, hair);
        dot(canvas, 5 * sin(step), -27, 9, hair);
        dot(canvas, 8 * sin(step), -17, 7, hair);
      case Character.professor:
        for (final x in [-16.0, -8.0, 0.0, 8.0, 16.0]) {
          dot(canvas, x, -36 + x.abs() * .3, 8, hair);
        }
        dot(canvas, 0, -41, 12, skin);
        box(canvas, -11, -19, 22, 3, cream, 2);
      case Character.coach:
        box(canvas, -21, -48, 42, 26, shirt, 12);
        box(canvas, -21, -30, 42, 6, cream, 3);
        box(canvas, -9, -28, 18, 7, ink, 3);
    }
    canvas.restore();
  }
}
