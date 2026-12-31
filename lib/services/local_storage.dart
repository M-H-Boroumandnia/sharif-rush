import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/character_model.dart';
import '../models/player_profile.dart';

class LocalStorage {
  LocalStorage(this.preferences);

  final SharedPreferences preferences;
  static const _key = 'playerProfile';

  PlayerProfile read() {
    final raw = preferences.getString(_key);
    if (raw == null) return const PlayerProfile();
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final ids = data['purchased'] as List? ?? const [];
    final purchased =
        Character.values.where((c) => ids.contains(c.storageId)).toSet();
    Character restore(Character fallback) => purchased.firstWhere(
          (c) =>
              c.role == fallback.role &&
              c.storageId == data[fallback.role.name],
          orElse: () => fallback,
        );
    return PlayerProfile(
        score: data['score'] as int? ?? 0,
        bestScore: data['bestScore'] as int,
        coins: data['coins'] as int,
        purchased: Set.unmodifiable(purchased),
        runner: restore(Character.computer),
        chaser: restore(Character.physics));
  }

  Future<bool> save(PlayerProfile profile) => preferences.setString(
        _key,
        jsonEncode({
          'score': profile.score,
          'bestScore': profile.bestScore,
          'coins': profile.coins,
          'runner': profile.runner.storageId,
          'chaser': profile.chaser.storageId,
          'purchased': profile.purchased.map((c) => c.storageId).toList()
        }),
      );
}
