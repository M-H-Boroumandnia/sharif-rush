import 'package:flutter/material.dart';
import '../../game/components/environment.dart';
import '../menu/menu_page.dart';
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
  static const cardMargin = 5.0;
  final scroll = ScrollController(keepScrollOffset: false);
  Role role = Role.runner;
  bool saving = false;
  bool failed = false;
  late final AnimationController cycle = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700))
    ..repeat();

  @override
  void dispose() {
    scroll.dispose();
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
  Widget build(BuildContext context) => MenuPage(scrollable: false, children: [
        Row(children: [
          IconButton(
              onPressed: saving ? null : widget.close,
              tooltip: 'Main menu',
              icon: const Icon(Icons.arrow_back_rounded, color: cream)),
          const Icon(Icons.storefront_rounded, color: gold, size: 30),
          const SizedBox(width: 8),
          const Text('Shop',
              style: TextStyle(
                  fontSize: 29, fontWeight: FontWeight.w900, color: cream)),
          const SizedBox(width: 12),
          Expanded(
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.monetization_on, color: gold),
                    Text(' ${profile.coins}',
                        style: const TextStyle(
                            color: gold,
                            fontSize: 19,
                            fontWeight: FontWeight.bold)),
                  ]))),
          const SizedBox(width: 12),
        ]),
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
                  onPressed: () {
                    if (role == tab) return;
                    scroll.jumpTo(0);
                    setState(() => role = tab);
                  },
                  child: Text(tab == Role.runner ? 'Runner' : 'Chaser',
                      style: const TextStyle(fontWeight: FontWeight.bold))),
            ))
        ]),
        const SizedBox(height: 8),
        Expanded(child: _roster(context)),
        const SizedBox(height: 8),
        Text(
            failed
                ? 'Unable to save. Try again.'
                : 'Buy once to unlock and select.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xffcadaed), fontSize: 13)),
      ]);

  Widget _roster(BuildContext context) {
    final list = ListView(
      physics: const ClampingScrollPhysics(),
      controller: scroll,
      padding: const EdgeInsets.only(right: 10),
      children: [
        for (final character in Character.values.where((c) => c.role == role))
          _row(character),
      ],
    );
    return RawScrollbar(
      controller: scroll,
      thickness: 4,
      radius: const Radius.circular(2),
      thumbColor: const Color(0xff91acc1),
      crossAxisMargin: 1,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context)
            .copyWith(overscroll: false, scrollbars: false),
        child: AnimatedBuilder(
          animation: scroll,
          child: list,
          builder: (_, child) {
            final offset = scroll.hasClients ? scroll.offset : 0.0;
            final fade = (offset / cardMargin).clamp(0.0, 1.0);
            return ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(1 - fade),
                        Colors.white
                      ],
                    ).createShader(Rect.fromLTWH(0, 0, bounds.width, 22)),
                child: child);
          },
        ),
      ),
    );
  }

  Widget _row(Character character) {
    final selected = profile.selected(character);
    final owned = profile.owns(character);
    final shortfall = character.price - profile.coins;
    final enabled = !saving && !selected && (owned || shortfall <= 0);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: cardMargin),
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
          if (character.role == Role.runner ||
              character == Character.industrial ||
              character == Character.energy)
            const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Engineering',
                    style: TextStyle(fontSize: 13, color: Color(0xffcadaed)))),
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
