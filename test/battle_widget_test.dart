// Boss battle widget tests: the party pick screen renders,
// the versus intro plays and skips, a correct answer reduces
// enemy HP after the attack settles, Skip settles a round at
// once, party swaps and faints behave, skills spend points
// and work, a full win records the reward, a full loss takes
// nothing away, and the collection screen offers the battle
// when one is ready.

import 'package:cobus_math_tutor/answer_check.dart';
import 'package:cobus_math_tutor/battle/battle_engine.dart';
import 'package:cobus_math_tutor/content/all.dart';
import 'package:cobus_math_tutor/models.dart';
import 'package:cobus_math_tutor/screens/battle.dart';
import 'package:cobus_math_tutor/screens/sprites.dart';
import 'package:cobus_math_tutor/services.dart';
import 'package:cobus_math_tutor/sprites/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The Common sprite with the highest Strength, for predictable
/// damage numbers.
SpriteDef _fighter() {
  final commons = spriteCatalog.where((s) => s.rarity == Rarity.common);
  return commons.reduce((a, b) => a.strength >= b.strength ? a : b);
}

SpriteDef _sprite(String id) => spriteCatalog.firstWhere((s) => s.id == id);

MathExercise _mcExercise() => allExercises.firstWhere(
      (e) =>
          e.grade == GradeLevel.five &&
          answerModeFor(e) == AnswerMode.multipleChoice &&
          e.options.length >= 3,
    );

MathExercise _typedExercise() => allExercises.firstWhere(
      (e) =>
          e.topic == 'Multiplication facts' &&
          answerModeFor(e) == AnswerMode.typed,
    );

Future<ProgressService> _pumpBattle(
  WidgetTester tester, {
  int battleCorrectSince = 10,
  List<String>? spriteIds,
  List<MathExercise>? pool,
  Map<String, Object> extra = const {},
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({
    'hasProfile': true,
    'name': 'Cobus',
    'grade': 5,
    'spritesSeeded': true,
    'spriteUnlocked': spriteIds ?? [_fighter().id],
    'battleCorrectSince': battleCorrectSince,
    ...extra,
  });
  final prefs = await SharedPreferences.getInstance();
  final progress = ProgressService(prefs);
  await tester.pumpWidget(
    MaterialApp(
      home: BattleScreen(
        progress: progress,
        questionPool: pool ?? [_mcExercise()],
      ),
    ),
  );
  await _pumpFrames(tester);
  return progress;
}

/// Pump frames by hand: sprite animations repeat forever, so
/// pumpAndSettle would never settle.
Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.scrollUntilVisible(
    finder,
    120,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(finder);
  await _pumpFrames(tester);
}

/// Tap Skip while a round or faint animation is running, so
/// the round settles without waiting out the animation.
Future<void> _settleRound(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    if (find.text(battleSkipLabel).evaluate().isEmpty) break;
    await tester.tap(find.text(battleSkipLabel));
    await _pumpFrames(tester);
  }
}

/// Start the battle and skip the versus intro.
Future<void> _startFight(WidgetTester tester) async {
  await _tapText(tester, battleStart);
  expect(find.text('VS'), findsOneWidget);
  await tester.tap(find.text(battleSkipLabel));
  await _pumpFrames(tester);
}

Future<void> _answerOption(WidgetTester tester, String option) async {
  final finder = find.widgetWithText(FilledButton, option);
  await tester.scrollUntilVisible(
    finder,
    120,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(finder);
  await _pumpFrames(tester);
  await _settleRound(tester);
}

Future<void> _nextRound(WidgetTester tester) async {
  await _tapText(tester, battleNextRound);
}

String _hpText(int hp, int maxHp) => 'HP $hp / $maxHp';

void main() {
  testWidgets('pick screen renders boss, party and verdicts',
      (tester) async {
    await _pumpBattle(tester);
    expect(find.text('Boss 1: Scrap Hound'), findsOneWidget);
    expect(find.text(battlePickTitle), findsOneWidget);
    expect(find.text('${_fighter().name} • Common'), findsOneWidget);
    expect(find.textContaining('Second Chance'), findsWidgets);
    expect(find.text(battleStart), findsOneWidget);
  });

  testWidgets('pick screen names the earning topic', (tester) async {
    await _pumpBattle(
      tester,
      extra: {
        'battleEarning': 'Adding fractions|number|drill|5',
        'battleLastTopic': 'Adding fractions|number|drill|5',
      },
    );
    expect(
      find.text('Questions from: Adding fractions'),
      findsOneWidget,
    );
  });

  testWidgets('versus intro shows VS and auto advances', (tester) async {
    await _pumpBattle(tester);
    await _tapText(tester, battleStart);
    expect(find.text('VS'), findsOneWidget);
    expect(find.text('Boss 1: Scrap Hound'), findsOneWidget);
    expect(find.text(battleSkipLabel), findsOneWidget);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    await _pumpFrames(tester);
    // The fight phase shows both HP bars and no Skip button.
    // A small VS badge stays in the arena by design.
    expect(find.text(battleSkipLabel), findsNothing);
    expect(find.textContaining('HP '), findsNWidgets(2));
  });

  testWidgets('a correct answer reduces enemy HP, a wrong one player HP',
      (tester) async {
    final progress = await _pumpBattle(tester);
    final fighter = _fighter();
    final boss = progress.nextBoss;
    final exercise = _mcExercise();
    await _startFight(tester);

    expect(find.text(_hpText(boss.maxHp, boss.maxHp)), findsOneWidget);
    expect(
      find.text(_hpText(playerMaxHp(fighter.hp), playerMaxHp(fighter.hp))),
      findsOneWidget,
    );

    await _answerOption(tester, exercise.answer);
    final enemyHp = boss.maxHp - playerDamage(fighter.strength);
    expect(find.text(_hpText(enemyHp, boss.maxHp)), findsOneWidget);
    expect(find.textContaining('damage'), findsWidgets);

    await _nextRound(tester);
    final wrong = exercise.options.firstWhere((o) => o != exercise.answer);
    await _answerOption(tester, wrong);
    final playerHp =
        playerMaxHp(fighter.hp) - enemyDamage(boss.attack, fighter.defense);
    expect(
      find.text(_hpText(playerHp, playerMaxHp(fighter.hp))),
      findsOneWidget,
    );
  });

  testWidgets('skip settles a round immediately', (tester) async {
    final progress = await _pumpBattle(tester);
    final fighter = _fighter();
    final boss = progress.nextBoss;
    final exercise = _mcExercise();
    await _startFight(tester);

    final finder = find.widgetWithText(FilledButton, exercise.answer);
    await tester.scrollUntilVisible(
      finder,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(finder);
    // Mid animation: the HP text still shows the pre round HP.
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text(battleSkipLabel), findsOneWidget);
    await tester.tap(find.text(battleSkipLabel));
    await tester.pump();
    final enemyHp = boss.maxHp - playerDamage(fighter.strength);
    expect(find.text(_hpText(enemyHp, boss.maxHp)), findsOneWidget);
  });

  testWidgets('winning reaches victory and records the reward',
      (tester) async {
    final progress = await _pumpBattle(tester);
    final exercise = _mcExercise();
    await _startFight(tester);

    for (var round = 0; round < 25; round++) {
      await _answerOption(tester, exercise.answer);
      if (find.text(battleSeeResult).evaluate().isNotEmpty) break;
      await _nextRound(tester);
    }
    expect(find.text(battleSeeResult), findsOneWidget);
    await _tapText(tester, battleSeeResult);

    expect(find.text(battleVictoryTitle), findsOneWidget);
    expect(find.text(battleVictoryCredit), findsOneWidget);
    expect(progress.battleWins, 1);
    expect(progress.battleCredit, 5);
    expect(progress.battleCorrectSince, 0);
  });

  testWidgets('losing reaches defeat and takes nothing away',
      (tester) async {
    final progress = await _pumpBattle(tester);
    final exercise = _mcExercise();
    final wrong = exercise.options.firstWhere((o) => o != exercise.answer);
    await _startFight(tester);

    for (var round = 0; round < 25; round++) {
      await _answerOption(tester, wrong);
      if (find.text(battleSeeResult).evaluate().isNotEmpty) break;
      await _nextRound(tester);
    }
    expect(find.text(battleSeeResult), findsOneWidget);
    await _tapText(tester, battleSeeResult);

    expect(find.text(battleDefeatTitle), findsOneWidget);
    expect(find.text(battleDefeatNote), findsOneWidget);
    expect(progress.battleWins, 0);
    expect(progress.battleThreshold, 5);
    expect(progress.unlockedCount, 1, reason: 'the fighter sprite is kept');
  });

  testWidgets('party faint forces a swap and loss needs every faint',
      (tester) async {
    final progress = await _pumpBattle(
      tester,
      spriteIds: ['volt_pup', 'ember_viper'],
      extra: {'skillPoints': 3},
    );
    final exercise = _mcExercise();
    final wrong = exercise.options.firstWhere((o) => o != exercise.answer);

    // Add Ember Viper to the party behind the lead.
    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await _pumpFrames(tester);
    await _startFight(tester);

    // Swap is open before the first attempt, then locks
    // while a skill is armed for the question.
    OutlinedButton swapButton() => tester.widget<OutlinedButton>(
          find.widgetWithText(OutlinedButton, 'Swap'),
        );
    expect(swapButton().onPressed, isNotNull);
    await _tapText(tester, 'Second Chance · 1 pt');
    expect(swapButton().onPressed, isNull);
    // Spend the armed try so the round can resolve.
    await _answerOption(tester, wrong);
    expect(swapButton().onPressed, isNull);
    await _answerOption(tester, wrong);
    expect(swapButton().onPressed, isNotNull);
    await _nextRound(tester);

    // Answer wrong until the lead faints.
    var fainted = false;
    for (var round = 0; round < 15 && !fainted; round++) {
      await _answerOption(tester, wrong);
      if (find.textContaining('ainted').evaluate().isNotEmpty) {
        fainted = true;
        break;
      }
      await _nextRound(tester);
    }
    expect(fainted, isTrue);
    expect(
      find.text(battleSeeResult),
      findsNothing,
      reason: 'one party member still stands',
    );

    // Swap in Ember Viper with its own full HP.
    await _tapText(tester, 'Swap');
    expect(find.textContaining('Fainted'), findsWidgets);
    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Ember Viper'),
      ),
    );
    await _pumpFrames(tester);
    await _settleRound(tester);
    final ember = _sprite('ember_viper');
    expect(
      find.text(_hpText(playerMaxHp(ember.hp), playerMaxHp(ember.hp))),
      findsOneWidget,
    );

    // Now every wrong answer hurts Ember; the battle ends
    // only when it faints too.
    for (var round = 0; round < 15; round++) {
      await _answerOption(tester, wrong);
      if (find.text(battleSeeResult).evaluate().isNotEmpty) break;
      await _nextRound(tester);
    }
    expect(find.text(battleSeeResult), findsOneWidget);
    await _tapText(tester, battleSeeResult);
    expect(find.text(battleDefeatTitle), findsOneWidget);
    expect(progress.battleWins, 0);
  });

  testWidgets('extra attempt prevents boss damage once per arm',
      (tester) async {
    final progress = await _pumpBattle(
      tester,
      extra: {'skillPoints': 3},
    );
    final fighter = _fighter();
    final exercise = _mcExercise();
    final wrong = exercise.options.firstWhere((o) => o != exercise.answer);
    await _startFight(tester);

    await _tapText(tester, 'Second Chance · 1 pt');
    expect(progress.skillPoints, 2);

    // The wrong pick is covered: no boss damage, try again.
    await _answerOption(tester, wrong);
    expect(
      find.text(_hpText(playerMaxHp(fighter.hp), playerMaxHp(fighter.hp))),
      findsOneWidget,
    );

    // A second wrong pick now takes the boss hit.
    await _answerOption(tester, wrong);
    final boss = progress.nextBoss;
    final playerHp =
        playerMaxHp(fighter.hp) - enemyDamage(boss.attack, fighter.defense);
    expect(
      find.text(_hpText(playerHp, playerMaxHp(fighter.hp))),
      findsOneWidget,
    );
  });

  testWidgets('shield blocks exactly one hit', (tester) async {
    final progress = await _pumpBattle(
      tester,
      spriteIds: ['razor_circuit'],
      extra: {'skillPoints': 5},
    );
    final fighter = _sprite('razor_circuit');
    final exercise = _mcExercise();
    final wrong = exercise.options.firstWhere((o) => o != exercise.answer);
    await _startFight(tester);

    await _tapText(tester, 'Aegis Shield · 2 pts');
    expect(progress.skillPoints, 3);

    await _answerOption(tester, wrong);
    expect(find.textContaining('Shield blocked it'), findsOneWidget);
    expect(
      find.text(_hpText(playerMaxHp(fighter.hp), playerMaxHp(fighter.hp))),
      findsOneWidget,
    );

    await _nextRound(tester);
    await _answerOption(tester, wrong);
    final boss = progress.nextBoss;
    final playerHp =
        playerMaxHp(fighter.hp) - enemyDamage(boss.attack, fighter.defense);
    expect(
      find.text(_hpText(playerHp, playerMaxHp(fighter.hp))),
      findsOneWidget,
    );
  });

  testWidgets('mend restores HP capped at max', (tester) async {
    final progress = await _pumpBattle(
      tester,
      spriteIds: ['war_circuit'],
      extra: {'skillPoints': 5},
    );
    final fighter = _sprite('war_circuit');
    final exercise = _mcExercise();
    final wrong = exercise.options.firstWhere((o) => o != exercise.answer);
    await _startFight(tester);

    await _answerOption(tester, wrong);
    await _nextRound(tester);
    await _tapText(tester, 'Mend · 2 pts');
    expect(progress.skillPoints, 3);
    expect(
      find.text(_hpText(playerMaxHp(fighter.hp), playerMaxHp(fighter.hp))),
      findsOneWidget,
      reason: 'one hit of damage is fully mended at the cap',
    );
  });

  testWidgets('hint removes one wrong choice option', (tester) async {
    await _pumpBattle(
      tester,
      spriteIds: ['rust_runner'],
      extra: {'skillPoints': 2},
    );
    final exercise = _mcExercise();
    await _startFight(tester);

    final before = tester
        .widgetList<FilledButton>(find.byType(FilledButton))
        .length;
    await _tapText(tester, 'Bright Hint · 1 pt');
    expect(find.widgetWithText(FilledButton, exercise.answer), findsOneWidget);
    final after = tester
        .widgetList<FilledButton>(find.byType(FilledButton))
        .length;
    expect(after, before - 1);
  });

  testWidgets('hint shows the first step for a typed question',
      (tester) async {
    await _pumpBattle(
      tester,
      spriteIds: ['rust_runner'],
      pool: [_typedExercise()],
      extra: {'skillPoints': 2},
    );
    final exercise = _typedExercise();
    await _startFight(tester);

    await _tapText(tester, 'Bright Hint · 1 pt');
    await tester.scrollUntilVisible(
      find.text('First step'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('First step'), findsOneWidget);
    expect(find.textContaining(exercise.steps.first), findsOneWidget);
  });

  testWidgets('walkthrough steps through without the answer',
      (tester) async {
    await _pumpBattle(
      tester,
      spriteIds: ['obsidian_drake'],
      extra: {'skillPoints': 5},
    );
    final exercise = _mcExercise();
    await _startFight(tester);

    await _tapText(tester, 'Guided Walkthrough · 3 pts');
    final dialog = find.byType(Dialog);
    expect(dialog, findsOneWidget);
    expect(
      find.descendant(
        of: dialog,
        matching: find.textContaining(exercise.answer),
      ),
      findsNothing,
    );
    for (var i = 0; i < 8; i++) {
      if (find.text('Next step').evaluate().isEmpty) break;
      await tester.tap(find.text('Next step'));
      await _pumpFrames(tester);
      expect(
        find.descendant(
          of: dialog,
          matching: find.textContaining(exercise.answer),
        ),
        findsNothing,
      );
    }
    await tester.tap(find.text('Back to the question'));
    await _pumpFrames(tester);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('skill button is disabled below its cost', (tester) async {
    await _pumpBattle(tester, extra: {'skillPoints': 0});
    await _startFight(tester);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Second Chance · 1 pt'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('collection offers the battle when one is ready',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 5,
      'spritesSeeded': true,
      'spriteUnlocked': [_fighter().id],
      'battleCorrectSince': 10,
    });
    final prefs = await SharedPreferences.getInstance();
    final progress = ProgressService(prefs);
    await tester.pumpWidget(
      MaterialApp(home: CollectionScreen(progress: progress)),
    );
    await _pumpFrames(tester);
    expect(find.text(battleCardTitle), findsOneWidget);
    expect(find.textContaining('Boss 1 is ready'), findsOneWidget);
    expect(find.text(battleCardButton), findsOneWidget);

    await _tapText(tester, battleCardButton);
    expect(find.text(battlePickTitle), findsOneWidget);
  });

  testWidgets('collection shows battle progress when not ready',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      'hasProfile': true,
      'name': 'Cobus',
      'grade': 5,
      'spritesSeeded': true,
      'spriteUnlocked': [_fighter().id],
      'battleCorrectSince': 3,
    });
    final prefs = await SharedPreferences.getInstance();
    final progress = ProgressService(prefs);
    await tester.pumpWidget(
      MaterialApp(home: CollectionScreen(progress: progress)),
    );
    await _pumpFrames(tester);
    expect(
      find.textContaining('Answer 7 more questions correctly'),
      findsOneWidget,
    );
    expect(find.text(battleCardButton), findsNothing);
  });
}
