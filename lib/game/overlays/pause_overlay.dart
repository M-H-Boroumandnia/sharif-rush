import 'package:flutter/material.dart';
import '../components/environment.dart';

class GamePanel extends StatelessWidget {
  const GamePanel({super.key, required this.children});
  static const menuConstraints = BoxConstraints(maxWidth: 380);
  static const menuMargin = EdgeInsets.all(12);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: const Color(0x65112640),
        child: Center(
            child: SingleChildScrollView(
                child: Container(
          constraints: menuConstraints,
          margin: menuMargin,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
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
                      padding: const EdgeInsets.symmetric(vertical: 7),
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

class PauseOverlay extends RunPanel {
  const PauseOverlay(
      {super.key,
      required super.score,
      required super.previousBest,
      required super.coins,
      required VoidCallback resume,
      required super.restart,
      required super.menu})
      : super(resume: resume);
}

class RunPanel extends StatelessWidget {
  const RunPanel(
      {super.key,
      required this.score,
      required this.previousBest,
      required this.coins,
      this.resume,
      required this.restart,
      required this.menu});
  final int score, previousBest, coins;
  final VoidCallback? resume;
  final VoidCallback restart, menu;

  @override
  Widget build(BuildContext context) {
    final record = resume == null && score > previousBest;
    return GamePanel(children: [
      Row(children: [
        const Expanded(child: Divider(color: Color(0xff587394))),
        Expanded(
            flex: 5,
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(resume == null ? 'Game over' : 'Paused',
                        style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic))))),
        const Expanded(child: Divider(color: Color(0xff587394))),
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
              score > previousBest ? '$score' : '$previousBest'),
          const SizedBox(
              height: 40,
              child: VerticalDivider(width: 1, color: Color(0xff385575))),
          _stat(Icons.monetization_on, 'Coins earned', '+$coins'),
        ]),
      ),
      FilledButton.icon(
          onPressed: resume ?? restart,
          icon: Icon(
              resume == null ? Icons.replay_rounded : Icons.play_arrow_rounded),
          label: Text(resume == null ? 'Restart' : 'Resume')),
      if (resume != null)
        OutlinedButton.icon(
            style: _outline,
            onPressed: restart,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Restart')),
      OutlinedButton.icon(
          style: _outline,
          onPressed: menu,
          icon: const Icon(Icons.home_rounded),
          label: const Text('Main menu')),
    ]);
  }

  static final _outline = OutlinedButton.styleFrom(
      foregroundColor: cream,
      minimumSize: const Size(0, 46),
      side: const BorderSide(color: Color(0xff7294b9)));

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
