import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../features/menu/main_menu.dart';
import '../game/components/environment.dart';
import '../game/overlays/hud_overlay.dart';
import '../game/overlays/pause_overlay.dart';
import '../game/sharif_rush_game.dart';
import '../services/local_storage.dart';

class GameApp extends StatefulWidget {
  const GameApp({super.key, required this.storage});
  final LocalStorage storage;

  @override
  State<GameApp> createState() => _GameAppState();
}

enum _Screen { menu, preview, paused }

class _GameAppState extends State<GameApp> with WidgetsBindingObserver {
  var screen = _Screen.menu;
  var game = SharifRushGame(menu: true);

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
    if (screen != _Screen.preview) return;
    game.pauseEngine();
    setState(() => screen = _Screen.paused);
  }

  void resume() {
    game.resumeEngine();
    setState(() => screen = _Screen.preview);
  }

  void open(_Screen next) {
    setState(() {
      game = SharifRushGame(menu: next == _Screen.menu);
      screen = next;
    });
  }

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
            if (!didPop) pause();
          },
          child: Scaffold(
              body: SafeArea(
                  child: Stack(fit: StackFit.expand, children: [
            GameWidget(game: game, key: ObjectKey(game)),
            AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: switch (screen) {
                  _Screen.menu => MainMenu(
                      profile: widget.storage.read(),
                      start: () => open(_Screen.preview)),
                  _Screen.preview =>
                    HudOverlay(score: 0, coins: 0, lives: 3, pause: pause),
                  _Screen.paused => PauseOverlay(
                      resume: resume,
                      restart: () => open(_Screen.preview),
                      menu: () => open(_Screen.menu)),
                })
          ]))),
        ),
      );
}
