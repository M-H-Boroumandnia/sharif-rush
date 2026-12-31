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

  @override
  Widget build(BuildContext context) => Align(
      alignment: Alignment.topCenter,
      child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.only(left: 14),
          decoration: BoxDecoration(
              color: ink, borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            Expanded(
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: DefaultTextStyle(
                      style: const TextStyle(
                          fontFamily: 'Roboto',
                          color: cream,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                      child: Row(children: [
                        Text('Score  $score'),
                        const SizedBox(width: 20),
                        const Icon(Icons.monetization_on, color: gold),
                        Text(' $coins'),
                        const SizedBox(width: 20),
                        for (int i = 0; i < 3; i++)
                          Icon(
                              i < lives
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: const Color(0xffff7466),
                              size: 21)
                      ]),
                    ))),
            IconButton(
                onPressed: pause,
                icon: const Icon(Icons.pause_rounded, color: cream),
                tooltip: 'Pause')
          ])));
}
