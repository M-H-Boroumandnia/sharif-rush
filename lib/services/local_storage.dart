import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/player_profile.dart';

class LocalStorage {
  LocalStorage(this.preferences);

  final SharedPreferences preferences;
  static const _key = 'playerProfile';

  PlayerProfile read() {
    final raw = preferences.getString(_key);
    if (raw == null) return const PlayerProfile();
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return PlayerProfile(
        bestScore: data['bestScore'] as int, coins: data['coins'] as int);
  }

  Future<bool> save(PlayerProfile profile) => preferences.setString(
        _key,
        jsonEncode({'bestScore': profile.bestScore, 'coins': profile.coins}),
      );
}
