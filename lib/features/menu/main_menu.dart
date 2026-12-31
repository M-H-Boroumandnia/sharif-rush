import 'package:flutter/material.dart';
import '../../game/components/environment.dart';
import '../../models/player_profile.dart';
import '../characters/character_art.dart';
import 'menu_page.dart';

class MainMenu extends StatelessWidget {
  const MainMenu(
      {super.key,
      required this.profile,
      required this.shop,
      required this.start});
  final PlayerProfile profile;
  final VoidCallback start, shop;

  @override
  Widget build(BuildContext context) => MenuPage(children: [
        const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
                TextSpan(
                    style: TextStyle(
                        fontSize: 74,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w900,
                        height: .94,
                        letterSpacing: -3,
                        shadows: [
                          Shadow(color: Color(0xff091932), offset: Offset(0, 5))
                        ]),
                    children: [
                      TextSpan(
                          text: 'SHARIF\n', style: TextStyle(color: cream)),
                      TextSpan(
                          text: 'RUSH',
                          style: TextStyle(fontSize: 98, color: gold))
                    ]),
                textAlign: TextAlign.center)),
        Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
                color: const Color(0xff102440),
                borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              _stat(Icons.flag_rounded, 'Score', profile.score),
              _divider,
              _stat(Icons.military_tech_rounded, 'Best', profile.bestScore),
              _divider,
              _stat(Icons.monetization_on, 'Coins', profile.coins),
            ])),
        AspectRatio(
            aspectRatio: 1.65,
            child: CustomPaint(
                painter: const _Campus(),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final look in [profile.runner, profile.chaser])
                        FractionallySizedBox(
                            heightFactor: .66,
                            child: AspectRatio(
                                aspectRatio: .8,
                                child: CustomPaint(
                                    painter: CharacterArt(look,
                                        look == profile.runner ? 1.1 : -1.1))))
                    ]))),
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Swipe left or right to change lanes.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xffcadaed))),
          const SizedBox(height: 16),
          FilledButton.icon(
              onPressed: start,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start')),
          const SizedBox(height: 10),
          OutlinedButton.icon(
              onPressed: shop,
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  foregroundColor: cream,
                  side: const BorderSide(color: Color(0xff7294b9))),
              icon: const Icon(Icons.storefront_rounded),
              label: const Text('Character shop')),
        ])
      ]);

  static const _divider = SizedBox(
      width: 1, height: 35, child: ColoredBox(color: Color(0xff385575)));

  Widget _stat(IconData icon, String label, int value) => Expanded(
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(children: [
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(children: [
                  Icon(icon, size: 18, color: gold),
                  const SizedBox(width: 4),
                  Text(label,
                      style: const TextStyle(
                          color: Color(0xffcadaed),
                          fontWeight: FontWeight.w600)),
                ])),
            const SizedBox(height: 3),
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('$value',
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: cream))),
          ])));
}

class _Campus extends CustomPainter with Shapes {
  const _Campus();

  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 330);
    dot(c, 165, 83, 80, const Color(0xfffaac60));
    dot(c, 165, 83, 72, const Color(0xffffd482));
    for (final x in [32.0, 198.0]) {
      box(c, x, 71, 100, 69, const Color(0xffa95448));
      box(c, x - 4, 66, 108, 7, cream, 2);
      for (double y = 80; y < 130; y += 21) {
        for (double dx = 8; dx < 95; dx += 16) {
          box(c, x + dx, y, 9, 14, ink, 1);
          box(c, x + dx, y, 7, 10, const Color(0xff7ac5d5), 1);
        }
      }
    }
    box(c, 131, 43, 68, 97, const Color(0xffd87551));
    box(c, 126, 40, 78, 6, cream, 2);
    c.drawPath(
        Path()
          ..moveTo(125, 40)
          ..lineTo(165, 18)
          ..lineTo(205, 40)
          ..close(),
        Paint()..color = ink);
    dot(c, 165, 68, 19, ink);
    dot(c, 165, 68, 16, cream);
    box(c, 163, 56, 4, 14, ink, 2);
    box(c, 163, 66, 12, 4, ink, 2);
    box(c, 149, 96, 32, 44, ink, 4);
    for (final x in [28.0, 302.0]) {
      box(c, x - 5, 98, 10, 46, ink);
      dot(c, x, 95, 26, const Color(0xff126457));
      dot(c, x - 3, 85, 21, const Color(0xff25976f));
      dot(c, x - 6, 77, 13, const Color(0xff67cc87));
    }
    box(c, 0, 138, 330, 8, const Color(0xff6abb91), 4);
    c.drawPath(
        Path()
          ..moveTo(61, 142)
          ..lineTo(269, 142)
          ..lineTo(327, 195)
          ..lineTo(3, 195)
          ..close(),
        Paint()..color = const Color(0xff425979));
    for (final y in [147.0, 170.0]) {
      box(c, 162, y, 6, 15, cream, 1);
    }
  }

  @override
  bool shouldRepaint(_Campus oldDelegate) => false;
}
