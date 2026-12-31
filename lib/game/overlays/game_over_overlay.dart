import 'package:flutter/material.dart';
import '../components/environment.dart';
import 'pause_overlay.dart';

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay(
      {super.key,
      required this.score,
      required this.previousBest,
      required this.coins,
      required this.restart,
      required this.menu});
  final int score, previousBest, coins;
  final VoidCallback restart, menu;

  @override
  Widget build(BuildContext context) {
    final record = score > previousBest;
    return GamePanel(children: [
      const Row(children: [
        Expanded(child: Divider(color: Color(0xff587394))),
        Expanded(
            flex: 5,
            child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Game over',
                        style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic))))),
        Expanded(child: Divider(color: Color(0xff587394))),
      ]),
      Column(children: [
        const Text('Score', style: _label),
        FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('$score',
                style: const TextStyle(
                    fontSize: 58,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                    color: gold))),
      ]),
      Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
            color: const Color(0xff0d1e37),
            borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          _stat(Icons.military_tech_rounded, record ? 'New best' : 'Best',
              record ? '$score' : '$previousBest'),
          const SizedBox(
              height: 40,
              child: VerticalDivider(width: 1, color: Color(0xff385575))),
          _stat(Icons.monetization_on, 'Coins earned', '+$coins'),
        ]),
      ),
      FilledButton.icon(
          onPressed: restart,
          icon: const Icon(Icons.replay_rounded),
          label: const Text('Restart')),
      OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
              foregroundColor: cream,
              minimumSize: const Size(0, 46),
              side: const BorderSide(color: Color(0xff7294b9))),
          onPressed: menu,
          icon: const Icon(Icons.home_rounded),
          label: const Text('Main menu')),
    ]);
  }

  static const _label = TextStyle(
      fontSize: 14, color: Color(0xffcadaed), fontWeight: FontWeight.w600);

  Widget _stat(IconData icon, String label, String value) => Expanded(
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(children: [
            FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: _label)),
            const SizedBox(height: 5),
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(children: [
                  Icon(icon, color: gold, size: 22),
                  const SizedBox(width: 4),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w900)),
                ])),
          ])));
}
