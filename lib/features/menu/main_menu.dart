import 'package:flutter/material.dart';
import '../../game/components/environment.dart';
import '../../game/overlays/pause_overlay.dart';
import '../../models/player_profile.dart';

class MainMenu extends StatelessWidget {
  const MainMenu(
      {super.key,
      required this.profile,
      required this.shop,
      required this.start});
  final PlayerProfile profile;
  final VoidCallback start, shop;

  @override
  Widget build(BuildContext context) => GamePanel(children: [
        const FittedBox(
            child: Text.rich(TextSpan(
                style: TextStyle(
                    fontSize: 50,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w900,
                    height: .95,
                    letterSpacing: -2),
                children: [
              TextSpan(text: 'SHARIF '),
              TextSpan(text: 'RUSH', style: TextStyle(color: gold))
            ]))),
        const SizedBox(height: 4),
        FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.military_tech_rounded, color: gold),
              Text(' Best  ${profile.bestScore}'),
              const SizedBox(width: 18),
              const Icon(Icons.monetization_on, color: gold),
              Text(' Coins  ${profile.coins}'),
            ])),
        const Divider(color: Color(0xff47617b)),
        const Text('Swipe left or right to change lanes.',
            style: TextStyle(fontSize: 14)),
        FilledButton.icon(
            onPressed: start,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start')),
        OutlinedButton.icon(
            onPressed: shop,
            icon: const Icon(Icons.storefront_rounded),
            label: const Text('Character shop')),
      ]);
}
