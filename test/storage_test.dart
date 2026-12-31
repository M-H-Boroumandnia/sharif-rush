import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sharif_rush/game/systems/score_manager.dart';
import 'package:sharif_rush/models/character_model.dart';
import 'package:sharif_rush/models/player_profile.dart';
import 'package:sharif_rush/services/local_storage.dart';

void main() {
  test('old profiles keep totals and start with both free characters',
      () async {
    SharedPreferences.setMockInitialValues(
        {'playerProfile': '{"bestScore":431,"coins":24}'});
    final profile = LocalStorage(await SharedPreferences.getInstance()).read();
    expect(profile.runner, Character.student);
    expect(profile.chaser, Character.guard);
    expect(profile.choose(Character.athlete), isNull);
    expect(profile.choose(Character.professor), isNull);
    expect(profile.coins, 24);
    expect(profile.bestScore, 431);
  });

  test('every unlock costs exactly once and persists through score saves',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorage(prefs);
    var profile = const PlayerProfile(coins: 1450, bestScore: 431);
    for (final c in Character.values.where((c) => c.price > 0)) {
      final balance = profile.coins;
      profile = profile.choose(c)!;
      expect(profile.coins, balance - c.price);
      expect(profile.choose(c), isNull);
    }
    expect(profile.coins, 0);
    final run = ScoreManager(profile)
      ..coins = 10
      ..update(1);
    await storage.save(run.profile);
    await prefs.reload();
    profile = storage.read();
    expect(profile.bestScore, 431);
    expect(profile.coins, 10);
    expect(profile.score, 120);
    expect(profile.runner, Character.graduate);
    expect(profile.chaser, Character.dean);
    for (final c in Character.values) {
      expect(profile.owns(c), isTrue);
      profile = profile.choose(c)!;
      expect(profile.coins, 10);
    }
  });

  test('profile starts empty and restores both independent totals', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorage(prefs);
    expect(storage.read().bestScore, 0);
    expect(storage.read().coins, 0);
    expect(await storage.save(const PlayerProfile(bestScore: 431, coins: 15)),
        isTrue);
    await prefs.reload();
    final restored = LocalStorage(prefs).read();
    expect(restored.bestScore, 431);
    expect(restored.coins, 15);
  });
}
