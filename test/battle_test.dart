// Boss battle tests: combat math against the real sprite
// stat ranges, collection peg calibration under the party
// model at 70 percent accuracy, earning topic capture,
// trigger counting, win and lose outcomes, progress credit
// through the existing unlock logic, skill points from
// clean streaks, save migration from v1.9.0 and v1.10.0
// shaped saves, boss art validity, and the no dash rule.

import 'package:cobus_math_tutor/battle/battle_engine.dart';
import 'package:cobus_math_tutor/battle/bosses.dart';
import 'package:cobus_math_tutor/content/all.dart';
import 'package:cobus_math_tutor/models.dart';
import 'package:cobus_math_tutor/screens/battle.dart';
import 'package:cobus_math_tutor/services.dart';
import 'package:cobus_math_tutor/sprite_skills.dart';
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

SpriteDef _sprite(String id) => spriteById(id);

Future<ProgressService> _service(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return ProgressService(prefs);
}

MathExercise _aDrill() =>
    exercisesFor(GradeLevel.five, Strand.number).firstWhere((e) => e.isDrill);

List<MathExercise> _topicDrills(String topic) =>
    exercisesFor(GradeLevel.five, Strand.number)
        .where((e) => e.isDrill && e.topic == topic)
        .toList();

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

Future<void> _answerInTopic(
  ProgressService progress,
  String topic,
  int times, {
  bool correct = true,
}) async {
  final drills = _topicDrills(topic);
  for (var i = 0; i < times; i++) {
    await progress.recordOutcome(
      exercise: drills[i % drills.length],
      correct: correct,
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
      final battle = BattleState(fighters: [sprite], boss: bossForWins(0));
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
      final battle = BattleState(fighters: [sprite], boss: bossForWins(0));
      battle.answer(true);
      battle.answer(true);
      battle.answer(false);
      final next = battle.answer(true);
      expect(next.signatureFired, isFalse);
      expect(battle.correctStreak, 1);
    });

    test('shield charges block boss hits one at a time', () {
      final sprite = _strongest(_byRarity(Rarity.common));
      final battle = BattleState(fighters: [sprite], boss: bossForWins(0));
      battle.shieldCharges = 2;
      final first = battle.answer(false);
      expect(first.shieldBlocked, isTrue);
      expect(first.damage, 0);
      expect(battle.playerHp, battle.playerHpMax);
      final second = battle.answer(false);
      expect(second.shieldBlocked, isTrue);
      final third = battle.answer(false);
      expect(third.shieldBlocked, isFalse);
      expect(third.damage, greaterThan(0));
      expect(battle.playerHp, lessThan(battle.playerHpMax));
    });

    test('mend restores HP capped at max', () {
      final sprite = _sprite('magma_titan');
      final battle = BattleState(fighters: [sprite], boss: bossForWins(0));
      battle.answer(false);
      final hurt = battle.playerHp;
      battle.healActive(mendAmount(sprite));
      expect(battle.playerHp, greaterThan(hurt));
      battle.healActive(10000);
      expect(battle.playerHp, battle.playerHpMax);
    });
  });

  group('party battles', () {
    test('a fainted fighter cannot re enter and the party fights on', () {
      final weak = _weakest(_byRarity(Rarity.common));
      final strong = _strongest(_byRarity(Rarity.legendary));
      final boss = bossForWins(
        7,
        peg: BossPeg.fromSprites([weak, strong]),
      );
      final battle = BattleState(fighters: [weak, strong], boss: boss);
      var guard = 0;
      while (!battle.active.fainted && guard < 100) {
        battle.answer(false);
        guard++;
      }
      expect(battle.active.fainted, isTrue);
      expect(battle.over, isFalse, reason: 'the party still stands');
      expect(battle.swapTo(0), isFalse, reason: 'fainted cannot re enter');
      expect(battle.swapTo(1), isTrue);
      expect(battle.sprite.id, strong.id);
      expect(battle.playerHp, playerMaxHp(strong.hp));
    });

    test('the battle is lost only when every party member faints', () {
      final weak = _weakest(_byRarity(Rarity.common));
      final boss = bossForWins(9, peg: BossPeg.fromSprites([weak]));
      final battle = BattleState(fighters: [weak, weak], boss: boss);
      var guard = 0;
      while (!battle.over && guard < 200) {
        if (battle.active.fainted) battle.swapTo(1);
        battle.answer(false);
        guard++;
      }
      expect(battle.over, isTrue);
      expect(battle.won, isFalse);
      expect(battle.allFainted, isTrue);
    });

    test('each fighter keeps its own HP across swaps', () {
      final a = _sprite('volt_pup');
      final b = _sprite('iron_beetle');
      final battle = BattleState(fighters: [a, b], boss: bossForWins(0));
      battle.answer(false);
      final aHp = battle.party[0].hp;
      expect(aHp, lessThan(battle.party[0].maxHp));
      battle.swapTo(1);
      battle.answer(false);
      battle.swapTo(0);
      expect(battle.party[0].hp, aHp, reason: 'HP waits where it was left');
      expect(battle.party[1].hp, lessThan(battle.party[1].maxHp));
    });
  });

  group('boss peg', () {
    test('peg is the third strongest, or the weakest under three', () {
      final one = BossPeg.fromSprites([_sprite('volt_pup')]);
      expect(one.peg.id, 'volt_pup');
      final two = BossPeg.fromSprites([
        _sprite('iron_beetle'),
        _sprite('volt_pup'),
      ]);
      expect(two.peg.id, 'volt_pup', reason: 'weakest of two');
      final five = BossPeg.fromSprites([
        _sprite('iron_beetle'),
        _sprite('scrap_wolf'),
        _sprite('volt_pup'),
        _sprite('rust_runner'),
        _sprite('shadow_kit'),
      ]);
      expect(five.peg.id, 'volt_pup', reason: 'third strongest of five');
      expect(five.topParty.map((s) => s.id), [
        'iron_beetle',
        'scrap_wolf',
        'volt_pup',
      ]);
      expect(five.pegParty.map((s) => s.id), [
        'volt_pup',
        'rust_runner',
        'shadow_kit',
      ]);
    });

    test('boss falls back to a Common peg with no sprites earned', () {
      final boss = bossForWins(0);
      expect(boss.tier, 1);
      expect(boss.name, 'Scrap Hound');
      expect(boss.maxHp, greaterThan(0));
      expect(boss.pegSpriteId, _weakest(_byRarity(Rarity.common)).id);
    });

    test('boss names follow the ladder and repeat the final boss', () {
      expect(bossForWins(0).name, 'Scrap Hound');
      expect(bossForWins(9).tier, 10);
      expect(bossForWins(9).name, 'The Final Engine');
      expect(bossForWins(12).tier, 13);
      expect(bossForWins(12).name, 'The Final Engine');
    });

    // Sample collections across the game: an early Common
    // set, a mid mixed set, and a late Legendary set.
    final collections = <String, List<SpriteDef>>{
      'early commons': [
        _sprite('iron_beetle'),
        _sprite('scrap_wolf'),
        _sprite('volt_pup'),
        _sprite('rust_runner'),
        _sprite('shadow_kit'),
        _sprite('circuit_crow'),
      ],
      'mid mixed': [
        _sprite('magma_titan'),
        _sprite('iron_warden'),
        _sprite('war_circuit'),
        _sprite('obsidian_drake'),
        _sprite('ghost_reactor'),
        _sprite('plasma_wyrm'),
        _sprite('hex_hound'),
        _sprite('night_circuit'),
        _sprite('razor_circuit'),
        _sprite('neon_raptor'),
        _sprite('iron_beetle'),
      ],
      'late legendaries': [
        _sprite('zenith_circuit'),
        _sprite('void_emperor'),
        _sprite('solar_reactor'),
        _sprite('plasma_leviathan'),
        _sprite('night_sovereign'),
        _sprite('magma_titan'),
        _sprite('phantom_circuit'),
        _sprite('ghost_reactor'),
      ],
    };

    for (final entry in collections.entries) {
      test('peg calibration holds for ${entry.key} across tiers', () {
        final peg = BossPeg.fromSprites(entry.value);
        for (final wins in [0, 2, 4, 7]) {
          final boss = bossForWins(wins, peg: peg);
          final label = '${entry.key} tier ${boss.tier}';

          final top = simulateParty(peg.topParty, boss);
          expect(top.won, isTrue, reason: '$label top party wins');
          expect(
            top.playerHpLeft * 20 >=
                peg.topParty.fold(0, (sum, s) => sum + playerMaxHp(s.hp)) *
                    3,
            isTrue,
            reason: '$label top party keeps reasonable HP',
          );

          final pegParty = simulateParty(peg.pegParty, boss);
          final pegTotal =
              peg.pegParty.fold(0, (sum, s) => sum + playerMaxHp(s.hp));
          final nearEvenToLosing = !pegParty.won ||
              pegParty.playerHpLeft * 20 <= pegTotal * 3;
          expect(
            nearEvenToLosing,
            isTrue,
            reason: '$label peg party near even to losing',
          );
          final pegParty80 =
              simulateParty(peg.pegParty, boss, correctPer20: 16);
          expect(
            pegParty80.won,
            isTrue,
            reason: '$label peg party wins at 80 percent',
          );

          final solo = simulateParty([peg.peg], boss);
          expect(solo.won, isFalse, reason: '$label single peg loses');
        }
      });
    }

    test('escalation makes later tiers harder for the same collection',
        () {
      final peg = BossPeg.fromSprites(collections['mid mixed']!);
      final tier1 = bossForWins(0, peg: peg);
      final tier8 = bossForWins(7, peg: peg);
      expect(tier8.attack, greaterThan(tier1.attack));
      final spare1 = simulateParty(peg.topParty, tier1).playerHpLeft;
      final spare8 = simulateParty(peg.topParty, tier8).playerHpLeft;
      expect(
        spare8,
        lessThan(spare1),
        reason: 'the top party keeps less HP at tier 8',
      );
    });

    test('perfect play always wins', () {
      final peg = BossPeg.fromSprites(collections['late legendaries']!);
      final boss = bossForWins(7, peg: peg);
      final weakest = _weakest(_byRarity(Rarity.common));
      expect(
        simulateParty([weakest], boss, correctPer20: 20).won,
        isTrue,
      );
      expect(
        simulateParty(peg.pegParty, boss, correctPer20: 20).won,
        isTrue,
      );
    });

    test('verdicts read favoured, even, and outmatched', () {
      final peg = BossPeg.fromSprites(collections['mid mixed']!);
      final boss = bossForWins(0, peg: peg);
      expect(verdictFor(_sprite('magma_titan'), boss), isNotNull);
      final weakVerdict = verdictFor(_sprite('circuit_crow'), boss);
      expect(weakVerdict, BattleVerdict.outmatched);
      for (final sprite in spriteCatalog) {
        expect(
          BattleVerdict.values.contains(verdictFor(sprite, boss)),
          isTrue,
          reason: sprite.name,
        );
      }
    });
  });

  group('win and lose outcomes', () {
    test('correct answers bring the boss to zero and win', () {
      final sprite = _strongest(_byRarity(Rarity.legendary));
      final battle = BattleState(fighters: [sprite], boss: bossForWins(0));
      BattleEvent? event;
      while (!battle.over) {
        event = battle.answer(true);
      }
      expect(battle.won, isTrue);
      expect(battle.enemyHp, 0);
      expect(event!.battleOver, isTrue);
      expect(event.playerWon, isTrue);
    });

    test('wrong answers bring the party to zero and lose', () {
      final sprite = _weakest(_byRarity(Rarity.common));
      final battle = BattleState(
        fighters: [sprite],
        boss: bossForWins(9, peg: BossPeg.fromSprites([sprite])),
      );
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
      final battle = BattleState(fighters: [sprite], boss: bossForWins(0));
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

    test('chosen sprite persists and the companion leads by default',
        () async {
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
      await progress.setCompanionSprite(weak.id);
      expect(progress.defaultBattleSprite!.id, weak.id);
      expect(progress.companionSprite!.id, weak.id);
    });
  });

  group('earning topic', () {
    Future<ProgressService> seeded() => _service({
          'hasProfile': true,
          'name': 'Cobus',
          'grade': 5,
          'spritesSeeded': true,
          'spriteUnlocked': [spriteCatalog.first.id],
        });

    test('crossing in topic A sets earning A', () async {
      final progress = await seeded();
      await _answerInTopic(progress, 'Multiplication facts', 10);
      expect(progress.battleAvailable, isTrue);
      expect(progress.battleEarningTopic, 'Multiplication facts');
      expect(progress.battleEarningInfo!.kind, ExerciseKind.drill);
      expect(progress.battleEarningInfo!.grade, GradeLevel.five);
    });

    test('counting crosses topics and captures the crossing topic',
        () async {
      final progress = await seeded();
      await _answerInTopic(progress, 'Multiplication facts', 6);
      await _answerInTopic(progress, 'Adding 4 digit numbers', 4);
      expect(progress.battleEarningTopic, 'Adding 4 digit numbers');
      await _answerInTopic(progress, 'Multiplication facts', 3);
      expect(
        progress.battleEarningTopic,
        'Adding 4 digit numbers',
        reason: 'later answers never move the earning topic',
      );
      expect(progress.battleCorrectSince, 13);
    });

    test('battle answers never capture the earning topic', () async {
      final progress = await seeded();
      await _answerInTopic(progress, 'Multiplication facts', 9);
      await progress.recordOutcome(
        exercise: _topicDrills('Adding 4 digit numbers').first,
        correct: true,
        comeback: false,
        countTowardBattle: false,
      );
      expect(progress.battleCorrectSince, 9);
      expect(progress.battleEarningTopic, isNull);
      expect(
        progress.battleLastTopicInfo!.topic,
        'Multiplication facts',
        reason: 'battle answers leave the last topic alone',
      );
    });

    test('a wrong answer updates the last topic but not the count',
        () async {
      final progress = await seeded();
      await _answerInTopic(progress, 'Multiplication facts', 3);
      await _answerInTopic(
        progress,
        'Adding 4 digit numbers',
        1,
        correct: false,
      );
      expect(progress.battleCorrectSince, 3);
      expect(progress.battleLastTopicInfo!.topic, 'Adding 4 digit numbers');
      expect(progress.battleEarningTopic, isNull);
    });

    test('a loss keeps the earning topic and a win clears it', () async {
      final progress = await seeded();
      await _answerInTopic(progress, 'Multiplication facts', 10);
      await progress.recordBattleLoss();
      expect(progress.battleEarningTopic, 'Multiplication facts');
      await _answerInTopic(progress, 'Adding 4 digit numbers', 5);
      expect(progress.battleAvailable, isTrue);
      expect(
        progress.battleEarningTopic,
        'Multiplication facts',
        reason: 'the retry keeps the original earning topic',
      );
      await progress.recordBattleWin();
      expect(progress.battleEarningTopic, isNull);
      await _answerInTopic(progress, 'Adding 4 digit numbers', 10);
      expect(progress.battleEarningTopic, 'Adding 4 digit numbers');
    });

    test('the battle pool comes from the earning topic', () async {
      final progress = await seeded();
      await _answerInTopic(progress, 'Multiplication facts', 10);
      final pool = battlePoolFor(progress);
      expect(pool, isNotEmpty);
      for (final e in pool) {
        expect(e.topic, 'Multiplication facts');
        expect(e.kind, ExerciseKind.drill);
        expect(e.grade, GradeLevel.five);
      }
    });

    test('a word problem earning topic pools word problems', () async {
      final progress = await seeded();
      final words = wordProblemsFor(GradeLevel.five)
          .where((e) => e.topic == 'Multi step story')
          .toList();
      for (var i = 0; i < 10; i++) {
        await progress.recordOutcome(
          exercise: words[i % words.length],
          correct: true,
          comeback: false,
        );
      }
      expect(progress.battleEarningTopic, 'Multi step story');
      final pool = battlePoolFor(progress);
      for (final e in pool) {
        expect(e.topic, 'Multi step story');
        expect(e.kind, ExerciseKind.wordProblem);
      }
    });
  });

  group('skill points', () {
    Future<ProgressService> seeded() => _service({
          'hasProfile': true,
          'name': 'Cobus',
          'grade': 5,
          'spritesSeeded': true,
          'spriteUnlocked': [spriteCatalog.first.id],
        });

    Future<void> clean(ProgressService progress, int times) async {
      for (var i = 0; i < times; i++) {
        await progress.recordOutcome(
          exercise: _aDrill(),
          correct: true,
          comeback: false,
        );
      }
    }

    test('points land at 3 and 5 clean in a row, then restart', () async {
      final progress = await seeded();
      await clean(progress, 2);
      expect(progress.skillPoints, 0, reason: 'no point at 2');
      expect(progress.cleanStreak, 2);
      await clean(progress, 1);
      expect(progress.skillPoints, 1, reason: 'first point at 3');
      expect(progress.cleanStreak, 3);
      await clean(progress, 2);
      expect(progress.skillPoints, 2, reason: 'second point at 5');
      expect(progress.cleanStreak, 0, reason: 'streak restarts after 5');
      await clean(progress, 5);
      expect(progress.skillPoints, 4, reason: 'points at 8 and 10 overall');
    });

    test('a wrong answer breaks the clean streak', () async {
      final progress = await seeded();
      await clean(progress, 2);
      await progress.recordOutcome(
        exercise: _aDrill(),
        correct: false,
        comeback: false,
      );
      expect(progress.cleanStreak, 0);
      await clean(progress, 2);
      expect(progress.skillPoints, 0);
    });

    test('a retry success breaks the clean streak', () async {
      final progress = await seeded();
      await clean(progress, 2);
      await progress.recordOutcome(
        exercise: _aDrill(),
        correct: true,
        comeback: true,
      );
      expect(progress.cleanStreak, 0);
      expect(progress.skillPoints, 0);
    });

    test('a skill assisted correct answer breaks the streak', () async {
      final progress = await seeded();
      await clean(progress, 2);
      await progress.recordOutcome(
        exercise: _aDrill(),
        correct: true,
        comeback: false,
        skillAssisted: true,
      );
      expect(progress.cleanStreak, 0);
      expect(progress.skillPoints, 0);
    });

    test('the bank caps at 5 and persists across reload', () async {
      final progress = await seeded();
      await clean(progress, 15);
      expect(progress.skillPoints, 5, reason: 'capped at 5');
      final prefs = await SharedPreferences.getInstance();
      final reloaded = ProgressService(prefs);
      expect(reloaded.skillPoints, 5);
      expect(reloaded.cleanStreak, progress.cleanStreak);
    });

    test('spending is blocked below cost and deducts on use', () async {
      final progress = await seeded();
      await clean(progress, 3);
      expect(progress.skillPoints, 1);
      expect(await progress.spendSkillPoints(3), isFalse);
      expect(progress.skillPoints, 1, reason: 'nothing deducted');
      expect(await progress.spendSkillPoints(1), isTrue);
      expect(progress.skillPoints, 0);
    });

    test('battle answers build clean streaks under the same rules',
        () async {
      final progress = await seeded();
      for (var i = 0; i < 3; i++) {
        await progress.recordOutcome(
          exercise: _aDrill(),
          correct: true,
          comeback: false,
          countTowardBattle: false,
        );
      }
      expect(progress.skillPoints, 1);
      expect(progress.battleCorrectSince, 0);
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
      expect(progress.battleEarningTopic, isNull);
      expect(progress.skillPoints, 0);
      expect(
        progress.spriteStats.totalCorrect,
        120,
        reason: 'existing totals are untouched',
      );
      await _answerCorrectly(progress, 10);
      expect(progress.battleAvailable, isTrue);
    });

    test('a v1.10.0 save with a waiting battle falls back safely',
        () async {
      final progress = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
        'spritesSeeded': true,
        'spriteUnlocked': [spriteCatalog.first.id],
        'battleCorrectSince': 10,
        'battleWins': 1,
      });
      expect(progress.battleAvailable, isTrue);
      expect(
        progress.battleEarningTopic,
        isNull,
        reason: 'no earning keys in a v1.10.0 save',
      );
      final pool = battlePoolFor(progress);
      expect(
        pool.map((e) => e.topic).toSet().length,
        greaterThan(1),
        reason: 'mixed grade pool fallback',
      );
      // The next correct answer captures its topic.
      await _answerInTopic(progress, 'Multiplication facts', 1);
      expect(progress.battleEarningTopic, 'Multiplication facts');
    });

    test('a waiting battle falls back to the recorded last topic',
        () async {
      final progress = await _service({
        'hasProfile': true,
        'name': 'Cobus',
        'grade': 5,
        'spritesSeeded': true,
        'spriteUnlocked': [spriteCatalog.first.id],
        'battleCorrectSince': 10,
        'battleLastTopic': 'Multiplication facts|number|drill|5',
      });
      expect(progress.battleEarningTopic, 'Multiplication facts');
      final pool = battlePoolFor(progress);
      for (final e in pool) {
        expect(e.topic, 'Multiplication facts');
      }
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
      final accomplishmentIds = accomplishments.map((a) => a.id).toSet();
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
        expect(s.contains('—'), isFalse, reason: s);
        expect(s.contains('–'), isFalse, reason: s);
      }
    });

    test('skill strings carry no dashes', () {
      for (final s in allSkillStrings()) {
        expect(s.contains('-'), isFalse, reason: s);
        expect(s.contains('—'), isFalse, reason: s);
        expect(s.contains('–'), isFalse, reason: s);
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
