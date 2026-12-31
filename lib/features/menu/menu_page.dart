import 'package:flutter/material.dart';
import '../../game/components/environment.dart';
import '../../game/overlays/pause_overlay.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key, required this.children, this.scrollable = true});
  final bool scrollable;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xff214872), ink, Color(0xff0a1932)])),
        child: Padding(
          padding: GamePanel.menuMargin,
          child: Center(
              child: ConstrainedBox(
            constraints: GamePanel.menuConstraints,
            child: LayoutBuilder(builder: (_, bounds) {
              final content = Column(
                  key: const ValueKey('menuContent'),
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children);
              if (!scrollable) return content;
              return SingleChildScrollView(
                  child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: bounds.maxHeight),
                      child: content));
            }),
          )),
        ),
      );
}
