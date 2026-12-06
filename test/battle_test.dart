// Boss battle tests: combat math against the real sprite stat
// ranges, boss scaling thresholds at 70 percent accuracy,
// trigger counting, win and lose outcomes, progress credit
// through the existing unlock logic, save migration from a
// v1.9.0 shaped save, boss art validity, and the no dash rule.

import 'package:cobus_math_tutor/battle/battle_engine.dart';
import 'package:cobus_math_tutor/battle/bosses.dart';
import 'package:cobus_math_tutor/content/all.dart';
import 'package:cobus_math_tutor/models.dart';
import 'package:cobus_math_tutor/screens/battle.dart';
import 'package:cobus_math_tutor/services.dart';
import 'package:cobus_math_tutor/sprites/accomplishments.dart';
import 'package:cobus_math_tutor/sprites/catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<SpriteDef> _byRarity(Rarity rarity) =>
    spriteCatalog.where((s) => s.rarity == rarity).toList();

SpriteDef _strongest(List<SpriteDef> sprites) =>
    sprites.reduce((a, b) => a.power >= b.power ? a : b);

SpriteDef _weakest(List<SpriteDef> sprites) =>
    sprites.reduce((a, b) => a.power <= b.power ? a : b);

Future<ProgressService> _service(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return ProgressService(prefs);
}

MathExercise _aDrill() => exercisesFor(GradeLevel.five, Strand.number)
    .firstWhere((e) => e.isDrill);

Future<void> _answerCorrectly(ProgressService progress, int times) async {
  final drill = _aDrill();
  for (var i = 0; i < times; i++) {
    await progress.recordOutcome(
      exercise: drill,
      correct: true,
      comeback: false,
    );
  }
}

void main() {
  group('combat math', () {
    test('player damage comes from Strength', () {
      expect(playerDamage(30), 8);
      expect(playerDamage(55), 14);
      expect(playerDamage(99), 26);
      expect(playerDamage(1), 4, reason: 'damage never drops below 4');
    });

    test('signature bonus comes from Strength', () {
      expect(signatureBonus(55), 19);
      expect(signatureBonus(99), 34);
    });

    test('player HP pool comes from the HP stat', () {
      expect(playerMaxHp(46), 138);
      expect(playerMaxHp(98), 294);
    });

    test('defense reduces boss damage', () {
      expect(enemyDamage(12, 22), 10);
      expect(enemyDamage(38, 58), 20);
      expect(enemyDamage(78, 88), 21);
      expect(enemyDamage(78, 0), 78, reason: 'no defense takes full damage');
      expect(enemyDamage(2, 100), 2, reason: 'damage never drops below 2');
    });

    test('signature fires on every third correct in a row', () {
      final sprite = _strongest(_byRarity(Rarity.common));
      final battle = BattleState(sprite: sprite, boss: bossForWins(0));
      final first = battle.answer(true);
      final second = battle.answer(true);
      final third = battle.answer(true);
      expect(first.signatureFired, isFalse);
      expect(second.signatureFired, isFalse);
      expect(third.signatureFired, isTrue);
      expect(
        third.damage,
        playerDamage(sprite.strength) + signatureBonus(sprite.strength),
      );
      expect(battle.correctStreak, 0, reason: 'streak resets after firing');
    });

    test('a wrong answer resets the signature streak', () {
      final sprite = _strongest(_byRarity(Rarity.common));
      final battle = BattleState(sprite: sprite, boss: bossForWins(0));
      battle.answer(true);
      battle.answer(true);
      battle.answer(false);
      final next = battle.answer(true);
      expect(next.signatureFired, isFalse);
      expect(battle.correctStreak, 1);
    });
  });

  group('boss scaling', () {
    test('tiers run 1 to 10 then scale gently', () {
      expect(bossForWins(0).tier, 1);
      expect(bossForWins(0).maxHp, 60);
      expect(bossForWins(9).tier, 10);
      expect(bossForWins(9).maxHp, 600);
      expect(bossForWins(9).attack, 74);
      final eleven = bossForWins(10);
      expect(eleven.tier, 11);
      expect(eleven.maxHp, 642);
      expect(eleven.attack, 78);
      expect(eleven.sprite.id, bossSprites.last.id);
      expect(bossForWins(15).attack, 98);
    });

    test('boss HP and attack grow every tier', () {
      for (var wins = 0; wins < 20; wins++) {
        final a = bossForWins(wins);
        final b = bossForWins(wins + 1);
        expect(b.maxHp, greaterThan(a.maxHp), reason: 'tier ${a.tier}');
        expect(b.attack, greaterThan(a.attack), reason: 'tier ${a.tier}');
      }
    });
  });

  group('balance at 70 percent accuracy', () {
    test('every Common sprite beats Boss 1', () {
      for (final sprite in _byRarity(Rarity.common)) {
        expect(
          simulateBattle(sprite, bossForWins(0)),
          isTrue,
          reason: sprite.name,
        );
      }
    });

    test('no Common sprite can outlast Boss 5', () {
      for (final sprite in _byRarity(Rarity.common)) {
        expect(
          simulateBattle(sprite, bossForWins(4)),
          isFalse,
          reason: sprite.name,
        );
      }
    });

    test('a mid Rare beats Boss 5 but not Boss 7', () {
      final rares = _byRarity(Rarity.rare)
        ..sort((a, b) => a.power.compareTo(b.power));
      final mid = rares[rares.length ~/ 2];
      expect(simulateBattle(mid, bossForWins(4)), isTrue, reason: mid.name);
      expect(simulateBattle(mid, bossForWins(6)), isFalse, reason: mid.name);
    });

    test('every Epic beats Boss 7', () {
      for (final sprite in _byRarity(Rarity.epic)) {
        expect(
          simulateBattle(sprite, bossForWins(6)),
          isTrue,
          reason: sprite.name,
        );
      }
    });

    test('the top tier needs a strong Epic or better', () {
      final epics = _byRarity(Rarity.epic);
      expect(simulateBattle(_weakest(epics), bossForWins(9)), isFalse);
      expect(simulateBattle(_strongest(epics), bossForWins(9)), isTrue);
      for (final sprite in _byRarity(Rarity.legendary)) {
        expect(
          simulateBattle(sprite, bossForWins(9)),
          isTrue,
          reason: sprite.name,
        );
      }
    });

    test('the strongest Legendary keeps winning past tier 10', () {
      final best = _strongest(_byRarity(Rarity.legendary));
      expect(simulateBattle(best, bossForWins(11)), isTrue);
    });

    test('perfect play always wins, even with the weakest Common', () {
      final weakest = _weakest(_byRarity(Rarity.common));
      expect(
        simulateBattle(weakest, bossForWins(9), correctPer20: 20),
        isTrue,
      );
    });
  });

  group('win and lose outcomes', () {
    test('correct answers bring the boss to zero and win', () {
      final sprite = _strongest(_byRarity(Rarity.legendary));
      final battle = BattleState(sprite: sprite, boss: bossForWins(0));
      BattleEvent? event;
      while (!battle.over) {
        event = battle.answer(true);
      }
      expect(battle.won, isTrue);
      expect(battle.enemyHp, 0);
      expect(event!.battleOver, isTrue);
      expect(event.playerWon, isTrue);
    });

    test('wrong answers bring the sprite to zero and lose', () {
      final sprite = _weakest(_byRarity(Rarity.common));
      final battle = BattleState(sprite: sprite, boss: bossForWins(9));
      BattleEvent? event;
      while (!battle.over) {
        event = battle.answer(false);
      }
      expect(battle.won, isFalse);
      expect(battle.playerHp, 0);
      expect(event!.playerWon, isFalse);
    });

    test('answers after the battle ends change nothing', () {
      final sprite = _strongest(_byRarity(Rarity.legendary));
      final battle = BattleState(sprite: sprite, boss: bossForWins(0));
      while (!battle.over) {
        battle.answer(true);
      }
      final hp = battle.playerHp;
      final event = battle.answer(false);
      expect(battle.playerHp, hp);
      expect(event.damage, 0);
    });
  });

  group('battle trigger and rewards', () {
    test('a battle opens after 10 correct answers', () async {
      final progress = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
        'spritesSeeded': true,
        'spriteUnlocked': [spriteCatalog.first.id],
      });
      expect(progress.battleAvailable, isFalse);
      await _answerCorrectly(progress, 9);
      expect(progress.battleAvailable, isFalse);
      expect(progress.battleCorrectNeeded, 1);
      await _answerCorrectly(progress, 1);
      expect(progress.battleAvailable, isTrue);
    });

    test('no battle without an earned sprite', () async {
      final progress = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
        'spritesSeeded': true,
        'battleCorrectSince': 25,
      });
      expect(progress.battleAvailable, isFalse);
    });

    test('battle answers do not feed the next trigger', () async {
      final progress = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
        'spritesSeeded': true,
        'spriteUnlocked': [spriteCatalog.first.id],
        'battleCorrectSince': 10,
      });
      await progress.recordOutcome(
        exercise: _aDrill(),
        correct: true,
        comeback: false,
        countTowardBattle: false,
      );
      expect(progress.battleCorrectSince, 10);
      expect(progress.totalCorrectAll, 1, reason: 'practice still counts');
    });

    test('a win grants 5 credit and resets the counter to 10', () async {
      final progress = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
        'spritesSeeded': true,
        'spriteUnlocked': [spriteCatalog.first.id],
        'battleCorrectSince': 10,
      });
      await progress.recordBattleWin();
      expect(progress.battleWins, 1);
      expect(progress.battleCredit, 5);
      expect(progress.battleCorrectSince, 0);
      expect(progress.battleThreshold, 10);
      expect(progress.nextBoss.tier, 2);
      expect(progress.spriteStats.totalCorrect, progress.totalCorrectAll + 5);
    });

    test('win credit advances milestones through the unlock logic',
        () async {
      final progress = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
        'spritesSeeded': true,
        'correct_number': 46,
        'spriteUnlocked': <String>[],
      });
      expect(progress.spriteStats.totalCorrect, 46);
      final granted = await progress.recordBattleWin();
      expect(progress.spriteStats.totalCorrect, 51);
      final milestone = spriteForAccomplishment('correct50');
      expect(milestone, isNotNull);
      expect(progress.isUnlocked(milestone!.id), isTrue);
      expect(granted.map((s) => s.id), contains(milestone.id));
    });

    test('a loss takes nothing away and retries after 5 correct', () async {
      final progress = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
        'spritesSeeded': true,
        'spriteUnlocked': [spriteCatalog.first.id],
        'spriteBestRun': 7,
        'battleCorrectSince': 10,
        'battleWins': 2,
      });
      await progress.recordBattleLoss();
      expect(progress.battleWins, 2, reason: 'wins are kept');
      expect(progress.unlockedCount, 1, reason: 'sprites are kept');
      expect(progress.spriteStats.bestRun, 7, reason: 'streaks are kept');
      expect(progress.battleThreshold, 5);
      expect(progress.battleAvailable, isFalse);
      await _answerCorrectly(progress, 5);
      expect(progress.battleAvailable, isTrue);
      expect(progress.nextBoss.tier, 3, reason: 'same boss waits for a rematch');
    });

    test('chosen sprite persists and defaults to the strongest', () async {
      final weak = _weakest(_byRarity(Rarity.common));
      final strong = _strongest(_byRarity(Rarity.epic));
      final progress = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
        'spritesSeeded': true,
        'spriteUnlocked': [weak.id, strong.id],
      });
      expect(progress.defaultBattleSprite!.id, strong.id);
      await progress.setBattleChosenSprite(weak.id);
      expect(progress.defaultBattleSprite!.id, weak.id);
    });
  });

  group('save migration', () {
    test('a v1.9.0 save loads with battles starting fresh', () async {
      final progress = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 6,
        'correct_number': 120,
        'total_number': 150,
        'spritesSeeded': true,
        'spriteUnlocked': [spriteCatalog.first.id, spriteCatalog[1].id],
        'spriteBestRun': 9,
      });
      expect(progress.battleCorrectSince, 0);
      expect(progress.battleThreshold, 10);
      expect(progress.battleWins, 0);
      expect(progress.battleCredit, 0);
      expect(progress.battleChosenSpriteId, isNull);
      expect(progress.battleAvailable, isFalse);
      expect(
        progress.spriteStats.totalCorrect,
        120,
        reason: 'existing totals are untouched',
      );
      await _answerCorrectly(progress, 10);
      expect(progress.battleAvailable, isTrue);
    });
  });

  group('boss art', () {
    test('ten bosses with valid 16 by 16 grids and glowing pixels', () {
      expect(bossSprites.length, 10);
      final ids = <String>{};
      for (final boss in bossSprites) {
        expect(ids.add(boss.id), isTrue, reason: boss.id);
        expect(boss.grid.length, 16, reason: boss.id);
        final used = <int>{};
        for (final row in boss.grid) {
          expect(row.length, 16, reason: boss.id);
          for (final ch in row.split('')) {
            if (ch == '.') continue;
            final index = paletteIndexOf(ch);
            expect(index, lessThan(boss.palette.length), reason: boss.id);
            used.add(index);
          }
        }
        expect(
          boss.glowIndices.any(used.contains),
          isTrue,
          reason: '${boss.id} needs glowing pixels',
        );
      }
    });

    test('bosses never collide with collectible sprites or unlocks', () {
      final catalogIds = spriteCatalog.map((s) => s.id).toSet();
      final accomplishmentIds =
          accomplishments.map((a) => a.id).toSet();
      for (final boss in bossSprites) {
        expect(catalogIds.contains(boss.id), isFalse, reason: boss.id);
        expect(
          accomplishmentIds.contains(boss.accomplishmentId),
          isFalse,
          reason: boss.id,
        );
      }
    });
  });

  group('no dash rule', () {
    test('battle strings carry no dashes', () {
      for (final s in allBattleStrings()) {
        expect(s.contains('-'), isFalse, reason: s);
        expect(s.contains('\u2014'), isFalse, reason: s);
        expect(s.contains('\u2013'), isFalse, reason: s);
      }
    });

    test('boss names and moves carry no dashes', () {
      for (final boss in bossSprites) {
        expect(boss.name.contains('-'), isFalse, reason: boss.name);
        expect(boss.moveName.contains('-'), isFalse, reason: boss.moveName);
        expect(
          boss.moveDescription.contains('-'),
          isFalse,
          reason: boss.moveDescription,
        );
      }
    });
  });
}
