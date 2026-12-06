// Boss battle widget tests: the pick screen renders, a correct
// answer reduces enemy HP, a wrong answer reduces player HP, a
// full win reaches the victory screen and records the reward, a
// full loss reaches the defeat screen with nothing taken away,
// and the collection screen offers the battle when one is ready.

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

MathExercise _mcExercise() => allExercises.firstWhere(
      (e) =>
          e.grade == GradeLevel.five &&
          answerModeFor(e) == AnswerMode.multipleChoice &&
          e.options.length >= 3,
    );

Future<ProgressService> _pumpBattle(
  WidgetTester tester, {
  int battleCorrectSince = 10,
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
    'spriteUnlocked': [_fighter().id],
    'battleCorrectSince': battleCorrectSince,
  });
  final prefs = await SharedPreferences.getInstance();
  final progress = ProgressService(prefs);
  await tester.pumpWidget(
    MaterialApp(
      home: BattleScreen(progress: progress, questionPool: [_mcExercise()]),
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

Future<void> _tapOption(WidgetTester tester, String option) async {
  final finder = find.widgetWithText(FilledButton, option);
  await tester.scrollUntilVisible(
    finder,
    120,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(finder);
  await _pumpFrames(tester);
}

void main() {
  testWidgets('pick screen renders boss and fighter choices', (tester) async {
    await _pumpBattle(tester);
    expect(find.text('Boss 1: Scrap Hound'), findsOneWidget);
    expect(find.text(battlePickTitle), findsOneWidget);
    expect(find.text('${_fighter().name} • Common'), findsOneWidget);
    expect(find.text(battleStart), findsOneWidget);
  });

  testWidgets('a correct answer reduces enemy HP, a wrong one player HP',
      (tester) async {
    await _pumpBattle(tester);
    final fighter = _fighter();
    final exercise = _mcExercise();
    await _tapText(tester, battleStart);

    expect(find.text('HP 60 / 60'), findsOneWidget);
    expect(
      find.text('HP ${playerMaxHp(fighter.hp)} / ${playerMaxHp(fighter.hp)}'),
      findsOneWidget,
    );

    await _tapOption(tester, exercise.answer);
    final enemyHp = 60 - playerDamage(fighter.strength);
    expect(find.text('HP $enemyHp / 60'), findsOneWidget);
    expect(find.textContaining('damage'), findsWidgets);

    await _tapText(tester, battleNextRound);
    final wrong = exercise.options.firstWhere((o) => o != exercise.answer);
    await _tapOption(tester, wrong);
    final playerHp = playerMaxHp(fighter.hp) - enemyDamage(12, fighter.defense);
    expect(
      find.text('HP $playerHp / ${playerMaxHp(fighter.hp)}'),
      findsOneWidget,
    );
  });

  testWidgets('winning reaches victory and records the reward',
      (tester) async {
    final progress = await _pumpBattle(tester);
    final exercise = _mcExercise();
    await _tapText(tester, battleStart);

    // Damage 14, 14, then the signature for 33: Boss 1 falls on
    // the third correct answer in a row.
    for (var round = 0; round < 3; round++) {
      await _tapOption(tester, exercise.answer);
      if (round < 2) await _tapText(tester, battleNextRound);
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
    await _tapText(tester, battleStart);

    for (var round = 0; round < 15; round++) {
      await _tapOption(tester, wrong);
      if (find.text(battleSeeResult).evaluate().isNotEmpty) break;
      await _tapText(tester, battleNextRound);
    }
    expect(find.text(battleSeeResult), findsOneWidget);
    await _tapText(tester, battleSeeResult);

    expect(find.text(battleDefeatTitle), findsOneWidget);
    expect(find.text(battleDefeatNote), findsOneWidget);
    expect(progress.battleWins, 0);
    expect(progress.battleThreshold, 5);
    expect(progress.unlockedCount, 1, reason: 'the fighter sprite is kept');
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
