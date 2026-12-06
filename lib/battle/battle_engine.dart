// Boss battle combat math. Pure logic, no widgets, so the
// balance can be unit tested against the real sprite stat
// ranges in catalog.dart.
//
// Battles are party fights: the boy brings up to three
// sprites, one active at a time. Each party sprite keeps its
// own battle HP; a fainted sprite cannot re enter, and the
// battle is lost only when every party member has fainted.
// A battle round is one question. Correct: the active sprite
// attacks for playerDamage, and every third correct answer
// in a row adds the signature bonus. Wrong: the boss attacks
// the active sprite for enemyDamage, reduced by Defense,
// unless a shield charge blocks it.
//
// Boss strength pegs to the earned collection. Earned
// sprites rank by Power (Strength plus Defense plus HP).
// The peg sprite is the third strongest earned, or the
// weakest earned when fewer than three are earned. Boss
// attack starts from the peg Defense so an unblocked boss
// hit on the peg deals about half the peg HP stat, then
// grows 5 percent per tier. Boss HP is calibrated by
// simulation at each tier: the peg party (the peg plus the
// two strongest weaker sprites) is played against the boss
// at 70 percent accuracy with swap play (swap to the
// strongest standing sprite when the active one drops under
// 25 percent HP or faints), and HP is set at the boundary
// where that party just wins, eased 8 percent so the peg
// party wins narrowly at tier 1, with a small extra HP
// pressure of 1.5 percent per tier so later tiers tip the
// peg party to a narrow loss. HP is also capped at 88
// percent of the top party win boundary so the top three
// party wins with HP to spare, and a single peg sprite
// loses. Calibration checks those guards and clamps HP
// when a collection needs it.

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

  /// The collection sprite this boss was pegged to.
  final String pegSpriteId;

  const BossDef({
    required this.tier,
    required this.name,
    required this.maxHp,
    required this.attack,
    required this.sprite,
    this.pegSpriteId = '',
  });
}

/// The collection facts a boss is calibrated from: the peg
/// sprite, the top party of three, and the peg party (the
/// peg plus the two strongest weaker sprites).
class BossPeg {
  final SpriteDef peg;
  final List<SpriteDef> topParty;
  final List<SpriteDef> pegParty;

  const BossPeg({
    required this.peg,
    required this.topParty,
    required this.pegParty,
  });

  /// Rank earned sprites by Power and pick the peg parties.
  /// With no earned sprites, peg to the weakest catalog
  /// Common so boss maths never crashes before the first
  /// sprite exists.
  factory BossPeg.fromSprites(List<SpriteDef> earned) {
    if (earned.isEmpty) {
      final commons =
          spriteCatalog.where((s) => s.rarity == Rarity.common).toList()
            ..sort((a, b) => a.power.compareTo(b.power));
      final fallback = commons.first;
      return BossPeg(peg: fallback, topParty: [fallback], pegParty: [fallback]);
    }
    final ranked = List<SpriteDef>.of(earned)
      ..sort((a, b) => b.power.compareTo(a.power));
    final pegIndex = ranked.length >= 3 ? 2 : ranked.length - 1;
    final peg = ranked[pegIndex];
    final weaker = ranked.sublist(pegIndex + 1);
    final pegParty = <SpriteDef>[peg];
    for (final sprite in weaker) {
      if (pegParty.length >= 3) break;
      pegParty.add(sprite);
    }
    while (pegParty.length < 3 && weaker.isNotEmpty) {
      pegParty.add(weaker.last);
    }
    return BossPeg(
      peg: peg,
      topParty: ranked.take(3).toList(),
      pegParty: pegParty,
    );
  }
}

/// What happened in one battle round, for the battle screen
/// to animate and narrate.
class BattleEvent {
  final bool playerAttacked;
  final int damage;
  final bool signatureFired;
  final bool battleOver;
  final bool playerWon;
  final bool shieldBlocked;
  final bool activeFainted;

  const BattleEvent({
    required this.playerAttacked,
    required this.damage,
    required this.signatureFired,
    required this.battleOver,
    required this.playerWon,
    this.shieldBlocked = false,
    this.activeFainted = false,
  });
}

/// One party member and its battle HP for this battle.
class PartyFighter {
  final SpriteDef sprite;
  int hp;

  PartyFighter(this.sprite) : hp = playerMaxHp(sprite.hp);

  PartyFighter.withHp(this.sprite, this.hp);

  int get maxHp => playerMaxHp(sprite.hp);
  bool get fainted => hp <= 0;
}

/// Live state of one boss battle.
class BattleState {
  final List<PartyFighter> party;
  final BossDef boss;

  int activeIndex = 0;
  int enemyHp;
  int correctStreak = 0;
  int rounds = 0;
  bool over = false;
  bool won = false;

  /// Boss hits the shield will still block.
  int shieldCharges = 0;

  BattleState({required List<SpriteDef> fighters, required this.boss})
    : party = [for (final s in fighters) PartyFighter(s)],
      enemyHp = boss.maxHp;

  BattleState.restored({
    required this.party,
    required this.boss,
    required this.activeIndex,
    required this.enemyHp,
    required this.correctStreak,
    required this.rounds,
    required this.shieldCharges,
  }) : over = false,
       won = false;

  PartyFighter get active => party[activeIndex];
  SpriteDef get sprite => active.sprite;
  int get playerHp => active.hp;
  int get playerHpMax => active.maxHp;
  bool get allFainted => party.every((f) => f.fainted);

  /// Total party HP left across every member.
  int get partyHpLeft => party.fold(0, (sum, f) => sum + max(0, f.hp));

  /// Total party HP the battle started with.
  int get partyHpMax => party.fold(0, (sum, f) => sum + f.maxHp);

  /// Swap the active fighter. Fainted sprites cannot re enter.
  bool swapTo(int index) {
    if (index < 0 || index >= party.length) return false;
    if (party[index].fainted) return false;
    activeIndex = index;
    return true;
  }

  /// Restore HP to the active fighter, capped at its max.
  void healActive(int amount) {
    if (active.fainted || over) return;
    active.hp = min(active.maxHp, active.hp + amount);
  }

  /// Apply one answered question. Correct answers attack,
  /// with the signature move firing on every third correct
  /// answer in a row. Wrong answers let the boss attack the
  /// active fighter, unless a shield charge blocks the hit.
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
    if (shieldCharges > 0) {
      shieldCharges--;
      return const BattleEvent(
        playerAttacked: false,
        damage: 0,
        signatureFired: false,
        battleOver: false,
        playerWon: false,
        shieldBlocked: true,
      );
    }
    final damage = enemyDamage(boss.attack, sprite.defense);
    active.hp = max(0, active.hp - damage);
    final fainted = active.fainted;
    if (allFainted) {
      over = true;
      won = false;
    }
    return BattleEvent(
      playerAttacked: false,
      damage: damage,
      signatureFired: false,
      battleOver: over,
      playerWon: won,
      activeFainted: fainted,
    );
  }
}

/// The result of a simulated battle, with HP margins.
class BattleSimulation {
  final bool won;
  final int playerHpLeft;
  final int enemyHpLeft;
  final int rounds;

  const BattleSimulation({
    required this.won,
    required this.playerHpLeft,
    required this.enemyHpLeft,
    required this.rounds,
  });
}

bool _roundCorrect(int round, int correctPer20) =>
    (round * correctPer20) ~/ 20 > ((round - 1) * correctPer20) ~/ 20;

/// The swap policy used in simulations: when the active
/// fighter is fainted or under 25 percent HP, swap to the
/// strongest standing party member.
void _applySwapPolicy(BattleState state) {
  final active = state.active;
  final low = active.fainted || active.hp * 4 < active.maxHp;
  if (!low) return;
  var best = -1;
  var bestPower = -1;
  for (var i = 0; i < state.party.length; i++) {
    final fighter = state.party[i];
    if (fighter.fainted || i == state.activeIndex) continue;
    if (fighter.sprite.power > bestPower) {
      bestPower = fighter.sprite.power;
      best = i;
    }
  }
  if (best >= 0) state.swapTo(best);
}

/// Play a whole party battle at a fixed accuracy. Correct
/// rounds are spread evenly (Bresenham style) so streaks and
/// signature moves behave like real play at that accuracy.
/// [correctPer20] 14 means 70 percent correct.
BattleSimulation simulateParty(
  List<SpriteDef> fighters,
  BossDef boss, {
  int correctPer20 = 14,
  int maxRounds = 600,
}) {
  final state = BattleState(fighters: fighters, boss: boss);
  for (var round = 1; round <= maxRounds; round++) {
    _applySwapPolicy(state);
    state.answer(_roundCorrect(round, correctPer20));
    if (state.over) {
      return BattleSimulation(
        won: state.won,
        playerHpLeft: state.partyHpLeft,
        enemyHpLeft: state.enemyHp,
        rounds: state.rounds,
      );
    }
  }
  return BattleSimulation(
    won: false,
    playerHpLeft: state.partyHpLeft,
    enemyHpLeft: state.enemyHp,
    rounds: state.rounds,
  );
}

/// Play a whole solo battle at a fixed accuracy and report
/// whether the sprite wins.
bool simulateBattle(
  SpriteDef sprite,
  BossDef boss, {
  int correctPer20 = 14,
  int maxRounds = 600,
}) {
  return simulateParty(
    [sprite],
    boss,
    correctPer20: correctPer20,
    maxRounds: maxRounds,
  ).won;
}

/// Solo simulation with HP margins, for picker verdicts.
BattleSimulation simulateDetailed(
  SpriteDef sprite,
  BossDef boss, {
  int correctPer20 = 14,
}) {
  return simulateParty([sprite], boss, correctPer20: correctPer20);
}

/// Plain verdict for one sprite against a boss, from solo
/// simulation at 70 percent: a win with HP to spare is
/// favoured, a marginal win or loss is an even fight, and a
/// clear loss is outmatched.
enum BattleVerdict { favoured, even, outmatched }

BattleVerdict verdictFor(SpriteDef sprite, BossDef boss) {
  final sim = simulateDetailed(sprite, boss);
  if (sim.won) {
    return sim.playerHpLeft * 4 >= playerMaxHp(sprite.hp)
        ? BattleVerdict.favoured
        : BattleVerdict.even;
  }
  return sim.enemyHpLeft * 4 <= boss.maxHp
      ? BattleVerdict.even
      : BattleVerdict.outmatched;
}

/// Boss attack before tier escalation: chosen so an
/// unblocked hit on the peg deals about half the peg HP
/// stat, which makes a party of three last roughly twenty
/// rounds at 70 percent accuracy.
int baseBossAttack(SpriteDef peg) {
  final targetHit = max(2, (peg.hp * 0.5).round());
  final attack = (targetHit * 120 / (120 - peg.defense)).round();
  return max(6, attack);
}

BossDef _bossWith(int tier, int hp, int attack, SpriteDef peg) {
  final sprite = bossSprites[min(tier, bossSprites.length) - 1];
  return BossDef(
    tier: tier,
    name: sprite.name,
    maxHp: hp,
    attack: attack,
    sprite: sprite,
    pegSpriteId: peg.id,
  );
}

/// Largest boss HP at which [party] still wins at 70
/// percent against [attack], by binary search. Winning is
/// monotone in boss HP, so the boundary is exact.
int _hpBoundary(List<SpriteDef> party, int tier, int attack, SpriteDef peg) {
  bool winsAt(int hp) =>
      simulateParty(party, _bossWith(tier, hp, attack, peg)).won;
  var lo = 1;
  var hi = 200000;
  if (!winsAt(lo)) return lo;
  while (lo < hi) {
    final mid = (lo + hi + 1) ~/ 2;
    if (winsAt(mid)) {
      lo = mid;
    } else {
      hi = mid - 1;
    }
  }
  return lo;
}

/// The boss faced after [wins] victories, pegged to the
/// earned collection. Tier is wins plus one; the boss ladder
/// names repeat the final boss past tier 10 while attack
/// keeps growing 5 percent per tier.
BossDef bossForWins(int wins, {BossPeg? peg}) {
  final tier = wins + 1;
  final pegInfo = peg ?? BossPeg.fromSprites(const []);
  final pegSprite = pegInfo.peg;
  final attack = (baseBossAttack(pegSprite) * pow(1.05, tier - 1)).round();

  // HP near the boundary where the peg party just wins,
  // eased 8 percent so the peg party wins narrowly at tier
  // 1, plus a small tier pressure so later tiers tip it
  // toward a narrow loss.
  var hp = _hpBoundary(pegInfo.pegParty, tier, attack, pegSprite);
  hp = (hp * 0.92 * (1 + 0.015 * (tier - 1))).round();

  // Guard: the top party must win with HP to spare. Cap HP
  // at 80 percent of its own win boundary.
  final topBoundary = _hpBoundary(pegInfo.topParty, tier, attack, pegSprite);
  final topCap = (topBoundary * 0.80).round();
  if (hp > topCap) hp = topCap;

  // Guard: a single peg sprite must lose. When it would
  // win, raise HP to just past its boundary, unless that
  // would break the top party guard.
  final soloBoundary = _hpBoundary([pegSprite], tier, attack, pegSprite);
  if (hp <= soloBoundary) {
    final raised = soloBoundary + 1;
    if (raised <= topCap) hp = raised;
  }

  return _bossWith(tier, max(10, hp), attack, pegSprite);
}
