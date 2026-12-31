import 'character_model.dart';

class PlayerProfile {
  const PlayerProfile(
      {this.bestScore = 0,
      this.score = 0,
      this.coins = 0,
      this.runner = Character.computer,
      this.chaser = Character.physics,
      this.purchased = const {}});

  final int bestScore, score;
  final int coins;
  final Character runner;
  final Character chaser;
  final Set<Character> purchased;

  bool owns(Character character) =>
      character.price == 0 || purchased.contains(character);
  bool selected(Character character) =>
      runner == character || chaser == character;

  PlayerProfile? choose(Character character) {
    final cost = owns(character) ? 0 : character.price;
    if (coins < cost || selected(character)) return null;
    return PlayerProfile(
      bestScore: bestScore,
      score: score,
      coins: coins - cost,
      runner: character.role == Role.runner ? character : runner,
      chaser: character.role == Role.chaser ? character : chaser,
      purchased:
          cost == 0 ? purchased : Set.unmodifiable({...purchased, character}),
    );
  }

  PlayerProfile withTotals(
          {required int score, required int bestScore, required int coins}) =>
      PlayerProfile(
        bestScore: bestScore,
        score: score,
        coins: coins,
        runner: runner,
        chaser: chaser,
        purchased: purchased,
      );
}
