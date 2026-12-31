import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

const ink = Color(0xff142846);
const gold = Color(0xffffc74c);
const cream = Color(0xfffff5db);

abstract class CampusArt extends Component with Shapes {
  late Vector2 viewport;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    viewport = size.clone();
  }
}

mixin Shapes {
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
  static const block = 320.0;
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
    canvas.translate(0, shift % block);
    for (double top = -block; top < h; top += block) {
      _drawBlock(canvas, top, top ~/ block - shift ~/ block);
    }
    canvas.restore();
  }

  void _drawBlock(Canvas canvas, double top, int index) {
    for (var i = 0; i < 3; i++) {
      final y = top + i * (block / 3);
      for (final x in [157.0, 243.0]) {
        box(canvas, x - 1.5, y, 3, 44, const Color(0xff91acc1), 2);
      }
      for (final x in [64.0, 329.0]) {
        box(canvas, x, y, 7, 44, const Color(0xff90a4ae));
      }
    }
    for (int side = 0; side < 2; side++) {
      canvas.save();
      if (side == 1) {
        canvas.translate(400, 0);
        canvas.scale(-1, 1);
      }
      canvas.translate(0, top);
      final plot = (index + side * 3) % districts.length;
      final place = districts[plot];
      final mirror = side == 1;
      box(canvas, 0, 0, 58, block,
          plot.isEven ? const Color(0xff83c997) : const Color(0xff6abb91));
      box(canvas, 46, 0, 10, block, const Color(0xffebd5ab));
      for (double p = 8; p < block; p += 16) {
        box(canvas, 46, p, 10, 1, const Color(0xffcbb38e));
      }
      final offset = mirror ? 110.0 : 0.0;
      canvas.save();
      canvas.translate(0, offset);
      box(canvas, 0, 83, 64, 20, const Color(0xffebd5ab));
      switch (place) {
        case 'COURT':
          _court(canvas);
        case 'PLAZA':
          _fountain(canvas);
        case 'GARDEN':
          _garden(canvas);
        default:
          _building(canvas, place);
      }
      _sign(canvas, place, mirror);
      canvas.restore();
      canvas.translate(0, mirror ? -200 : 0);
      if (place == 'CAFE') {
        for (final y in [225.0, 282.0]) {
          dot(canvas, 24, y + 4, 20, const Color(0x55244442));
          dot(canvas, 22, y, 20, cream);
          dot(canvas, 22, y, 16, const Color(0xffdf5542));
          dot(canvas, 22, y, 6, cream);
        }
      } else if (place == 'GARDEN' || place == 'LAB' || place == 'STUDIO') {
        _tree(canvas, 29, 227, 26);
        _tree(canvas, 20, 279, 22);
      } else if (plot.isEven) {
        _bench(canvas, 226);
        _tree(canvas, 31, 285, 26);
      } else {
        _tree(canvas, 25, 224, 24);
        _bench(canvas, 282);
      }
      canvas.restore();
    }
  }

  static const districts = [
    'LIBRARY',
    'COURT',
    'PLAZA',
    'LAB',
    'CAFE',
    'GARDEN',
    'HALL',
    'STUDIO'
  ];
  final _labels = <String, TextPainter>{};

  void _sign(Canvas c, String name, bool mirror) {
    final label = _labels.putIfAbsent(
        name,
        () => TextPainter(
              text: TextSpan(
                  text: name,
                  style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                      color: cream)),
              textDirection: TextDirection.ltr,
            )..layout());
    c.save();
    c.translate(29, 176);
    if (mirror) c.scale(-1, 1);
    box(c, -25, -7, 50, 18, ink, 4);
    box(c, -23, -7, 46, 2, gold, 1);
    c.scale((44 / label.width).clamp(0, 1).toDouble(), 1);
    label.paint(c, Offset(-label.width / 2, 2 - label.height / 2));
    c.restore();
  }

  @override
  void onRemove() {
    for (final label in _labels.values) {
      label.dispose();
    }
    _labels.clear();
    super.onRemove();
  }

  void _bench(Canvas c, double y) {
    box(c, 14, y - 20, 28, 51, const Color(0x55244442), 5);
    for (final dy in [-17.0, 12.0]) {
      box(c, 8, y + dy, 30, 6, ink, 2);
    }
    for (double x = 10; x < 35; x += 7) {
      box(c, x, y - 24, 6, 48, const Color(0xff874931), 2);
      box(c, x, y - 24, 4, 46, const Color(0xffec9853), 2);
    }
    box(c, 8, y - 25, 5, 50, const Color(0xff723e32), 2);
    for (final dy in [-21.0, 17.0]) {
      box(c, 9, y + dy, 26, 4, ink, 2);
    }
  }

  void _tree(Canvas c, double x, double y, double r) {
    dot(c, x + 4, y + 5, r, const Color(0x55244442));
    dot(c, x, y, r, const Color(0xff126457));
    dot(c, x - 3, y - 4, r * .83, const Color(0xff239067));
    dot(c, x - 8, y - 9, r * .46, const Color(0xff63c877));
    dot(c, x + 8, y - 4, r * .32, const Color(0xff38aa71));
  }

  void _building(Canvas c, String name) {
    final roof = switch (name) {
      'LIBRARY' => const Color(0xffad5c48),
      'LAB' => const Color(0xff387997),
      'CAFE' => const Color(0xffe99454),
      'HALL' => const Color(0xff795b91),
      _ => const Color(0xff337e77),
    };
    box(c, -7, 21, 62, 143, const Color(0x55244442), 6);
    box(c, -8, 13, 58, 145, ink, 5);
    box(c, -8, 10, 58, 133, cream, 4);
    box(c, -8, 15, 53, 122, roof, 2);
    for (double x = 2; x < 45; x += 12) {
      box(c, x, 146, 8, 7, const Color(0xff94d3da), 1);
    }
    for (double y = 25; y < 135; y += 16) {
      box(c, 0, y, 45, 2, const Color(0x350f243f));
    }
    switch (name) {
      case 'LIBRARY':
        box(c, 3, 28, 35, 54, cream, 3);
        box(c, 6, 31, 29, 48, ink, 2);
        for (double y = 34; y < 75; y += 12) {
          box(c, 8, y, 23, 9, const Color(0xff7ac5d5));
          box(c, 19, y, 2, 9, ink);
        }
        box(c, 1, 100, 42, 37, ink);
        for (double x = 3; x < 41; x += 11) {
          box(c, x, 100, 6, 37, cream);
        }
        c.drawPath(
            Path()
              ..moveTo(0, 100)
              ..lineTo(22, 86)
              ..lineTo(44, 100)
              ..close(),
            Paint()..color = cream);
        dot(c, 22, 95, 3, gold);
      case 'LAB':
        for (double y = 26; y < 110; y += 77) {
          for (double x = 4; x < 40; x += 13) {
            box(c, x, y, 11, 26, ink, 1);
            for (double dy = 2; dy < 25; dy += 6) {
              box(c, x + 1, y + dy, 9, 4, const Color(0xff64bce4));
            }
          }
        }
        dot(c, 22, 78, 21, ink);
        dot(c, 22, 75, 19, cream);
        dot(c, 17, 70, 10, const Color(0xffffffff));
        box(c, 19, 56, 6, 38, roof, 2);
      case 'CAFE':
        for (double y = 20; y < 130; y += 20) {
          dot(c, 18, y + 6, 5, cream);
        }
        for (int i = 0; i < 10; i++) {
          final y = 21 + i * 11.0;
          final color = i.isEven ? cream : const Color(0xffdc4f42);
          box(c, 29, y, 21, 11, color);
          dot(c, 50, y + 5.5, 5.5, color);
        }
      case 'HALL':
        for (double y = 20; y < 130; y += 90) {
          box(c, 2, y, 38, 20, ink, 2);
          for (double x = 5; x < 37; x += 9) {
            box(c, x, y + 3, 6, 14, const Color(0xffb3d5dd));
          }
        }
        dot(c, 22, 75, 21, ink);
        dot(c, 22, 75, 17, cream);
        box(c, 20, 62, 4, 15, ink, 2);
        box(c, 20, 73, 13, 4, ink, 2);
        dot(c, 22, 75, 3, gold);
      default:
        for (double y = 22; y < 120; y += 37) {
          box(c, 1, y, 40, 30, ink, 2);
          box(c, 4, y + 3, 34, 19, const Color(0xff91d5e0));
          box(c, 4, y + 22, 34, 5, const Color(0xff4686a3));
          box(c, 20, y + 3, 2, 22, ink);
        }
    }
  }

  void _court(Canvas c) {
    box(c, -5, 13, 60, 145, cream, 4);
    box(c, -5, 16, 57, 139, const Color(0xffbd6049), 2);
    final line = Paint()
      ..color = cream
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    c.drawCircle(const Offset(20, 85), 15, line);
    box(c, 0, 84, 53, 2, cream);
    for (final y in [16.0, 121.0]) {
      box(c, 6, y, 28, 34, const Color(0xff438195));
      c.drawRect(Rect.fromLTWH(6, y, 28, 34), line);
      c.drawCircle(Offset(20, y == 16 ? 50 : 121), 12, line);
      box(c, 10, y == 16 ? 19 : 149, 20, 3, ink);
      c.drawCircle(Offset(20, y == 16 ? 26 : 145), 5, line);
    }
  }

  void _fountain(Canvas c) {
    box(c, -4, 10, 48, 148, const Color(0xffe6c997), 6);
    for (final y in [28.0, 141.0]) {
      _tree(c, 21, y, 17);
    }
    dot(c, 22, 87, 32, ink);
    dot(c, 22, 85, 31, cream);
    dot(c, 22, 85, 26, const Color(0xff2098bd));
    dot(c, 22, 85, 20, const Color(0xff67deeb));
    dot(c, 22, 85, 13, const Color(0xff2098bd));
    dot(c, 22, 85, 6, cream);
    for (final x in [9.0, 35.0]) {
      for (final y in [72.0, 98.0]) {
        dot(c, x, y, 3, cream);
      }
    }
  }

  void _garden(Canvas c) {
    for (final y in [33.0, 132.0]) {
      box(c, 2, y - 19, 40, 39, const Color(0xff237957), 8);
      for (double x = 10; x < 42; x += 12) {
        for (double dy = -12; dy < 16; dy += 12) {
          dot(c, x, y + dy, 4, x == 22 ? cream : const Color(0xfff56d68));
          dot(c, x, y + dy, 2, gold);
        }
      }
    }
    _bench(c, 82);
  }
}

class CampusBridge extends CampusArt {
  CampusBridge(this.environment, {this.menu = false}) {
    priority = 5;
  }

  final Environment environment;
  final bool menu;

  @override
  void render(Canvas canvas) {
    final h = viewport.y * 400 / viewport.x;
    final y =
        menu ? .16 * h : ((.24 + environment.distance + .2) % 3.2 - .2) * h;
    if (y > h + 40 || y < -90) return;
    canvas.save();
    canvas.scale(viewport.x / 400);
    final shadow = Paint()
      ..color = const Color(0x80101e32)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(47, y + 7, 312, 54), const Radius.circular(5)),
      shadow,
    );
    for (final x in [46.0, 326.0]) {
      box(canvas, x + 4, y - 15, 28, 76, const Color(0x65101e32), 5);
      box(canvas, x, y - 18, 28, 71, ink, 4);
      box(canvas, x + 3, y - 17, 22, 63, cream, 3);
      box(canvas, x + 6, y - 16, 16, 58, const Color(0xffbf7148), 2);
    }
    box(canvas, 34, y - 24, 332, 58, const Color(0xff0a182e), 6);
    box(canvas, 34, y - 31, 332, 51, ink, 5);
    box(canvas, 34, y - 32, 332, 6, gold, 3);
    box(canvas, 37, y - 26, 326, 3, const Color(0xff54718c));
    box(canvas, 37, y + 18, 326, 3, const Color(0xff47617b));
    for (double x = 43; x < 360; x += 18) {
      box(canvas, x, y + 23, 4, 8, const Color(0xff30445c), 1);
    }
    for (final x in [48.0, 352.0]) {
      dot(canvas, x, y - 3, 5, gold);
      dot(canvas, x, y - 3, 2, cream);
    }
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
    sign.paint(canvas, Offset((400 - sign.width) / 2, y - sign.height / 2 - 3));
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
