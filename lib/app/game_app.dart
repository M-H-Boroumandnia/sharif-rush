import 'package:flutter/gestures.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../features/menu/main_menu.dart';
import '../features/shop/character_shop.dart';
import '../game/components/environment.dart';
import '../game/overlays/hud_overlay.dart';
import '../game/overlays/game_over_overlay.dart';
import '../game/overlays/pause_overlay.dart';
import '../game/sharif_rush_game.dart';
import '../services/local_storage.dart';

class GameApp extends StatefulWidget {
  const GameApp({super.key, required this.storage});
  final LocalStorage storage;

  @override
  State<GameApp> createState() => _GameAppState();
}

enum _Screen { menu, shop, playing, paused, over }

class _GameAppState extends State<GameApp> with WidgetsBindingObserver {
  var screen = _Screen.menu;
  late SharifRushGame game;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) pause();
  }

  void pause() {
    if (screen != _Screen.playing) return;
    game.pauseEngine();
    game.checkpoint();
    setState(() => screen = _Screen.paused);
  }

  void resume() {
    game.resumeEngine();
    setState(() => screen = _Screen.playing);
  }

  void open(_Screen next) {
    setState(() {
      if (next == _Screen.playing) {
        game = SharifRushGame(
            profile: widget.storage.read(),
            onSave: widget.storage.save,
            onFinish: () {
              if (mounted) setState(() => screen = _Screen.over);
            });
      }
      screen = next;
    });
  }

  static Widget transition(Widget child, Animation<double> animation) {
    final progress = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    Widget content = child;
    if (child is MainMenu) {
      content = ScaleTransition(
          scale: animation.drive(Tween(begin: 1.22, end: 1.0)),
          alignment: const Alignment(0, .35),
          child: child);
    } else if (child is GameOverOverlay) {
      content = SlideTransition(
          position: progress
              .drive(Tween(begin: const Offset(0, .16), end: Offset.zero)),
          child: child);
    }
    return FadeTransition(opacity: animation, child: content);
  }

  static Widget layers(Widget? current, List<Widget> previous) =>
      Stack(fit: StackFit.expand, children: [
        for (final child in previous)
          IgnorePointer(key: child.key, child: child),
        if (current != null)
          IgnorePointer(key: current.key, ignoring: false, child: current),
      ]);

  double drag = 0;
  bool moved = false;

  Widget playfield() => GestureDetector(
        behavior: HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragStart: (_) {
          drag = 0;
          moved = false;
        },
        onHorizontalDragUpdate: (event) {
          if (screen != _Screen.playing || moved) return;
          drag += event.delta.dx;
          if (drag.abs() >= game.size.x * .045) {
            game.player.swipe(drag.sign.toInt());
            moved = true;
          }
        },
        onHorizontalDragEnd: (event) {
          final speed = event.primaryVelocity ?? 0;
          if (screen == _Screen.playing && !moved && speed.abs() > 250) {
            game.player.swipe(speed.sign.toInt());
          }
        },
        child: GameWidget(game: game, key: ObjectKey(game)),
      );

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Sharif Rush',
        theme: ThemeData(
          fontFamily: 'Roboto',
          colorScheme: const ColorScheme.dark(
              primary: gold, onPrimary: ink, surface: ink, onSurface: cream),
          filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  textStyle: const TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w900,
                      fontSize: 19))),
        ),
        home: PopScope(
          canPop: screen == _Screen.menu,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (screen == _Screen.shop) {
              open(_Screen.menu);
            } else {
              pause();
            }
          },
          child: Scaffold(
              body: SafeArea(
                  child: Stack(fit: StackFit.expand, children: [
            if (screen != _Screen.menu && screen != _Screen.shop) playfield(),
            AnimatedSwitcher(
                duration: MediaQuery.maybeDisableAnimationsOf(context) ?? false
                    ? Duration.zero
                    : const Duration(milliseconds: 280),
                transitionBuilder: transition,
                layoutBuilder: layers,
                child: switch (screen) {
                  _Screen.shop => CharacterShop(
                      storage: widget.storage, close: () => open(_Screen.menu)),
                  _Screen.menu => MainMenu(
                      shop: () => setState(() => screen = _Screen.shop),
                      profile: widget.storage.read(),
                      start: () => open(_Screen.playing)),
                  _Screen.playing => ValueListenableBuilder(
                      valueListenable: game.stats,
                      builder: (context, state, _) => HudOverlay(
                          score: state.score,
                          coins: state.coins,
                          lives: state.lives,
                          pause: pause)),
                  _Screen.over => GameOverOverlay(
                      score: game.score.score,
                      previousBest: game.score.initial.bestScore,
                      coins: game.score.coins,
                      restart: () => open(_Screen.playing),
                      menu: () => open(_Screen.menu)),
                  _Screen.paused => PauseOverlay(
                      score: game.score.score,
                      previousBest: game.score.initial.bestScore,
                      coins: game.score.coins,
                      resume: resume,
                      restart: () => open(_Screen.playing),
                      menu: () => open(_Screen.menu)),
                })
          ]))),
        ),
      );
}
