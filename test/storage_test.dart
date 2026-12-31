import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:campus_rush/models/player_profile.dart';
import 'package:campus_rush/services/local_storage.dart';

void main() {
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
