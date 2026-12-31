# Sharif Rush

Sharif Rush is an offline Android endless runner built with Flutter and Flame. Race through a campus inspired by Sharif University of Technology, dodge barriers across three lanes, and collect everything from lecture notes to laptops.

<p align="center">
  <a href="docs/Sharif-Rush.mp4"><img src="docs/start.png" width="29%" alt="Start screen with the selected runner and chaser"></a>
  <a href="docs/Sharif-Rush.mp4"><img src="docs/run.png" width="29%" alt="Runner changing lanes to collect notes on campus"></a>
  <a href="docs/Sharif-Rush.mp4"><img src="docs/result.png" width="29%" alt="Game over with a new best score of 690"></a>
</p>

**[Download the Android APK](https://github.com/M-H-Boroumandnia/sharif-rush/releases/download/v0.1.0/app-release.apk)** · [Watch the gameplay demo (MP4, 26 seconds)](docs/Sharif-Rush.mp4) · [Technical report in Persian (PDF)](docs/Sharif-Rush-Report.pdf)

## How to play

Start in the middle lane with three lives. The runner moves automatically. Swipe left or right to move one lane at a time. Pedestrian bridges cast shadows across the road, and you can run safely beneath them.

- **Avoid barriers.** A hit costs one life. While the runner flashes for 1.5 seconds, you can still collect items without taking another hit.
- **Build your score.** Distance and collected coins count toward your score. The pace increases for the first 42 seconds, then stays at 2.2 times the starting speed.
- **Pause and resume.** Tap the pause button, press Android Back, or switch apps to pause. The run stays paused until you tap **Resume**.
- **Try again.** The third hit ends the run. **Restart** resets the run while keeping your best score, coin balance, and purchases.

## Character shop

Choose a runner and a chaser from 12 university majors. Computer Engineering and Physics are free. The other five characters in each role cost 25, 75, 125, 200, or 300 coins.

**Buy** unlocks and equips a character. Use **Select** to switch between unlocked characters for free. Each outfit has its own look and running animation. All characters share the same speed and collision rules.

## Run on Android

The project was tested with Flutter 3.24.4, Dart 3.5.4, and Android SDK 34. Connect an Android device with USB debugging enabled or start an emulator, then run these commands from the project root.

```sh
flutter pub get
flutter run
```

If your network blocks pub.dev, set the package mirror used for this build before running `flutter pub get`.

```sh
export PUB_HOSTED_URL=https://pub.flutter-io.cn
```

## Test and build

```sh
flutter analyze
flutter test
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. This coursework build uses the local Android debug key for signing. The installed game runs offline.

## Project structure

| Path | Contents |
| --- | --- |
| [lib/app](lib/app) | Screen changes, swipe input, and Android lifecycle handling |
| [lib/game](lib/game) | Flame game loop, campus rendering, spawning, collision detection, scoring, and overlays |
| [lib/features](lib/features) | Main menu, shop, and character artwork |
| [lib/models](lib/models) and [lib/services](lib/services) | Character and item definitions, player profile, and local saves |
| [test](test) | Gameplay, scrolling, interface, shop, and storage tests |

## Game assets

The campus, characters, and obstacles are drawn in Flutter Canvas. The game uses no audio files. The Android launcher icon comes from the [Flutter template](https://github.com/flutter/flutter/tree/3.24.4) (BSD-3-Clause). The interface uses [Roboto](https://github.com/googlefonts/roboto) (Apache 2.0) and recolored [Material Icons](https://github.com/google/material-design-icons) by Google under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), as distributed with Flutter.
