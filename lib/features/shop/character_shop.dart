import 'package:flutter/material.dart';
import '../../game/components/environment.dart';
import '../../models/character_model.dart';
import '../../models/player_profile.dart';
import '../../services/local_storage.dart';
import '../characters/character_art.dart';

class CharacterShop extends StatefulWidget {
  const CharacterShop({super.key, required this.storage, required this.close});
  final LocalStorage storage;
  final VoidCallback close;

  @override
  State<CharacterShop> createState() => _CharacterShopState();
}

class _CharacterShopState extends State<CharacterShop>
    with SingleTickerProviderStateMixin {
  late PlayerProfile profile = widget.storage.read();
  Role role = Role.runner;
  bool saving = false;
  bool failed = false;
  late final AnimationController cycle = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700))
    ..repeat();

  @override
  void dispose() {
    cycle.dispose();
    super.dispose();
  }

  Future<void> choose(Character character) async {
    if (saving) return;
    final next = profile.choose(character);
    if (next == null) return;
    setState(() => saving = true);
    var success = false;
    try {
      success = await widget.storage.save(next);
    } catch (_) {
      success = false;
    }
    if (!success) await widget.storage.preferences.reload();
    if (!mounted) return;
    setState(() {
      if (success) profile = next;
      failed = !success;
      saving = false;
    });
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: const Color(0x95112640),
        child: Center(
            child: SingleChildScrollView(
                child: Container(
          constraints: const BoxConstraints(maxWidth: 380),
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: cream, width: 2)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              const Expanded(
                  child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text('Shop',
                          style: TextStyle(
                              fontSize: 29,
                              fontWeight: FontWeight.w900,
                              color: cream)))),
              const Icon(Icons.monetization_on, color: gold),
              Flexible(
                  child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(' ${profile.coins}',
                          style: const TextStyle(
                              color: gold,
                              fontSize: 19,
                              fontWeight: FontWeight.bold)))),
              IconButton(
                  onPressed: saving ? null : widget.close,
                  tooltip: 'Main menu',
                  icon: const Icon(Icons.close, color: cream)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              for (final tab in Role.values)
                Expanded(
                    child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: TextButton(
                      style: TextButton.styleFrom(
                          backgroundColor:
                              role == tab ? gold : const Color(0xff263e60),
                          foregroundColor: role == tab ? ink : cream),
                      onPressed: () => setState(() => role = tab),
                      child: Text(tab == Role.runner ? 'Runner' : 'Chaser',
                          style: const TextStyle(fontWeight: FontWeight.bold))),
                ))
            ]),
            const SizedBox(height: 8),
            for (final character
                in Character.values.where((c) => c.role == role))
              _row(character),
            const SizedBox(height: 8),
            Text(
                failed
                    ? 'Unable to save. Try again.'
                    : 'Buy once to unlock and select.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xffcadaed), fontSize: 13)),
            const SizedBox(height: 6),
          ]),
        ))),
      );

  Widget _row(Character character) {
    final selected = profile.selected(character);
    final owned = profile.owns(character);
    final shortfall = character.price - profile.coins;
    final enabled = !saving && !selected && (owned || shortfall <= 0);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.fromLTRB(5, 8, 10, 8),
      decoration: BoxDecoration(
          color: selected ? const Color(0xff294e53) : const Color(0xff253d5f),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
              color: selected ? const Color(0xff75ddb5) : Colors.transparent)),
      child: Row(children: [
        AnimatedBuilder(
            animation: cycle,
            builder: (_, __) => CustomPaint(
                size: const Size(57, 78),
                painter: CharacterArt(
                    character, selected ? cycle.value * 6.283185 : 0))),
        const SizedBox(width: 5),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(character.label,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: cream))),
          const SizedBox(height: 5),
          if (owned)
            Text(selected ? 'Selected' : 'Owned',
                style: TextStyle(
                    fontSize: 13,
                    color: selected ? const Color(0xff87f1c7) : cream))
          else
            Row(children: [
              const Icon(Icons.monetization_on, size: 16, color: gold),
              Text(' ${character.price}',
                  style:
                      const TextStyle(color: gold, fontWeight: FontWeight.w700))
            ]),
        ])),
        if (selected)
          const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Icon(Icons.check_circle_rounded, color: Color(0xff87f1c7)))
        else
          SizedBox(
              width: 88,
              child: TextButton(
                  key: ValueKey(character),
                  onPressed: enabled ? () => choose(character) : null,
                  style: TextButton.styleFrom(
                      backgroundColor: enabled ? gold : const Color(0xff19314f),
                      foregroundColor: ink,
                      disabledForegroundColor: const Color(0xffc7d6e7),
                      padding: const EdgeInsets.symmetric(horizontal: 10)),
                  child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: owned
                          ? const Text('Select')
                          : shortfall <= 0
                              ? const Text('Buy')
                              : Row(mainAxisSize: MainAxisSize.min, children: [
                                  const Icon(Icons.lock_outline, size: 14),
                                  Text(' $shortfall more')
                                ])))),
      ]),
    );
  }
}
