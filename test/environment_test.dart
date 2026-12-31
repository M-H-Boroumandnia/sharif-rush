import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/components/environment.dart';

void main() {
  test('both sides scroll with the road across tile boundaries', () async {
    final scene = Environment()..onGameResize(Vector2(400, 800));
    Future<Uint8List> frame(int pixels) async {
      scene.distance = pixels / 800;
      final recorder = PictureRecorder();
      scene.render(Canvas(recorder));
      final picture = recorder.endRecording();
      final image = await picture.toImage(400, 800);
      final data = await image.toByteData();
      image.dispose();
      picture.dispose();
      return data!.buffer.asUint8List();
    }

    const stride = 400 * 4;
    final initial = await frame(0);
    expect(await frame(320 * Environment.districts.length),
        orderedEquals(initial));
    for (int i = 1; i < Environment.districts.length; i++) {
      final next = await frame(320 * i);
      expect(listEquals(next, initial), isFalse);
    }
    for (final offset in [
      0,
      30,
      200,
      for (int i = 1; i <= Environment.districts.length; i++) 320 * i + 30
    ]) {
      final before = await frame(offset);
      final after = await frame(offset + 20);
      for (var y = 0; y < 800; y++) {
        int red(int x) => after[y * stride + x * 4];
        final stripe = red(157) > 105;
        expect(red(243) > 105, stripe);
        expect(red(69) < 200, stripe);
        expect(red(330) < 200, stripe);
      }
      for (final (start, end) in [(0, 71), (71, 329), (329, 400)]) {
        var error = 0;
        for (var y = 0; y < 780; y++) {
          for (var i = y * stride + start * 4; i < y * stride + end * 4; i++) {
            error += (before[i] - after[i + 20 * stride]).abs();
          }
        }
        final meanChannelError = error / (780 * (end - start) * 4);
        expect(meanChannelError, lessThan(.05),
            reason: 'Columns $start to $end after scrolling from $offset');
      }
    }
  });
}
