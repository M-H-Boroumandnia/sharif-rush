import 'package:flutter/material.dart';
import '../../game/components/environment.dart';
import '../../game/overlays/pause_overlay.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xff214872), ink, Color(0xff0a1932)])),
        child: LayoutBuilder(
            builder: (_, bounds) => SingleChildScrollView(
                  padding: GamePanel.menuMargin,
                  child: Center(
                      child: ConstrainedBox(
                    constraints: GamePanel.menuConstraints.copyWith(
                        minHeight:
                            (bounds.maxHeight - GamePanel.menuMargin.vertical)
                                .clamp(0, double.infinity)),
                    child: Column(
                        key: const ValueKey('menuContent'),
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children),
                  )),
                )),
      );
}
