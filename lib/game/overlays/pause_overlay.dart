import 'package:flutter/material.dart';
import '../components/environment.dart';

class GamePanel extends StatelessWidget {
  const GamePanel({super.key, required this.children, this.compact = false});
  static const menuConstraints = BoxConstraints(maxWidth: 380);
  static const menuMargin = EdgeInsets.all(12);
  final bool compact;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: const Color(0x65112640),
        child: Center(
            child: SingleChildScrollView(
                child: Container(
          constraints:
              compact ? const BoxConstraints(maxWidth: 320) : menuConstraints,
          margin: compact ? const EdgeInsets.all(22) : menuMargin,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: cream, width: 3),
              boxShadow: const [
                BoxShadow(color: Color(0x55000000), offset: Offset(0, 7))
              ]),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final child in children)
                  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: DefaultTextStyle(
                          style: const TextStyle(
                              fontFamily: 'Roboto',
                              color: cream,
                              fontSize: 17,
                              fontWeight: FontWeight.w600),
                          textAlign: TextAlign.center,
                          child: child))
              ]),
        ))),
      );
}

class PauseOverlay extends StatelessWidget {
  const PauseOverlay(
      {super.key,
      required this.resume,
      required this.restart,
      required this.menu});
  final VoidCallback resume, restart, menu;
  @override
  Widget build(BuildContext context) => GamePanel(children: [
        Text('Paused', style: Theme.of(context).textTheme.headlineLarge),
        FilledButton(onPressed: resume, child: const Text('Resume')),
        OutlinedButton(onPressed: restart, child: const Text('Restart')),
        TextButton(onPressed: menu, child: const Text('Main menu')),
      ]);
}
