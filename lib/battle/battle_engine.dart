// Boss battle combat math. Pure logic, no widgets, so the balance
// can be unit tested against the real sprite stat ranges in
// catalog.dart.
//
// Balance derivation (from the shipped stat ranges):
//   Common STR 30 to 55, DEF 22 to 58, HP 30 to 46
//   Rare STR 52 to 84, DEF 40 to 68, HP 48 to 72
//   Epic STR 70 to 94, DEF 60 to 94, HP 66 to 94
//   Legendary STR 94 to 99, DEF 82 to 92, HP 90 to 98
//
// A battle round is one question. Correct: the sprite attacks for
// playerDamage, and every third correct answer in a row adds the
// signature bonus. Wrong: the boss attacks for enemyDamage, reduced
// by Defense. Because damage only lands on wrong answers, "can a
// sprite beat this boss" is judged at a realistic accuracy: the
// simulate function plays a repeating 70 percent correct pattern
// (14 of every 20 rounds correct, spread evenly) with real streak
// and signature rules. The boss table below was tuned so that at
// 70 percent:
//   Boss 1 falls to even the weakest Common sprite.
//   Boss 5 outlasts the best Common sprite but falls to a mid Rare.
//   Boss 7 outlasts a mid Rare but falls to an Epic.
//   Boss 9 needs a strong Epic.
//   Boss 10 needs a tank Epic or a Legendary.
// After Boss 10 the final boss repeats with gentle scaling: HP
// grows 7 percent per win and attack grows by 4 per win.

import 'dart:math';

import '../sprites/catalog.dart';
import 'bosses.dart';

/// Damage a correct answer deals, from the sprite Strength stat.
int playerDamage(int strength) => max(4, (strength * 0.26).round());

/// Extra damage when the signature move fires.
int signatureBonus(int strength) => (strength * 0.34).round();

/// The sprite battle HP pool, from its HP stat.
int playerMaxHp(int hp) => hp * 3;

/// Damage a wrong answer takes. Defense cuts boss attack: at
/// Defense 0 the full attack lands, at Defense 100 only a sixth.
int enemyDamage(int bossAttack, int defense) =>
    max(2, (bossAttack * (120 - defense) / 120).round());

/// One boss tier: name, hit points, attack, and its sprite art.
class BossDef {
  final int tier;
  final String name;
  final int maxHp;
  final int attack;
  final SpriteDef sprite;

  const BossDef({
    required this.tier,
    required this.name,
    required this.maxHp,
    required this.attack,
    required this.sprite,
  });
}

/// Base boss table, tiers 1 to 10: (maxHp, attack).
const List<(int, int)> bossTable = [
  (60, 12),
  (95, 16),
  (135, 22),
  (175, 28),
  (230, 38),
  (290, 46),
  (360, 54),
  (440, 62),
  (530, 70),
  (600, 74),
];

/// The boss faced after [wins] victories. Tier 10 repeats with
/// gentle scaling so battles never run out.
BossDef bossForWins(int wins) {
  final tier = wins + 1;
  if (tier <= bossTable.length) {
    final (hp, atk) = bossTable[tier - 1];
    return BossDef(
      tier: tier,
      name: bossSprites[tier - 1].name,
      maxHp: hp,
      attack: atk,
      sprite: bossSprites[tier - 1],
    );
  }
  final extra = tier - bossTable.length;
  final (baseHp, baseAtk) = bossTable.last;
  return BossDef(
    tier: tier,
    name: bossSprites.last.name,
    maxHp: (baseHp * pow(1.07, extra)).round(),
    attack: baseAtk + 4 * extra,
    sprite: bossSprites.last,
  );
}

/// What happened in one battle round, for the battle screen to
/// animate and narrate.
class BattleEvent {
  final bool playerAttacked;
  final int damage;
  final bool signatureFired;
  final bool battleOver;
  final bool playerWon;

  const BattleEvent({
    required this.playerAttacked,
    required this.damage,
    required this.signatureFired,
    required this.battleOver,
    required this.playerWon,
  });
}

/// Live state of one boss battle.
class BattleState {
  final SpriteDef sprite;
  final BossDef boss;

  int playerHp;
  int enemyHp;
  int correctStreak = 0;
  int rounds = 0;
  bool over = false;
  bool won = false;

  BattleState({required this.sprite, required this.boss})
      : playerHp = playerMaxHp(sprite.hp),
        enemyHp = boss.maxHp;

  int get playerHpMax => playerMaxHp(sprite.hp);

  /// Apply one answered question. Correct answers attack, with the
  /// signature move firing on every third correct answer in a row.
  /// Wrong answers let the boss attack.
  BattleEvent answer(bool correct) {
    if (over) {
      return BattleEvent(
        playerAttacked: correct,
        damage: 0,
        signatureFired: false,
        battleOver: true,
        playerWon: won,
      );
    }
    rounds++;
    if (correct) {
      correctStreak++;
      final signature = correctStreak >= 3;
      var damage = playerDamage(sprite.strength);
      if (signature) {
        damage += signatureBonus(sprite.strength);
        correctStreak = 0;
      }
      enemyHp = max(0, enemyHp - damage);
      if (enemyHp == 0) {
        over = true;
        won = true;
      }
      return BattleEvent(
        playerAttacked: true,
        damage: damage,
        signatureFired: signature,
        battleOver: over,
        playerWon: won,
      );
    }
    correctStreak = 0;
    final damage = enemyDamage(boss.attack, sprite.defense);
    playerHp = max(0, playerHp - damage);
    if (playerHp == 0) {
      over = true;
      won = false;
    }
    return BattleEvent(
      playerAttacked: false,
      damage: damage,
      signatureFired: false,
      battleOver: over,
      playerWon: won,
    );
  }
}

/// Play a whole battle at a fixed accuracy and report whether the
/// sprite wins. Correct rounds are spread evenly (Bresenham style)
/// so streaks and signature moves behave like real play at that
/// accuracy. [correctPer20] 14 means 70 percent correct.
bool simulateBattle(
  SpriteDef sprite,
  BossDef boss, {
  int correctPer20 = 14,
  int maxRounds = 400,
}) {
  final state = BattleState(sprite: sprite, boss: boss);
  for (var round = 1; round <= maxRounds; round++) {
    final correct =
        (round * correctPer20) ~/ 20 > ((round - 1) * correctPer20) ~/ 20;
    state.answer(correct);
    if (state.over) return state.won;
  }
  return false;
}
