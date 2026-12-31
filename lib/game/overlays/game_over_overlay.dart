import 'package:flutter/material.dart';
import 'pause_overlay.dart';

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay(
      {super.key,
      required this.score,
      required this.best,
      required this.coins,
      required this.restart,
      required this.menu});
  final int score, best, coins;
  final VoidCallback restart, menu;

  @override
  Widget build(BuildContext context) => GamePanel(compact: true, children: [
        Text('Game over', style: Theme.of(context).textTheme.headlineLarge),
        Text('Score  $score'),
        Text('Best  $best'),
        Text('Coins earned  $coins'),
        FilledButton(onPressed: restart, child: const Text('Restart')),
        TextButton(onPressed: menu, child: const Text('Main menu')),
      ]);
}
