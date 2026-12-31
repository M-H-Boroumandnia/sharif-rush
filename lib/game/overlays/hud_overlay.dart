import 'package:flutter/material.dart';
import '../components/environment.dart';

class HudOverlay extends StatelessWidget {
  const HudOverlay(
      {super.key,
      required this.score,
      required this.coins,
      required this.lives,
      required this.pause});
  final int score, coins, lives;
  final VoidCallback pause;

  static const _divider = SizedBox(
      height: 32, child: VerticalDivider(width: 1, color: Color(0xff426080)));

  @override
  Widget build(BuildContext context) => Align(
      alignment: Alignment.topCenter,
      child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x440a1932),
                    offset: Offset(0, 3),
                    blurRadius: 5)
              ]),
          child: Row(children: [
            _stat('Score', Text('$score'), icon: Icons.flag_rounded),
            _divider,
            _stat('Coins', Text('$coins'), icon: Icons.monetization_on),
            _divider,
            _stat(
                'Lives',
                Semantics(
                    label: '$lives of 3',
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      for (int i = 0; i < 3; i++)
                        Icon(i < lives ? Icons.favorite : Icons.favorite_border,
                            color: i < lives
                                ? const Color(0xffff7466)
                                : const Color(0xff8399b4),
                            size: 22)
                    ]))),
            const SizedBox(width: 4),
            IconButton.filled(
                style: IconButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: ink,
                    fixedSize: const Size.square(48),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15))),
                onPressed: pause,
                icon: const Icon(Icons.pause_rounded, size: 30),
                tooltip: 'Pause')
          ])));

  Widget _stat(String label, Widget value, {IconData? icon}) => Expanded(
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[
                    Icon(icon, size: 15, color: gold),
                    const SizedBox(width: 3),
                  ],
                  Text(label,
                      style: const TextStyle(
                          color: Color(0xffcadaed),
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ])),
            const SizedBox(height: 2),
            SizedBox(
                height: 26,
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: DefaultTextStyle(
                        style: const TextStyle(
                            fontFamily: 'Roboto',
                            color: cream,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            fontFeatures: [FontFeature.tabularFigures()]),
                        child: value))),
          ])));
}
